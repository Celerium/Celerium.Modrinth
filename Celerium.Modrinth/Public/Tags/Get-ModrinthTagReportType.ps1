function Get-ModrinthTagReportType {
<#
    .SYNOPSIS
        Gets the Modrinth report types

    .DESCRIPTION
        The Get-ModrinthTagReportType cmdlet gets an array of valid report types,
        such as spam, copyright, inappropriate, malicious, name-squatting, & other

        A token is not required

    .EXAMPLE
        Get-ModrinthTagReportType

        Returns all report types

    .NOTES
        Endpoint : GET /v2/tag/report_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagReportType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagReportType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/report_type'

    }

}
