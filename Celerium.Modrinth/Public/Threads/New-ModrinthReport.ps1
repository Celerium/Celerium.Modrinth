function New-ModrinthReport {
<#
    .SYNOPSIS
        Reports a Modrinth project, user, or version

    .DESCRIPTION
        The New-ModrinthReport cmdlet brings a project, user, or version to the
        attention of the moderators by reporting it

        The valid report types are returned by the GET /v2/tag/report_type endpoint

        Requires a token with the REPORT_CREATE scope

    .PARAMETER ReportType
        The type of the report being sent, such as copyright

    .PARAMETER ItemId
        The ID of the item (project, version, or user) being reported

    .PARAMETER ItemType
        The type of the item being reported

        Allowed values:
        'project', 'user', 'version'

    .PARAMETER Body
        The extended explanation of the report (markdown)

    .EXAMPLE
        New-ModrinthReport -ReportType 'copyright' -ItemId 'EEFFGGHH' -ItemType project -Body 'This is a reupload of my mod, AABBCCDD!'

        Reports the project EEFFGGHH for copyright after asking for confirmation & returns the report

    .NOTES
        Endpoint : POST /v2/report
        Scope    : REPORT_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthReport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthReport')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ReportType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ItemId,

        [Parameter(Mandatory = $true)]
        [ValidateSet('project', 'user', 'version')]
        [string]$ItemType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Body
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'ReportType', 'ItemId', 'ItemType', 'Body'

        if ($PSCmdlet.ShouldProcess("$ItemType [ $ItemId ]", "Report as [ $ReportType ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri '/report' -Body $RequestBody -Authentication Required
        }

    }

}
