<#
.SYNOPSIS
    Pester tests for the example scripts

.DESCRIPTION
    Runs the example scripts with mocked module functions & downloads, so no request is sent
    to Modrinth & no credential is needed

    The tests only run once, against the source (notBuilt) target

.PARAMETER ModuleName
    The name of the local module

.PARAMETER Version
    The version of the local module, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module the test run is for, the tests are skipped for 'built'

.EXAMPLE
    Invoke-Pester -Path .\tests\Examples\Examples.Tests.ps1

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
    $SkipExamples   = $BuildTarget -ne 'notBuilt'
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget 'notBuilt'

    $ExamplesPath   = Join-Path -Path (Get-TestRootPath) -ChildPath 'examples'
    $ProjectScript  = Join-Path -Path $ExamplesPath -ChildPath 'Get-ModrinthProject.ps1'
    $AuthScript     = Join-Path -Path $ExamplesPath -ChildPath 'Invoke-ModrinthAuthenticationExample.ps1'

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the examples with [ $PesterTestName ]" -Skip:$SkipExamples {

    Context 'Get-ModrinthProject.ps1' {

        It 'Returns a summary of the project' {
            Mock Get-ModrinthProject { [PSCustomObject]@{ id = 'AANobbMI'; slug = 'sodium'; title = 'Sodium'; project_type = 'mod'; categories = @('optimization'); license = @{ id = 'MIT' } } }
            Mock Get-ModrinthVersion { 1..3 | ForEach-Object { [PSCustomObject]@{ version_number = "1.0.$_"; version_type = 'release'; loaders = @('fabric'); game_versions = @('1.20.1'); date_published = (Get-Date).AddDays(-$_) } } }
            Mock Get-ModrinthTeamMember { [PSCustomObject]@{ role = 'Owner'; user = @{ username = 'jellysquid3' } } }
            Mock Get-ModrinthProjectDependency { [PSCustomObject]@{ projects = @(1, 2); versions = @() } }

            $Result = & $ProjectScript -Id sodium -Loader fabric -VersionCount 2

            $Result.Title | Should -Be 'Sodium'
            $Result.Url | Should -Be 'https://modrinth.com/mod/sodium'
            @($Result.LatestVersions).Count | Should -Be 2
            $Result.LatestVersions[0].VersionNumber | Should -Be '1.0.1'
            $Result.Dependencies | Should -Be 2
            Should -Invoke Get-ModrinthVersion -Times 1 -Exactly -ParameterFilter { $ProjectId -eq 'AANobbMI' -and $Loaders -contains 'fabric' -and $IncludeChangelog -eq $false }
        }

    }

    Context 'Invoke-ModrinthAuthenticationExample.ps1' {

        It 'Uses the MODRINTH_API_KEY token & removes it from memory afterwards' {
            Mock Test-ModrinthAPIKey { [PSCustomObject]@{ Valid = $true; StatusCode = 200 } }
            Mock Get-ModrinthUser { [PSCustomObject]@{ id = 'USER1'; username = 'tester'; role = 'developer' } }
            Mock Get-ModrinthNotification { [PSCustomObject]@{ read = $false }, [PSCustomObject]@{ read = $true } }

            $Saved = $env:MODRINTH_API_KEY
            try {
                $env:MODRINTH_API_KEY = 'fake-token-for-tests'
                $Result = & $AuthScript
            }
            finally { $env:MODRINTH_API_KEY = $Saved }

            $Result.Username | Should -Be 'tester'
            $Result.UnreadNotifications | Should -Be 1
            Should -Invoke Get-ModrinthNotification -Times 1 -Exactly -ParameterFilter { $UserId -eq 'USER1' }
            $global:ModrinthModuleApiKey | Should -BeNullOrEmpty
        }

    }

}
