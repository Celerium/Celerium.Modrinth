<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Install-Prerequisites.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org
        Updated: 2026-12-18

    TODO:

.SYNOPSIS
    Installs the prerequisites needed to build, test, & document Celerium.Modrinth

.DESCRIPTION
    The Install-Prerequisites script installs the PowerShell modules that are needed to build,
    test, & document the module

    By default the versions pinned in build\Dependencies.psd1 are installed, so every build uses
    the same versions. Use -Latest to install the latest stable version of each module instead,
    for example to test a dependency update before the pinned versions are changed

    The script works on Windows PowerShell 5.1, PowerShell 7+, Linux, & macOS & returns the
    name, version, & path of every module so the versions used by a build are recorded in its log

.PARAMETER Modules
    Defines one or more modules to install

    Default value: every module in build\Dependencies.psd1

.PARAMETER Latest
    Installs the latest stable version instead of the pinned version

.EXAMPLE
    .\Install-Prerequisites.ps1

    Installs the pinned version of every module

.EXAMPLE
    .\Install-Prerequisites.ps1 -Modules Pester, PSScriptAnalyzer

    Installs the pinned versions of Pester & PSScriptAnalyzer

.EXAMPLE
    .\Install-Prerequisites.ps1 -Latest

    Installs the latest stable version of every module & reports the versions

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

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
    [string[]]$Modules,

    [Parameter(Mandatory = $false)]
    [switch]$Latest
)

$ErrorActionPreference = 'Stop'

try {

    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $Dependencies   = (Import-PowerShellDataFile -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Dependencies.psd1')).Modules

    if (-not $Modules) { $Modules = @($Dependencies.Keys | Sort-Object) }

    if ($PSEdition -eq 'Desktop') {

        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

        $PackageProvider = Get-PackageProvider -ListAvailable | Where-Object { $_.Name -eq 'NuGet' -and $_.Version -ge [version]'2.8.5.201' }
        if (-not $PackageProvider -and $PSCmdlet.ShouldProcess('NuGet', 'Install package provider')) {
            Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force > $null
        }

    }

    foreach ($Module in $Modules) {

        if (-not $Dependencies.ContainsKey($Module) -and -not $Latest) { throw "[ $Module ] is not pinned in build/Dependencies.psd1, add it or use -Latest" }

        $RequiredVersion = if ($Latest) { (Find-Module -Name $Module -Repository PSGallery).Version.ToString() } else { $Dependencies[$Module] }

        $Installed = Get-Module -Name $Module -ListAvailable | Where-Object { $_.Version -eq [version]($RequiredVersion -split '-')[0] } | Select-Object -First 1

        if (-not $Installed -and $PSCmdlet.ShouldProcess("$Module $RequiredVersion", 'Install module')) {

            Write-Verbose "Installing [ $Module $RequiredVersion ]"

            $InstallParams = @{
                Name                = $Module
                RequiredVersion     = $RequiredVersion
                Repository          = 'PSGallery'
                Scope               = 'CurrentUser'
                Force               = $true
                AllowClobber        = $true
                SkipPublisherCheck  = $true
            }
            Install-Module @InstallParams

            $Installed = Get-Module -Name $Module -ListAvailable | Where-Object { $_.Version -eq [version]($RequiredVersion -split '-')[0] } | Select-Object -First 1

        }

        [PSCustomObject]@{
            Name    = $Module
            Version = $RequiredVersion
            Pinned  = $Dependencies[$Module]
            Path    = if ($Installed) { $Installed.ModuleBase } else { $null }
        }

    }

}
catch {
    Write-Error $_
    exit 1
}
