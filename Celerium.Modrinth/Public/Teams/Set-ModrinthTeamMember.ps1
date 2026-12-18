function Set-ModrinthTeamMember {
<#
    .SYNOPSIS
        Modifies a member of a Modrinth team

    .DESCRIPTION
        The Set-ModrinthTeamMember cmdlet modifies the role, permissions, payouts split,
        or ordering of a member of a team

        Only the parameters that are used are sent, all other properties of the member are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID or username of the user

    .PARAMETER Role
        The role of the member, such as Contributor

    .PARAMETER Permissions
        The permissions of the member in bitfield format

        In order from the first to the tenth bit, the bits are:
        UPLOAD_VERSION (1), DELETE_VERSION (2), EDIT_DETAILS (4), EDIT_BODY (8), MANAGE_INVITES (16),
        REMOVE_MEMBER (32), EDIT_MEMBER (64), DELETE_PROJECT (128), VIEW_ANALYTICS (256), VIEW_PAYOUTS (512)

    .PARAMETER PayoutsSplit
        The split of the payouts that goes to the member. The proportion of the payouts that
        the member gets is its split divided by the sum of the splits of all members

    .PARAMETER Ordering
        The order of the member

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a parameter

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -Role 'Contributor' -Permissions 127

        Changes the role & permissions of the user my_user in the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -PayoutsSplit 50 -Confirm:$false

        Changes the payouts split of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/team/{id}/members/{id|username}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId,

        [Parameter(Mandatory = $false)]
        [string]$Role,

        [Parameter(Mandatory = $false)]
        [int64]$Permissions,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$PayoutsSplit,

        [Parameter(Mandatory = $false)]
        [int]$Ordering,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Role', 'Permissions', 'PayoutsSplit', 'Ordering'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ] member [ $UserId ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            $ResourceUri = "/team/$([System.Uri]::EscapeDataString($TeamId))/members/$([System.Uri]::EscapeDataString($UserId))"
            Invoke-ModrinthRequest -Method PATCH -ResourceUri $ResourceUri -Body $RequestBody -Authentication Required
        }

    }

}
