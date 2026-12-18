<#
.SYNOPSIS
    Pester tests for PSScriptAnalyzer rules against the module files

.DESCRIPTION
    Runs PSScriptAnalyzer once with build\PSScriptAnalyzerSettings.psd1 against the module folder
    (source or built) & verifies that every file has no warnings or errors

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\tests\PSScriptAnalyzer.Tests.ps1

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
    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModuleFiles = @(Get-ChildItem -Path $ModulePath -Include '*.ps1', '*.psm1', '*.psd1' -Recurse | ForEach-Object { @{ Name = $_.Name; FullName = $_.FullName } })

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }

    $ModulePath     = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $SettingsPath   = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'build') -ChildPath 'PSScriptAnalyzerSettings.psd1'

    $AnalyzerResults = @(Invoke-ScriptAnalyzer -Path $ModulePath -Recurse -Settings $SettingsPath)

}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    It 'Has no PSScriptAnalyzer findings in [ <Name> ]' -ForEach $ModuleFiles {

        $FileResults = @($AnalyzerResults | Where-Object { $_.ScriptPath -eq $FullName })
        $Summary = ($FileResults | ForEach-Object { "$($_.RuleName) (line $($_.Line)): $($_.Message)" }) -join "`n"
        $FileResults.Count | Should -Be 0 -Because "PSScriptAnalyzer found:`n$Summary"

    }

}
