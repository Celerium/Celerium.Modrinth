<#
.SYNOPSIS
    Pester tests for the repository: generated files, code style, & secrets

.DESCRIPTION
    Tests that apply to the whole repository rather than to the imported module:

        - The source manifest, docs\Endpoints.csv, & the OpenAPI JSON are up to date
        - Every endpoint of the OpenAPI spec is tracked in docs\Endpoints.csv
        - The build scripts, workflow scripts, examples, & tests pass PSScriptAnalyzer
        - No script calls a command by an alias (module aliases or built-in aliases)
        - No credential is committed

    The tests only run once, against the source (notBuilt) target

.PARAMETER ModuleName
    The name of the local module

.PARAMETER Version
    The version of the local module, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module the test run is for, the tests are skipped for 'built'

.EXAMPLE
    Invoke-Pester -Path .\tests\Repository.Tests.ps1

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

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $PesterTestName = Split-Path -Path $PSCommandPath -Leaf
    $SkipRepository = $BuildTarget -ne 'notBuilt'
    $IsCore         = $PSVersionTable.PSEdition -eq 'Core'
    $HasYaml        = [bool](Get-Module -Name powershell-yaml -ListAvailable)

    $RootPath = Get-TestRootPath
    $ScriptFolders = @(
        @{ Name = 'build';      Path = Join-Path -Path $RootPath -ChildPath 'build';      Settings = 'PSScriptAnalyzerSettings.psd1' }
        @{ Name = 'examples';   Path = Join-Path -Path $RootPath -ChildPath 'examples';   Settings = 'PSScriptAnalyzerSettings.psd1' }
        @{ Name = 'tests';      Path = Join-Path -Path $RootPath -ChildPath 'tests';      Settings = 'PSScriptAnalyzerSettings.Tests.psd1' }
    )

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $RootPath   = Get-TestRootPath
    $BuildPath  = Join-Path -Path $RootPath -ChildPath 'build'

    # Every PowerShell file of the repository except the compiled build output
    $ScriptFiles = @(Get-ChildItem -Path $RootPath -Include '*.ps1', '*.psm1', '*.psd1' -Recurse -File | Where-Object {
        $_.FullName -notmatch "[\\/]build[\\/]$([regex]::Escape($ModuleName))[\\/]" -and $_.FullName -notmatch '[\\/]\.git[\\/]'
    })

}

