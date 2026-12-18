<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Update-Changelog.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Adds the notes of a release to CHANGELOG.md

.DESCRIPTION
    The Update-Changelog.ps1 script adds a release entry, newest first, below the
    <!-- releases --> marker of CHANGELOG.md

    The script is idempotent: when the changelog already has an entry for the tag, nothing is
    changed. This keeps a retried release workflow from adding a duplicate entry

    Headings in the release notes are moved down one level so that they sit below the release heading

.PARAMETER Tag
    The tag of the release, such as v1.0.0

.PARAMETER Notes
    The release notes (markdown)

.PARAMETER ReleaseUrl
    The url of the GitHub release

.PARAMETER Date
    The release date

    Default value: the current UTC date

.PARAMETER Path
    The path of the changelog

    Default value: CHANGELOG.md in the root of the repository

.EXAMPLE
    ./build/workflows/Update-Changelog.ps1 -Tag v1.0.0 -Notes '* Initial release' -ReleaseUrl 'https://github.com/Celerium/Celerium.Modrinth/releases/tag/v1.0.0'

    Adds the v1.0.0 entry to CHANGELOG.md

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^v\d+\.\d+\.\d+')]
    [string]$Tag,

    [Parameter(Mandatory = $false)]
    [AllowEmptyString()]
    [string]$Notes,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ReleaseUrl,

    [Parameter(Mandatory = $false)]
    [datetime]$Date = (Get-Date).ToUniversalTime(),

    [Parameter(Mandatory = $false)]
    [string]$Path = (Join-Path -Path (Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent) -ChildPath 'CHANGELOG.md')
)

$Marker     = '<!-- releases -->'
$Heading    = "## [$Tag]($ReleaseUrl) - $($Date.ToString('yyyy-MM-dd', [System.Globalization.CultureInfo]::InvariantCulture))"

$Content = if (Test-Path -Path $Path -PathType Leaf) { [System.IO.File]::ReadAllText((Resolve-Path -Path $Path).ProviderPath) }
           else { "# Changelog`n`nAll notable changes to this module are listed here, newest first`n`n$Marker`n" }
$Content = $Content -replace "`r`n", "`n"

if ($Content -match "(?m)^## \[$([regex]::Escape($Tag))\]") {
    Write-Verbose "The changelog already contains [ $Tag ]"
    return [PSCustomObject]@{ Path = $Path; Tag = $Tag; Changed = $false }
}

if (-not $Content.Contains($Marker)) { $Content = $Content.TrimEnd() + "`n`n$Marker`n" }

$Body = if ($Notes -and $Notes.Trim()) { (($Notes.Trim() -replace "`r`n", "`n") -replace '(?m)^(#{1,5}) ', '#$1 ') } else { 'No notable changes' }

$End        = $Content.IndexOf($Marker) + $Marker.Length
$Content    = $Content.Substring(0, $End) + "`n`n$Heading`n`n$Body`n`n" + $Content.Substring($End).TrimStart("`n")
$Content    = $Content.TrimEnd() + "`n"

if ($PSCmdlet.ShouldProcess($Path, "Add the [ $Tag ] release")) {
    [System.IO.File]::WriteAllText($Path, $Content, (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false))
}

[PSCustomObject]@{ Path = $Path; Tag = $Tag; Changed = $true }
