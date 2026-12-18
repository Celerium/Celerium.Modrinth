function New-ModrinthProjectSchedule {
<#
    .SYNOPSIS
        Schedules the release of a Modrinth project

    .DESCRIPTION
        The New-ModrinthProjectSchedule cmdlet schedules a project to change to the
        requested status at a specific time

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Time
        The date & time when the requested status is applied

        The time is converted to UTC & sent in the ISO 8601 format

    .PARAMETER RequestedStatus
        The requested status when scheduling the project for release

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

    .EXAMPLE
        New-ModrinthProjectSchedule -Id 'my_project' -Time (Get-Date).AddDays(1) -RequestedStatus approved

        Schedules the project my_project to be approved (public) in one day after asking for confirmation

    .EXAMPLE
        New-ModrinthProjectSchedule -Id 'my_project' -Time '2030-01-01T12:00:00Z' -RequestedStatus unlisted -Confirm:$false

        Schedules the project my_project to be unlisted at the defined time without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/schedule
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectSchedule.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProjectSchedule')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [datetime]$Time,

        [Parameter(Mandatory = $true)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus
    )

    process {

        $RequestBody = @{
            time                = $Time.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            requested_status    = $RequestedStatus
        }

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Schedule the status [ $RequestedStatus ] at [ $($RequestBody.time) ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/schedule" -Body $RequestBody -Authentication Required
        }

    }

}
