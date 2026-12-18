function Get-ModrinthTagSideType {
<#
    .SYNOPSIS
        Gets the Modrinth side types

    .DESCRIPTION
        The Get-ModrinthTagSideType cmdlet gets an array of valid side types,
        such as required, optional, unsupported, & unknown

        A token is not required

    .EXAMPLE
        Get-ModrinthTagSideType

        Returns all side types

    .NOTES
        Endpoint : GET /v2/tag/side_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagSideType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagSideType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/side_type'

    }

}
