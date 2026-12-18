function Remove-ModrinthUserIcon {
<#
    .SYNOPSIS
        Removes the avatar of a Modrinth user

    .DESCRIPTION
        The Remove-ModrinthUserIcon cmdlet removes the avatar (icon) of a user

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Remove-ModrinthUserIcon -Id 'my_user'

        Removes the avatar of the user my_user after asking for confirmation

    .EXAMPLE
        Remove-ModrinthUserIcon -Id 'my_user' -Confirm:$false

        Removes the avatar of the user my_user without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/user/{id|username}/icon
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Remove-ModrinthUserIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthUserIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", 'Remove the avatar')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/icon" -Authentication Required
        }

    }

}
