function Get-ModrinthUser {
<#
    .SYNOPSIS
        Gets one or more Modrinth users

    .DESCRIPTION
        The Get-ModrinthUser cmdlet gets the user of the token, gets a user by
        its ID or username, or gets multiple users at once by their IDs

        The Authenticated parameter set (the default) returns the user that owns the token &
        requires a token with the USER_READ scope

        The ById & Multiple parameter sets do not require a token, but it is sent when it is set

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Ids
        The IDs of the users

    .EXAMPLE
        Get-ModrinthUser

        Returns the user that owns the token

    .EXAMPLE
        Get-ModrinthUser -Id 'my_user'

        Returns the user with the username my_user

    .EXAMPLE
        'my_user', 'EEFFGGHH' | Get-ModrinthUser

        Returns both users, one request is made for each user

    .EXAMPLE
        Get-ModrinthUser -Ids 'AABBCCDD', 'EEFFGGHH'

        Returns both users with a single request

    .NOTES
        Endpoint : GET /v2/user
        Endpoint : GET /v2/user/{id|username}
        Endpoint : GET /v2/users
        Scope    : USER_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUser.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Authenticated')]
    [Alias('Get-LabrinthUser')]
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
            'Authenticated' { Invoke-ModrinthRequest -Method GET -ResourceUri '/user' -Authentication Required }
            'ById'          { Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'      { Invoke-ModrinthRequest -Method GET -ResourceUri '/users' -QueryParameter @{ ids = $Ids } }
        }

    }

}
