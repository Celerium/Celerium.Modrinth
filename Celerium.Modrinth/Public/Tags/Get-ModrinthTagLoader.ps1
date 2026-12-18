function Get-ModrinthTagLoader {
<#
    .SYNOPSIS
        Gets the Modrinth loaders

    .DESCRIPTION
        The Get-ModrinthTagLoader cmdlet gets an array of loaders, their icons,
        & the project types that they support

        A token is not required

    .EXAMPLE
        Get-ModrinthTagLoader

        Returns all loaders

    .EXAMPLE
        Get-ModrinthTagLoader | Where-Object { $_.supported_project_types -contains 'modpack' }

        Returns the loaders that support modpacks

    .NOTES
        Endpoint : GET /v2/tag/loader

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLoader.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagLoader')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/loader'

    }

}
