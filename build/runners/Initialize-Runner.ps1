<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Initialize-Runner.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Prepares a GitHub Actions runner to build & test the module

.DESCRIPTION
    The Initialize-Runner.ps1 script is the first step of every GitHub Actions job that builds,
    tests, or documents the module. It works on Windows PowerShell 5.1 & PowerShell 7+ on
    Windows, Linux, & macOS runners:

        - Reports the operating system & PowerShell version
        - Installs the pinned module versions from build/Dependencies.psd1 with build/Install-Prerequisites.ps1
        - Writes the versions that were used to the job summary so that every build is reproducible

.PARAMETER Modules
    The modules to install

    Default value: every module in build/Dependencies.psd1

.EXAMPLE
    ./build/runners/Initialize-Runner.ps1 -Modules Pester, PSScriptAnalyzer

    Installs the pinned versions of Pester & PSScriptAnalyzer & reports the environment

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string[]]$Modules
)

$ErrorActionPreference = 'Stop'

$RootPath = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent

$Platform = if ($PSVersionTable.PSEdition -eq 'Desktop') { 'Windows' } elseif ($IsWindows) { 'Windows' } elseif ($IsMacOS) { 'macOS' } else { 'Linux' }

$InstallParams = @{}
if ($Modules) { $InstallParams.Modules = $Modules }

$Installed = @(& (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Install-Prerequisites.ps1') @InstallParams)
if ($LASTEXITCODE) { throw 'The prerequisites could not be installed' }

$Summary = [System.Collections.Generic.List[string]]::new()
$Summary.Add("### Environment - $Platform $($PSVersionTable.PSEdition) PowerShell $($PSVersionTable.PSVersion)")
$Summary.Add('')
$Summary.Add('| Module | Version |')
$Summary.Add('|--------|---------|')
foreach ($Module in $Installed) { $Summary.Add("| $($Module.Name) | $($Module.Version) |") }

$Summary | Write-Output

if ($env:GITHUB_STEP_SUMMARY) { Add-Content -Path $env:GITHUB_STEP_SUMMARY -Value ($Summary + '') -Encoding UTF8 }
