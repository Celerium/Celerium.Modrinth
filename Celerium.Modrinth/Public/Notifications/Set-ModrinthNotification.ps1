function Set-ModrinthNotification {
<#
    .SYNOPSIS
        Marks one or more Modrinth notifications as read

    .DESCRIPTION
        The Set-ModrinthNotification cmdlet marks a notification, or multiple
        notifications at once, as read

        Requires a token with the NOTIFICATION_WRITE scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .EXAMPLE
        Set-ModrinthNotification -Id 'NNOOPPQQ'

        Marks the notification NNOOPPQQ as read after asking for confirmation

    .EXAMPLE
        Set-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false

        Marks both notifications as read with a single request without asking for confirmation

    .EXAMPLE
        Get-ModrinthNotification -UserId 'my_user' | Where-Object { -not $_.read } | ForEach-Object { $_.id } | Set-ModrinthNotification

        Marks every unread notification of the user my_user as read, one request is made for each notification

    .NOTES
        Endpoint : PATCH /v2/notification/{id}
        Endpoint : PATCH /v2/notifications
        Scope    : NOTIFICATION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Set-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthNotification')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                if ($PSCmdlet.ShouldProcess("Notification [ $Id ]", 'Mark as read')) {
                    Invoke-ModrinthRequest -Method PATCH -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
                }
            }
            'Multiple' {
                if ($PSCmdlet.ShouldProcess("Notifications [ $($Ids -join ', ') ]", 'Mark as read')) {
                    Invoke-ModrinthRequest -Method PATCH -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required
                }
            }
        }

    }

}
