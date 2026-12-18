function Remove-ModrinthTeamMember {
<#
    .SYNOPSIS
        Removes a member from a Modrinth team

    .DESCRIPTION
        The Remove-ModrinthTeamMember cmdlet removes a member from a team

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID or username of the user

    .EXAMPLE
        Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user'

        Removes the user my_user from the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH' -Confirm:$false

        Removes the user EEFFGGHH from the team MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/team/{id}/members/{id|username}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Remove-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Remove the member [ $UserId ]")) {
            $ResourceUri = "/team/$([System.Uri]::EscapeDataString($TeamId))/members/$([System.Uri]::EscapeDataString($UserId))"
            Invoke-ModrinthRequest -Method DELETE -ResourceUri $ResourceUri -Authentication Required
        }

    }

}