Describe "Testing the repository with [ $PesterTestName ]" -Skip:$SkipRepository {

    Context 'Generated files are up to date' {

        It 'The source manifest exports every function & alias' {
            { & (Join-Path -Path $BuildPath -ChildPath 'Update-ModuleManifestExports.ps1') -Test } | Should -Not -Throw
        }

        It 'docs/Endpoints.csv tracks every endpoint of the spec & every function' {
            { & (Join-Path -Path $BuildPath -ChildPath 'Update-EndpointCsv.ps1') -Test } | Should -Not -Throw
        }

        It 'Every endpoint of the OpenAPI spec has a function' {
            $Spec = Get-TestSpec
            $Rows = Get-TestEndpointData
            $Operations = foreach ($Path in $Spec.paths.PSObject.Properties) {
                foreach ($Method in 'get', 'post', 'put', 'patch', 'delete') {
                    if ($Path.Value.PSObject.Properties[$Method]) { "$($Method.ToUpperInvariant()) $($Path.Name)" }
                }
            }
            @($Operations).Count | Should -BeGreaterThan 0
            foreach ($Operation in $Operations) {
                $Method, $SpecPath = $Operation -split ' ', 2
                $Row = $Rows | Where-Object { $_.Method -eq $Method -and ($_.EndpointUri -eq "/v2$SpecPath" -or $_.EndpointUri -eq $SpecPath) } | Select-Object -First 1
                $Row | Should -Not -BeNullOrEmpty -Because "[ $Operation ] should be tracked"
                $Row.Function | Should -Not -BeNullOrEmpty -Because "[ $Operation ] should have a function"
            }
        }

        It 'The OpenAPI JSON matches the OpenAPI YAML' -Skip:(-not ($IsCore -and $HasYaml)) {
            { & (Join-Path -Path $BuildPath -ChildPath 'ConvertTo-ModrinthSpecJson.ps1') -Test } | Should -Not -Throw
        }

    }

    Context 'PSScriptAnalyzer [ <Name> ]' -ForEach $ScriptFolders {

        It 'Has no PSScriptAnalyzer findings' {
            $Settings   = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $Settings
            $Results    = @(Invoke-ScriptAnalyzer -Path $Path -Recurse -Settings $Settings | Where-Object { $_.ScriptPath -notmatch "[\\/]build[\\/]$([regex]::Escape($ModuleName))[\\/]" })
            $Summary    = ($Results | ForEach-Object { "$($_.ScriptName):$($_.Line) $($_.RuleName)" }) -join "`n"
            $Results.Count | Should -Be 0 -Because "PSScriptAnalyzer found:`n$Summary"
        }

    }

    Context 'Code style' {

        It 'No script calls a command by an alias' {
            $Module     = Import-PowerShellDataFile -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1")
            $Aliases    = @($Module.AliasesToExport) + @(Get-Alias | Where-Object { -not $_.ModuleName } | ForEach-Object { $_.Name })

            $Found = foreach ($File in $ScriptFiles) {
                $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
                foreach ($Command in $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true)) {
                    $Name = $Command.GetCommandName()
                    if ($Name -and $Aliases -contains $Name) { "$($File.Name):$($Command.Extent.StartLineNumber) $Name" }
                }
            }

            @($Found) | Should -BeNullOrEmpty -Because "aliases were used:`n$($Found -join "`n")"
        }

        It 'Script file names are PascalCase Verb-Noun names' {
            foreach ($File in $ScriptFiles | Where-Object { $_.Extension -eq '.ps1' }) {
                $File.BaseName | Should -Match '^[A-Z][a-z]+-[A-Z][A-Za-z0-9]*(\.Tests)?$|^TestHelper$|^[A-Z][A-Za-z0-9]+\.Tests$|^[A-Z][A-Za-z0-9.]+\.Tests$'
            }
        }

    }

    Context 'Security' {

        It 'No credential is committed' {
            # The OpenAPI spec contains the example token of the official Modrinth documentation, it is not a credential
            $AllowedFiles   = 'Modrinth-openapi.yaml', 'Modrinth-openapi.json'
            $Patterns       = @(
                'mr[a-z]_[A-Za-z0-9]{30,}'                      # Modrinth personal access & OAuth tokens
                'gh[pousr]_[A-Za-z0-9]{30,}'                    # GitHub tokens
                'github_pat_[A-Za-z0-9_]{30,}'                  # GitHub fine grained tokens
                'oy2[a-z0-9]{40,}'                              # NuGet & PowerShell Gallery API keys
                '-----BEGIN [A-Z ]*PRIVATE KEY-----'
            )

            $Files = Get-ChildItem -Path $RootPath -Recurse -File | Where-Object {
                $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.Extension -notin '.png', '.ico', '.pdn', '.zip' -and $_.Name -notin $AllowedFiles
            }

            $Found = foreach ($File in $Files) {
                $Text = [System.IO.File]::ReadAllText($File.FullName)
                foreach ($Pattern in $Patterns) { if ($Text -match $Pattern) { "$($File.FullName.Substring($RootPath.Length)) matches $Pattern" } }
            }

            @($Found) | Should -BeNullOrEmpty -Because "possible credentials were found:`n$($Found -join "`n")"
        }

        It 'Workflows use secrets for credentials & never echo them' {
            foreach ($Workflow in Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath '.github') -ChildPath 'workflows') -Filter '*.yml') {
                $Text = Get-Content -Path $Workflow.FullName -Raw
                $Text | Should -Not -Match '(?i)(echo|Write-Output|Write-Host)[^\n]*(PSGALLERY_API_KEY|GH_TOKEN|secrets\.)' -Because "[ $($Workflow.Name) ] must not print secrets"
                $Text | Should -Match '(?m)^permissions:' -Because "[ $($Workflow.Name) ] must define its permissions"
            }
        }

        It 'No Azure Pipelines definition remains' {
            @(Get-ChildItem -Path $RootPath -Recurse -File -Include 'azure-pipelines*.yml', '*.azure-pipelines.yml' | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' }) | Should -BeNullOrEmpty
        }

    }

}
