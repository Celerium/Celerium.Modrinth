function Get-ModrinthTagGameVersion {
<#
    .SYNOPSIS
        Gets the Modrinth game versions

    .DESCRIPTION
        The Get-ModrinthTagGameVersion cmdlet gets an array of game versions & information about them,
        the version type, the release date, & whether it is a major version

        A token is not required

    .EXAMPLE
        Get-ModrinthTagGameVersion

        Returns all game versions

    .EXAMPLE
        Get-ModrinthTagGameVersion | Where-Object { $_.version_type -eq 'release' -and $_.major }

        Returns the major release game versions

    .NOTES
        Endpoint : GET /v2/tag/game_version

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagGameVersion.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagGameVersion')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/game_version'

    }

}
