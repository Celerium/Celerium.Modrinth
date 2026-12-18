function Get-ModrinthReport {
<#
    .SYNOPSIS
        Gets one or more Modrinth reports

    .DESCRIPTION
        The Get-ModrinthReport cmdlet gets the open reports of the user of the token,
        gets a report by its ID, or gets multiple reports at once by their IDs

        Requires a token with the REPORT_READ scope

    .PARAMETER Count
        The maximum number of open reports to return

    .PARAMETER Id
        The ID of the report

    .PARAMETER Ids
        The IDs of the reports

    .EXAMPLE
        Get-ModrinthReport

        Returns the open reports of the user of the token

    .EXAMPLE
        Get-ModrinthReport -Count 100

        Returns up to 100 open reports of the user of the token

    .EXAMPLE
        Get-ModrinthReport -Id 'RRSSTTUU'

        Returns the report with the ID RRSSTTUU

    .EXAMPLE
        Get-ModrinthReport -Ids 'RRSSTTUU', 'VVWWXXYY'

        Returns both reports with a single request

    .NOTES
        Endpoint : GET /v2/report
        Endpoint : GET /v2/report/{id}
        Endpoint : GET /v2/reports
        Scope    : REPORT_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthReport.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Open')]
    [Alias('Get-LabrinthReport')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Open')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Count,

        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'Open' {
                $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Count'
                Invoke-ModrinthRequest -Method GET -ResourceUri '/report' -QueryParameter $QueryParameter -Authentication Required
            }
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/report/$([System.Uri]::EscapeDataString($Id))" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/reports' -QueryParameter @{ ids = $Ids } -Authentication Required }
        }

    }

}
