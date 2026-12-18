function Set-ModrinthReport {
<#
    .SYNOPSIS
        Modifies a Modrinth report

    .DESCRIPTION
        The Set-ModrinthReport cmdlet modifies the contents of a report or closes/reopens it

        Only the parameters that are used are sent, all other properties of the report are not changed

        Requires a token with the REPORT_WRITE scope

    .PARAMETER Id
        The ID of the report

    .PARAMETER Body
        The contents of the report (markdown)

    .PARAMETER Closed
        Whether the report (& its thread) should be closed

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a parameter

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthReport -Id 'RRSSTTUU' -Body 'This is the updated explanation of the report'

        Changes the contents of the report RRSSTTUU after asking for confirmation

    .EXAMPLE
        Set-ModrinthReport -Id 'RRSSTTUU' -Closed $true -Confirm:$false

        Closes the report RRSSTTUU without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/report/{id}
        Scope    : REPORT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Set-ModrinthReport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthReport')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [bool]$Closed,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Body', 'Closed' -InputObject $AdditionalProperty

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Report [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/report/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
