<#
.SYNOPSIS
    Pester tests for the release scripts

.DESCRIPTION
    Tests the scripts that the release workflows use, so that a retried release never adds a
    duplicate changelog entry, never publishes outside of the workflow, & fails clearly when a
    version cannot be reused

    No request is sent to GitHub or the PowerShell Gallery, git & gh are mocked

.PARAMETER ModuleName
    The name of the local module

.PARAMETER Version
    The version of the local module, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module the test run is for, the tests are skipped for 'built'

.EXAMPLE
    Invoke-Pester -Path .\tests\Release\Release.Tests.ps1

.LINK
    https://celerium.org
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $PesterTestName = Split-Path -Path $PSCommandPath -Leaf
    $SkipRelease    = $BuildTarget -ne 'notBuilt'
    $SkipCore       = $PSVersionTable.PSEdition -ne 'Core'
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $RootPath           = Get-TestRootPath
    $ChangelogScript    = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'workflows') -ChildPath 'Update-Changelog.ps1'
    $StateScript        = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'workflows') -ChildPath 'Get-ReleaseState.ps1'
    $PublishScript      = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Publish-CeleriumModule.ps1'

    # The GitHub CLI is mocked, a stub is defined when it is not installed so that it can be mocked
    if (-not (Get-Command -Name gh -ErrorAction SilentlyContinue)) { function gh { } }

}

Describe "Testing the release scripts with [ $PesterTestName ]" -Skip:$SkipRelease {

    Context 'Update-Changelog.ps1' {

        BeforeEach {
            $Path = Join-Path -Path $TestDrive -ChildPath "CHANGELOG-$([guid]::NewGuid().ToString('N')).md"
            [System.IO.File]::WriteAllText($Path, "# Changelog`n`n<!-- releases -->`n`n## [v0.9.0](https://example.com/v0.9.0) - 2026-01-01`n`nOld notes`n")
        }

        It 'Adds the release below the marker, newest first' {
            $Result = & $ChangelogScript -Tag 'v1.0.0' -Notes "## What's Changed`n* Initial release" -ReleaseUrl 'https://example.com/v1.0.0' -Date ([datetime]'2026-12-18') -Path $Path

            $Result.Changed | Should -BeTrue
            $Text = Get-Content -Path $Path -Raw
            $Text.IndexOf('## [v1.0.0](https://example.com/v1.0.0) - 2026-12-18') | Should -BeLessThan $Text.IndexOf('## [v0.9.0]')
            $Text | Should -Match "(?m)^### What's Changed"
        }

        It 'Does not add a duplicate entry when it is run again' {
            $null = & $ChangelogScript -Tag 'v1.0.0' -Notes '* Initial release' -ReleaseUrl 'https://example.com/v1.0.0' -Path $Path
            $Second = & $ChangelogScript -Tag 'v1.0.0' -Notes '* Initial release' -ReleaseUrl 'https://example.com/v1.0.0' -Path $Path

            $Second.Changed | Should -BeFalse
            ([regex]::Matches((Get-Content -Path $Path -Raw), '## \[v1\.0\.0\]')).Count | Should -Be 1
        }

        It 'Creates the changelog when it does not exist' {
            $NewPath = Join-Path -Path $TestDrive -ChildPath 'NEW-CHANGELOG.md'
            $null = & $ChangelogScript -Tag 'v1.0.0' -Notes '' -ReleaseUrl 'https://example.com/v1.0.0' -Path $NewPath

            Get-Content -Path $NewPath -Raw | Should -Match 'No notable changes'
        }

    }

    Context 'Publish-CeleriumModule.ps1' {

        It 'Refuses to publish outside of GitHub Actions' {
            $Saved = $env:GITHUB_ACTIONS
            try {
                $env:GITHUB_ACTIONS = $null
                $Executable = if ($PSVersionTable.PSEdition -eq 'Desktop') { 'powershell' } else { (Get-Process -Id $PID).Path }

                # GitHub Actions runs scripts with $ErrorActionPreference = 'Stop', which turns the stderr of a native
                # command into a terminating error on Windows PowerShell, so the output is captured in files instead
                $StdOut = Join-Path -Path $TestDrive -ChildPath 'publish-stdout.txt'
                $StdErr = Join-Path -Path $TestDrive -ChildPath 'publish-stderr.txt'
                $ProcessParams = @{
                    FilePath                = $Executable
                    ArgumentList            = @('-NoProfile', '-NonInteractive', '-File', "`"$PublishScript`"", '-Version', '1.0.0', '-NuGetApiKey', 'not-a-real-key')
                    RedirectStandardOutput  = $StdOut
                    RedirectStandardError   = $StdErr
                    NoNewWindow             = $true
                    Wait                    = $true
                    PassThru                = $true
                }
                $Process = Start-Process @ProcessParams
                $Output = (Get-Content -Path $StdOut, $StdErr -Raw) -join "`n"

                $Process.ExitCode | Should -Be 1
                ($Output -replace '\s+', ' ') | Should -Match 'Direct publishing only runs inside the'
                $Output | Should -Not -Match 'not-a-real-key'
            }
            finally { $env:GITHUB_ACTIONS = $Saved }
        }

    }

    Context 'Get-ReleaseState.ps1' -Skip:$SkipCore {

        BeforeEach {
            $global:TestTagCommit = $null
            Mock git {
                $Joined = $args -join ' '
                if ($Joined -match 'ls-remote') { if ($global:TestTagCommit) { "$global:TestTagCommit`trefs/tags/v9.9.9" }; return }
                if ($Joined -match 'rev-parse') { return 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' }
            }
            Mock gh { $global:LASTEXITCODE = 1 }
        }

        AfterEach {
            Remove-Variable -Name 'TestTagCommit' -Scope Global -ErrorAction SilentlyContinue
        }

        It 'Needs every release step for a new version' {
            $State = & $StateScript -ModuleName $ModuleName -Version '9.9.9' -Commit 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' -SkipGallery

            $State.PublishNeeded    | Should -BeTrue
            $State.ReleaseNeeded    | Should -BeTrue
            $State.CommitNeeded     | Should -BeTrue
            $State.Tag              | Should -Be 'v9.9.9'
        }

        It 'Needs no commit when the changelog has the entry (the build output is not committed)' {
            Mock Get-Content -ParameterFilter { $Path -like '*CHANGELOG.md' } { "# Changelog`n`n## [v9.9.9](https://example.invalid) - 2026-01-01`n" }

            $State = & $StateScript -ModuleName $ModuleName -Version '9.9.9' -Commit 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' -SkipGallery

            $State.ChangelogUpdated | Should -BeTrue
            $State.CommitNeeded     | Should -BeFalse
            $State.PSObject.Properties.Name | Should -Not -Contain 'BuildCommitted'
        }

        It 'Continues a release whose tag is on the same commit' {
            $global:TestTagCommit = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'

            $State = & $StateScript -ModuleName $ModuleName -Version '9.9.9' -Commit 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' -SkipGallery

            $State.TagCommit | Should -Be 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
        }

        It 'Fails when the version tag is on another commit' {
            $global:TestTagCommit = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'

            { & $StateScript -ModuleName $ModuleName -Version '9.9.9' -Commit 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa' -SkipGallery } | Should -Throw '*already exists on commit*'
        }

    }

}
