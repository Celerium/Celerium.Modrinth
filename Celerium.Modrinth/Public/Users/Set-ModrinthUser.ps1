function Set-ModrinthUser {
<#
    .SYNOPSIS
        Modifies a Modrinth user

    .DESCRIPTION
        The Set-ModrinthUser cmdlet modifies the properties of a user

        Only the parameters that are used are sent, all other properties of the user are not changed

        The OpenAPI spec lists username as a required property of the request body, but this is a
        partial update so -Username is optional & is only sent when it is used. If the API rejects
        a request without a username, use -Username with the current username of the user

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Username
        The username of the user

    .PARAMETER Name
        The display name of the user

        Use -AdditionalProperty @{ name = $null } to remove the display name

    .PARAMETER Email
        The email of the user

        Use -AdditionalProperty @{ email = $null } to remove the email

    .PARAMETER Bio
        A description of the user

    .PARAMETER PayoutData
        The payout data of the user, a hashtable with any of the keys payout_wallet,
        payout_wallet_type, & payout_address, such as
        @{ payout_wallet = 'paypal'; payout_wallet_type = 'email'; payout_address = 'support@modrinth.com' }

        payout_wallet allowed values: 'paypal', 'venmo'
        payout_wallet_type allowed values: 'email', 'phone', 'user_handle'

        The payout balance cannot be modified

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ name = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthUser -Id 'my_user' -Bio 'My short biography'

        Changes the bio of the user my_user after asking for confirmation

    .EXAMPLE
        Set-ModrinthUser -Id 'my_user' -Name 'My User' -Confirm:$false

        Changes the display name of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/user/{id|username}
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUser.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthUser')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Username,

        [Parameter(Mandatory = $false)]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [string]$Email,

        [Parameter(Mandatory = $false)]
        [string]$Bio,

        [Parameter(Mandatory = $false)]
        [hashtable]$PayoutData,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Username', 'Name', 'Email', 'Bio', 'PayoutData'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
