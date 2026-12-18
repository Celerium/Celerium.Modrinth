function Get-ModrinthNotification {
<#
    .SYNOPSIS
        Gets one or more Modrinth notifications

    .DESCRIPTION
        The Get-ModrinthNotification cmdlet gets a notification by its ID, gets multiple
        notifications at once by their IDs, or gets all notifications of a user

        Requires a token with the NOTIFICATION_READ scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .PARAMETER UserId
        The ID or username of the user whose notifications are returned

    .EXAMPLE
        Get-ModrinthNotification -Id 'NNOOPPQQ'

        Returns the notification with the ID NNOOPPQQ

    .EXAMPLE
        Get-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU'

        Returns both notifications with a single request

    .EXAMPLE
        Get-ModrinthNotification -UserId 'my_user'

        Returns all notifications of the user my_user

    .NOTES
        Endpoint : GET /v2/notification/{id}
        Endpoint : GET /v2/notifications
        Endpoint : GET /v2/user/{id|username}/notifications
        Scope    : NOTIFICATION_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Get-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthNotification')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByUser')]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required }
            'ByUser'    { Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($UserId))/notifications" -Authentication Required }
        }

    }

}
