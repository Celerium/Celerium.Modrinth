function New-ModrinthVersionSchedule {
<#
    .SYNOPSIS
        Schedules the release of a Modrinth version

    .DESCRIPTION
        The New-ModrinthVersionSchedule cmdlet schedules a version to change to the
        requested status at a specific time

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Id
        The ID of the version

    .PARAMETER Time
        The date & time when the requested status is applied

        The time is converted to UTC & sent in the ISO 8601 format

    .PARAMETER RequestedStatus
        The requested status when scheduling the version for release

        The API documentation shares this list with the project schedule (approved, archived,
        unlisted, private, & draft), the version status listed is also allowed because the
        API validates this value as a version status

        Allowed values:
        'listed', 'approved', 'archived', 'unlisted', 'private', 'draft'

    .EXAMPLE
        New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time (Get-Date).AddDays(1) -RequestedStatus listed

        Schedules the version IIJJKKLL to be listed in one day after asking for confirmation

    .EXAMPLE
        New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time '2030-01-01T12:00:00Z' -RequestedStatus unlisted -Confirm:$false

        Schedules the version IIJJKKLL to be unlisted at the defined time without asking for confirmation

    .NOTES
        Endpoint : POST /v2/version/{id}/schedule
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionSchedule.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthVersionSchedule')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [datetime]$Time,

        [Parameter(Mandatory = $true)]
        [ValidateSet('listed', 'approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus
    )

    process {

        $RequestBody = @{
            time                = $Time.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            requested_status    = $RequestedStatus
        }

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", "Schedule the status [ $RequestedStatus ] at [ $($RequestBody.time) ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))/schedule" -Body $RequestBody -Authentication Required
        }

    }

}
