function Get-ModrinthTagProjectType {
<#
    .SYNOPSIS
        Gets the Modrinth project types

    .DESCRIPTION
        The Get-ModrinthTagProjectType cmdlet gets an array of valid project types,
        such as mod, modpack, resourcepack, & shader

        A token is not required

    .EXAMPLE
        Get-ModrinthTagProjectType

        Returns all project types

    .NOTES
        Endpoint : GET /v2/tag/project_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagProjectType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagProjectType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/project_type'

    }

}
