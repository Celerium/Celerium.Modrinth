function Get-ModrinthRandomProject {
<#
    .SYNOPSIS
        Gets random Modrinth projects

    .DESCRIPTION
        The Get-ModrinthRandomProject cmdlet gets a list of random projects

        A token is not required

    .PARAMETER Count
        The number of random projects to return (0 - 100)

    .EXAMPLE
        Get-ModrinthRandomProject -Count 10

        Returns 10 random projects

    .NOTES
        Endpoint : GET /v2/projects_random

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthRandomProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthRandomProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(0, 100)]
        [int]$Count
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Count'

        Invoke-ModrinthRequest -Method GET -ResourceUri '/projects_random' -QueryParameter $QueryParameter

    }

}
