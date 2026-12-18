function Get-ModrinthTagCategory {
<#
    .SYNOPSIS
        Gets the Modrinth categories

    .DESCRIPTION
        The Get-ModrinthTagCategory cmdlet gets an array of categories, their icons,
        & the project types that they are applicable to

        A token is not required

    .EXAMPLE
        Get-ModrinthTagCategory

        Returns all categories

    .EXAMPLE
        Get-ModrinthTagCategory | Where-Object { $_.project_type -eq 'mod' }

        Returns the categories that are applicable to mods

    .NOTES
        Endpoint : GET /v2/tag/category

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagCategory.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagCategory')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/category'

    }

}
