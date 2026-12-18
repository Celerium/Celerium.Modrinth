<#
.SYNOPSIS
    Shows the details of a Modrinth project

.DESCRIPTION
    The Get-ModrinthProject.ps1 example script returns a summary of a project with its
    latest versions, its team members, & its dependencies

    Only read requests are made & no token is needed for public projects. When a token is set
    (Add-ModrinthAPIKey or the MODRINTH_API_KEY environment variable) it is used, so private
    projects that the token can access are also returned

.PARAMETER Id
    The ID or slug of the project

.PARAMETER Loader
    Only include versions for this loader, such as fabric

.PARAMETER GameVersion
    Only include versions for this Minecraft version, such as 1.20.1

.PARAMETER VersionCount
    The number of latest versions to include

.EXAMPLE
    .\Get-ModrinthProject.ps1 -Id sodium

    Returns a summary of the sodium project

.EXAMPLE
    .\Get-ModrinthProject.ps1 -Id sodium -Loader fabric -GameVersion 1.20.1 -VersionCount 3

    Returns a summary of the sodium project with its 3 latest Fabric versions for Minecraft 1.20.1

.NOTES
    Endpoint : GET /v2/project/{id|slug}, GET /v2/project/{id|slug}/version, GET /v2/project/{id|slug}/members, GET /v2/project/{id|slug}/dependencies

.LINK
    https://github.com/Celerium/Celerium.Modrinth/tree/main/examples
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Id,

    [Parameter(Mandatory = $false)]
    [string]$Loader,

    [Parameter(Mandatory = $false)]
    [string]$GameVersion,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 100)]
    [int]$VersionCount = 5
)

if (-not (Get-Command -Name Get-ModrinthProject -ErrorAction SilentlyContinue)) {
    $SourceManifest = Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Celerium.Modrinth') -ChildPath 'Celerium.Modrinth.psd1'
    if (Test-Path -Path $SourceManifest) { Import-Module -Name $SourceManifest -ErrorAction Stop }
    else { Import-Module -Name Celerium.Modrinth -ErrorAction Stop }
}

$Project = Get-ModrinthProject -Id $Id

$VersionParams = @{ ProjectId = $Project.id; IncludeChangelog = $false }
if ($Loader)        { $VersionParams.Loaders        = $Loader }
if ($GameVersion)   { $VersionParams.GameVersions   = $GameVersion }

$Versions       = @(Get-ModrinthVersion @VersionParams | Sort-Object -Property date_published -Descending | Select-Object -First $VersionCount)
$Members        = @(Get-ModrinthTeamMember -ProjectId $Project.id)
$Dependencies   = Get-ModrinthProjectDependency -Id $Project.id

[PSCustomObject]@{
    Id              = $Project.id
    Slug            = $Project.slug
    Title           = $Project.title
    Description     = $Project.description
    ProjectType     = $Project.project_type
    Downloads       = $Project.downloads
    Followers       = $Project.followers
    Categories      = $Project.categories -join ', '
    License         = $Project.license.id
    Updated         = $Project.updated
    Url             = "https://modrinth.com/$($Project.project_type)/$($Project.slug)"
    Members         = @($Members | ForEach-Object { "$($_.user.username) ($($_.role))" }) -join ', '
    Dependencies    = @($Dependencies.projects).Count
    LatestVersions  = @($Versions | ForEach-Object {
                        [PSCustomObject]@{
                            VersionNumber   = $_.version_number
                            Type            = $_.version_type
                            Loaders         = $_.loaders -join ', '
                            GameVersions    = $_.game_versions -join ', '
                            Published       = $_.date_published
                        }
                    })
}
