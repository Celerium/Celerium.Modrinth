<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-ReleaseState.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Determines which release steps are still needed for a module version

.DESCRIPTION
    The Get-ReleaseState.ps1 script is used by the release workflow before anything is published.
    It checks each part of a release so that a retried or repeated release never publishes,
    tags, or adds a changelog entry twice:

        - PowerShell Gallery    - Is the version already published?
        - Git tag               - Does the v<Version> tag exist & on which commit?
        - GitHub release        - Does the v<Version> release exist?
        - CHANGELOG.md          - Does the changelog already have a v<Version> entry?
        - Build output          - Is build/<ModuleName>/<Version> committed?

    The script fails clearly when the version cannot safely be reused:

        - The v<Version> tag exists on a different commit than the one being released
        - The version is already published to the PowerShell Gallery with different content than
          the module that was built from this commit (the psm1 files are compared by SHA256)

    The results are written to $env:GITHUB_OUTPUT when the script runs in GitHub Actions

.PARAMETER ModuleName
    The name of the module

.PARAMETER Version
    The module version

.PARAMETER Commit
    The commit that is being released

    Default value: the current commit (git rev-parse HEAD)

.PARAMETER BuiltModulePath
    The folder of the built module, which is compared with a version that is already published

    Default value: build/<ModuleName>/<Version>

.PARAMETER SkipGallery
    Does not query the PowerShell Gallery (used by tests)

.EXAMPLE
    ./build/workflows/Get-ReleaseState.ps1 -ModuleName Celerium.Modrinth -Version 1.0.0

    Returns which release steps are needed for version 1.0.0

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

#Requires -Version 7.0

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [string]$Commit,

    [Parameter(Mandatory = $false)]
    [string]$BuiltModulePath,

    [Parameter(Mandatory = $false)]
    [switch]$SkipGallery
)

$ErrorActionPreference = 'Stop'

$RootPath   = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
$Tag        = "v$Version"

if (-not $Commit)           { $Commit = (git -C $RootPath rev-parse HEAD).Trim() }
if (-not $BuiltModulePath)  { $BuiltModulePath = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }

#Region     [ Git tag ]

$TagCommit = $null
$TagLines = @(git -C $RootPath ls-remote --tags origin "refs/tags/$Tag" "refs/tags/$Tag^{}" 2>$null)
if ($LASTEXITCODE -eq 0 -and $TagLines.Count) {
    # An annotated tag lists the tag object & the commit (^{}), the commit is used
    $Peeled     = $TagLines | Where-Object { $_ -match '\^\{\}$' } | Select-Object -First 1
    $TagLine    = if ($Peeled) { $Peeled } else { $TagLines[0] }
    $TagCommit  = ($TagLine -split '\s+')[0]
}

if ($TagCommit -and $TagCommit -ne $Commit) {
    throw "The tag [ $Tag ] already exists on commit [ $TagCommit ], not on the commit being released [ $Commit ]. Increase the module version to release this commit"
}

#EndRegion  [ Git tag ]

#Region     [ GitHub release ]

$ReleaseExists = $false
if (Get-Command -Name gh -ErrorAction SilentlyContinue) {
    gh release view $Tag *> $null
    $ReleaseExists = $LASTEXITCODE -eq 0
    $global:LASTEXITCODE = 0
}

#EndRegion  [ GitHub release ]

#Region     [ PowerShell Gallery ]

$Published = $false
if (-not $SkipGallery) {

    $GalleryModule = Find-Module -Name $ModuleName -RequiredVersion $Version -Repository PSGallery -ErrorAction SilentlyContinue
    $Published = [bool]$GalleryModule

    if ($Published) {

        $LocalPsm1 = Join-Path -Path $BuiltModulePath -ChildPath "$ModuleName.psm1"
        if (-not (Test-Path -Path $LocalPsm1 -PathType Leaf)) { throw "[ $ModuleName $Version ] is already published, build the module first so that it can be compared with the published version" }

        $TempPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "ReleaseState-$([guid]::NewGuid().ToString('N'))"
        try {
            Save-Module -Name $ModuleName -RequiredVersion $Version -Repository PSGallery -Path $TempPath -Force
            $PublishedPsm1 = Get-ChildItem -Path $TempPath -Filter "$ModuleName.psm1" -Recurse -File | Select-Object -First 1

            $LocalHash      = (Get-FileHash -Path $LocalPsm1 -Algorithm SHA256).Hash
            $PublishedHash  = if ($PublishedPsm1) { (Get-FileHash -Path $PublishedPsm1.FullName -Algorithm SHA256).Hash } else { '' }

            if ($LocalHash -ne $PublishedHash) {
                throw "[ $ModuleName $Version ] is already published to the PowerShell Gallery with different content than this commit. Increase the module version"
            }
        }
        finally {
            Remove-Item -Path $TempPath -Recurse -Force -ErrorAction SilentlyContinue
        }

    }

}

#EndRegion  [ PowerShell Gallery ]

#Region     [ Changelog & build output ]

$ChangelogPath      = Join-Path -Path $RootPath -ChildPath 'CHANGELOG.md'
$ChangelogUpdated   = (Test-Path -Path $ChangelogPath) -and ((Get-Content -Path $ChangelogPath -Raw) -match "(?m)^## \[$([regex]::Escape($Tag))\]")

$RelativeBuildPath  = "build/$ModuleName/$Version"
$BuildCommitted     = [bool](git -C $RootPath ls-files -- "$RelativeBuildPath/$ModuleName.psm1" 2>$null)

#EndRegion  [ Changelog & build output ]

$State = [PSCustomObject]@{
    ModuleName          = $ModuleName
    Version             = $Version
    Tag                 = $Tag
    Commit              = $Commit
    TagCommit           = $TagCommit
    Published           = $Published
    ReleaseExists       = $ReleaseExists
    ChangelogUpdated    = $ChangelogUpdated
    BuildCommitted      = $BuildCommitted
    PublishNeeded       = -not $Published
    ReleaseNeeded       = -not $ReleaseExists
    CommitNeeded        = -not ($ChangelogUpdated -and $BuildCommitted)
}

if ($env:GITHUB_OUTPUT) {
    @(
        "tag=$Tag"
        "publish_needed=$($State.PublishNeeded.ToString().ToLowerInvariant())"
        "release_needed=$($State.ReleaseNeeded.ToString().ToLowerInvariant())"
        "commit_needed=$($State.CommitNeeded.ToString().ToLowerInvariant())"
    ) | Add-Content -Path $env:GITHUB_OUTPUT -Encoding utf8
}

$State
