<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Invoke-ModuleBuild.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-18

    TODO:

.SYNOPSIS
    Builds & prepares a PowerShell module for deployment

.DESCRIPTION
    The Invoke-ModuleBuild.ps1 script builds & prepares a PowerShell module for deployment
    with the ModuleBuilder module

    The built module is saved to build\<ModuleName>\<Version> & contains only:
        - <ModuleName>.psd1 - The manifest of the built module (version, functions, & aliases)
        - <ModuleName>.psm1 - Every private & public function combined into a single file

    The output folder is emptied before the build so that no old file is left behind, and the
    build fails when the output folder contains any other file

.PARAMETER ModuleName
    The name of the module to build

    Default value: Celerium.Modrinth

.PARAMETER Version
    The module version (must be a valid System.Version such as PowerShell supports for modules)

    Default value: the ModuleVersion of the source manifest

.EXAMPLE
    .\Invoke-ModuleBuild.ps1

    Builds the version of the source manifest to build\Celerium.Modrinth\<Version>

.EXAMPLE
    .\Invoke-ModuleBuild.ps1 -Version 1.2.3

    Builds the module to build\Celerium.Modrinth\1.2.3

.INPUTS
    N/A

.OUTPUTS
    System.IO.DirectoryInfo

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$Version
)

$StartDate = Get-Date

try {

    # Not a #Requires statement because that prevents the exit code from reaching the caller when run with -File
    Import-Module -Name ModuleBuilder -MinimumVersion 3.2.18 -ErrorAction Stop -Verbose:$false

    $RootPath           = Split-Path -Path $PSScriptRoot -Parent
    $SourceManifest     = Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
    $OutputDirectory    = Join-Path -Path $RootPath -ChildPath 'build'

    if (-not $Version) { $Version = (Import-PowerShellDataFile -Path $SourceManifest).ModuleVersion }
    $null = [System.Version]$Version

    $VersionPath = Join-Path -Path (Join-Path -Path $OutputDirectory -ChildPath $ModuleName) -ChildPath $Version

    if (-not $PSCmdlet.ShouldProcess($VersionPath, "Build $ModuleName $Version")) { return }

    if (Test-Path -Path $VersionPath) { Remove-Item -Path $VersionPath -Recurse -Force }

    $Params = @{
        SourcePath          = $SourceManifest
        OutputDirectory     = $OutputDirectory
        Version             = $Version
        SourceDirectories   = @('Private', 'Public')
        PublicFilter        = @('Private/*.ps1', 'Public/*.ps1')
        Verbose             = $VerbosePreference -eq 'Continue'
    }
    Build-Module @Params

    # The built module is a single psm1 file, so the source NestedModules are removed from the built manifest
    $BuiltManifest = Join-Path -Path $VersionPath -ChildPath "$ModuleName.psd1"
    Update-Metadata -Path $BuiltManifest -PropertyName NestedModules -Value @()

    # ModuleBuilder exports a function for every file name, the source manifest lists the real functions & aliases
    $SourceData = Import-PowerShellDataFile -Path $SourceManifest
    Update-Metadata -Path $BuiltManifest -PropertyName FunctionsToExport -Value @($SourceData.FunctionsToExport)
    Update-Metadata -Path $BuiltManifest -PropertyName AliasesToExport -Value @($SourceData.AliasesToExport)
    $Content = (Get-Content -Path $BuiltManifest -Raw) -replace 'NestedModules = @\(\)', '# NestedModules = @()'
    [System.IO.File]::WriteAllText($BuiltManifest, $Content, (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false))

    $Unexpected = @(Get-ChildItem -Path $VersionPath -Recurse -Force | Where-Object { $_.Name -notin "$ModuleName.psd1", "$ModuleName.psm1" })
    if ($Unexpected.Count) { throw "The built module contains unexpected files: $($Unexpected.FullName -join ', ')" }

    $Manifest = Test-ModuleManifest -Path $BuiltManifest -ErrorAction Stop
    if ($Manifest.Version -ne [System.Version]$Version) { throw "The built manifest version [ $($Manifest.Version) ] is not [ $Version ]" }

    Write-Verbose "Built [ $ModuleName $Version ] with [ $($Manifest.ExportedFunctions.Count) ] functions & [ $($Manifest.ExportedAliases.Count) ] aliases"
    Get-Item -Path $VersionPath

}
catch {
    Write-Error $_
    exit 1
}

Write-Verbose "Time to complete: $((New-TimeSpan -Start $StartDate -End (Get-Date)).ToString())"
