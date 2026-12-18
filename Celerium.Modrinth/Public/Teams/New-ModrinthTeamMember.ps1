function New-ModrinthTeamMember {
<#
    .SYNOPSIS
        Adds a user to a Modrinth team

    .DESCRIPTION
        The New-ModrinthTeamMember cmdlet invites a user to a team. The user must accept the
        invite (see New-ModrinthTeamJoin) to become a member of the team

        The user must be identified by its ID, usernames cannot be used

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID of the user to add, usernames cannot be used

    .EXAMPLE
        New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH'

        Adds the user EEFFGGHH to the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId (Get-ModrinthUser -Id 'my_user').id -Confirm:$false

        Adds the user my_user to the team MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : POST /v2/team/{id}/members
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'UserId'

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Add the user [ $UserId ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/members" -Body $RequestBody -Authentication Required
        }

    }

}
