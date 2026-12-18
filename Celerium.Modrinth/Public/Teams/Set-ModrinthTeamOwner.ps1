function Set-ModrinthTeamOwner {
<#
    .SYNOPSIS
        Transfers the ownership of a Modrinth team to another user

    .DESCRIPTION
        The Set-ModrinthTeamOwner cmdlet transfers the ownership of a team to another
        user, the new owner must be identified by its ID

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID of the new owner

    .EXAMPLE
        Set-ModrinthTeamOwner -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH'

        Transfers the ownership of the team MMNNOOPP to the user EEFFGGHH after asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/team/{id}/owner
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamOwner.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthTeamOwner')]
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

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Transfer the ownership to the user [ $UserId ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/owner" -Body $RequestBody -Authentication Required
        }

    }

}
