<#
.SYNOPSIS
    Pester tests for the built module

.DESCRIPTION
    Tests the module that was built by build\Invoke-ModuleBuild.ps1:

        - The versioned output folder contains only the psd1 & psm1 files
        - The psm1 contains every source function
        - The built module imports in a new PowerShell process from a folder outside of the repository,
          so it cannot depend on the source files, & exports every function & alias

    The tests only run against the built target

.PARAMETER ModuleName
    The name of the local module

.PARAMETER Version
    The version of the built module, by default the version of the source manifest

.PARAMETER BuildTarget
    Which version of the module the test run is for, the tests are skipped for 'notBuilt'

.EXAMPLE
    Invoke-Pester -Container (New-PesterContainer -Path .\tests\Build\Build.Tests.ps1 -Data @{ BuildTarget = 'built' })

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
    $SkipBuilt      = $BuildTarget -ne 'built'
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) { $Version = Get-TestModuleVersion -ModuleName $ModuleName }

    $BuiltPath  = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget 'built'
    $SourcePath = Join-Path -Path (Get-TestRootPath) -ChildPath $ModuleName
    $Source     = Import-PowerShellDataFile -Path (Join-Path -Path $SourcePath -ChildPath "$ModuleName.psd1")

}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" -Skip:$SkipBuilt {

    It 'The versioned output folder contains only the psd1 & psm1 files' {
        $Files = @(Get-ChildItem -Path $BuiltPath -Recurse -Force | ForEach-Object { $_.Name } | Sort-Object)
        ($Files -join ',') | Should -Be ((@("$ModuleName.psd1", "$ModuleName.psm1") | Sort-Object) -join ',')
    }

    It 'The built manifest has the build version & the source exports' {
        $Built = Import-PowerShellDataFile -Path (Join-Path -Path $BuiltPath -ChildPath "$ModuleName.psd1")
        $Built.ModuleVersion | Should -Be $Version
        (@($Built.FunctionsToExport | Sort-Object) -join ',') | Should -Be (@($Source.FunctionsToExport | Sort-Object) -join ',')
        (@($Built.AliasesToExport | Sort-Object) -join ',') | Should -Be (@($Source.AliasesToExport | Sort-Object) -join ',')
    }

    It 'The psm1 contains every source function' {
        $Text = Get-Content -Path (Join-Path -Path $BuiltPath -ChildPath "$ModuleName.psm1") -Raw
        foreach ($Function in $Source.FunctionsToExport) { $Text | Should -Match "(?m)^function $([regex]::Escape($Function)) \{" }
    }

    It 'Imports in a new process from a folder outside of the repository' {

        $TempRoot   = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "BuiltModule-$([guid]::NewGuid().ToString('N'))"
        $TempModule = Join-Path -Path (Join-Path -Path $TempRoot -ChildPath $ModuleName) -ChildPath $Version

        try {

            New-Item -Path $TempModule -ItemType Directory -Force > $null
            Copy-Item -Path (Join-Path -Path $BuiltPath -ChildPath '*') -Destination $TempModule -Force

            $Executable = if ($PSVersionTable.PSEdition -eq 'Desktop') { 'powershell' } else { (Get-Process -Id $PID).Path }
            $Script = "`$env:MODRINTH_API_KEY = `$null; Import-Module -Name '$TempModule/$ModuleName.psd1' -ErrorAction Stop; " +
                      "`$Module = Get-Module -Name $ModuleName; " +
                      "[PSCustomObject]@{ Version = `$Module.Version.ToString(); Functions = `$Module.ExportedFunctions.Count; Aliases = `$Module.ExportedAliases.Count; Path = `$Module.Path; BaseUri = (Get-ModrinthBaseURI) } | ConvertTo-Json -Compress"

            $Output = & $Executable -NoProfile -NonInteractive -Command $Script
            $LASTEXITCODE | Should -Be 0
            $Result = ($Output | Select-Object -Last 1) | ConvertFrom-Json

            $Result.Version     | Should -Be $Version
            $Result.Functions   | Should -Be @($Source.FunctionsToExport).Count
            $Result.Aliases     | Should -Be @($Source.AliasesToExport).Count
            $Result.Path        | Should -BeLike "$TempRoot*"
            $Result.BaseUri     | Should -Be 'https://api.modrinth.com/v2'

        }
        finally {
            Remove-Item -Path $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
        }

    }

}
