function New-ModrinthUserPayout {
<#
    .SYNOPSIS
        Withdraws the payout balance of a Modrinth user to PayPal or Venmo

    .DESCRIPTION
        The New-ModrinthUserPayout cmdlet withdraws an amount of the payout balance of a user
        to the payout wallet (PayPal or Venmo) of the user

        WARNING: This is a financial operation that moves real money. Certain amounts get
        withheld for fees. Do not use this cmdlet without first acknowledging the warnings on
        the corresponding withdrawal page of the Modrinth website

        Confirmation is always asked unless -Confirm:$false is used

        Requires a token with the PAYOUTS_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Amount
        The amount to withdraw

    .EXAMPLE
        New-ModrinthUserPayout -Id 'my_user' -Amount 10

        Withdraws 10 from the payout balance of the user my_user to the payout wallet after asking for confirmation

    .EXAMPLE
        New-ModrinthUserPayout -Id 'my_user' -Amount 10 -WhatIf

        Shows what would happen without withdrawing anything

    .NOTES
        Endpoint : POST /v2/user/{id|username}/payouts
        Scope    : PAYOUTS_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/New-ModrinthUserPayout.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthUserPayout')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Amount
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Amount'

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Withdraw [ $Amount ] from the payout balance to the payout wallet (fees may apply, see the Modrinth website)")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/payouts" -QueryParameter $QueryParameter -Authentication Required
        }

    }

}
