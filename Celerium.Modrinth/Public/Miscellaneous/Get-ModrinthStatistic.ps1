function Get-ModrinthStatistic {
<#
    .SYNOPSIS
        Gets statistics about Modrinth

    .DESCRIPTION
        The Get-ModrinthStatistic cmdlet gets various statistics about this Modrinth instance,
        the number of projects, versions, version files, & authors (users with projects)

        A token is not required

    .EXAMPLE
        Get-ModrinthStatistic

        Returns the number of projects, versions, files, & authors on Modrinth

    .NOTES
        Endpoint : GET /v2/statistics

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthStatistic.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthStatistic')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/statistics'

    }

}
