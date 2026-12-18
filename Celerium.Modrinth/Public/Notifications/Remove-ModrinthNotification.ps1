function Remove-ModrinthNotification {
<#
    .SYNOPSIS
        Deletes one or more Modrinth notifications

    .DESCRIPTION
        The Remove-ModrinthNotification cmdlet deletes a notification, or multiple
        notifications at once

        Requires a token with the NOTIFICATION_WRITE scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .EXAMPLE
        Remove-ModrinthNotification -Id 'NNOOPPQQ'

        Deletes the notification NNOOPPQQ after asking for confirmation

    .EXAMPLE
        Remove-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false

        Deletes both notifications with a single request without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/notification/{id}
        Endpoint : DELETE /v2/notifications
        Scope    : NOTIFICATION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Remove-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthNotification')]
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
                if ($PSCmdlet.ShouldProcess("Notification [ $Id ]", 'Delete')) {
                    Invoke-ModrinthRequest -Method DELETE -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
                }
            }
            'Multiple' {
                if ($PSCmdlet.ShouldProcess("Notifications [ $($Ids -join ', ') ]", 'Delete')) {
                    Invoke-ModrinthRequest -Method DELETE -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required
                }
            }
        }

    }

}
