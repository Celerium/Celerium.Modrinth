function Get-ModrinthUserPayout {
<#
    .SYNOPSIS
        Gets the payout history of a Modrinth user

    .DESCRIPTION
        The Get-ModrinthUserPayout cmdlet gets the payout history of a user

        Requires a token with the PAYOUTS_READ scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserPayout -Id 'my_user'

        Returns the payout history of the user my_user

    .EXAMPLE
        (Get-ModrinthUser).id | Get-ModrinthUserPayout

        Returns the payout history of the user of the token

    .NOTES
        Endpoint : GET /v2/user/{id|username}/payouts
        Scope    : PAYOUTS_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserPayout.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserPayout')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/payouts" -Authentication Required

    }

}
