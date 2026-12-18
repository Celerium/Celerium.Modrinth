function Get-ModrinthUserFollowedProject {
<#
    .SYNOPSIS
        Gets the projects that a Modrinth user follows

    .DESCRIPTION
        The Get-ModrinthUserFollowedProject cmdlet gets the projects that a user follows

        Requires a token with the USER_READ scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserFollowedProject -Id 'my_user'

        Returns the projects that the user my_user follows

    .EXAMPLE
        (Get-ModrinthUser).id | Get-ModrinthUserFollowedProject

        Returns the projects that the user of the token follows

    .NOTES
        Endpoint : GET /v2/user/{id|username}/follows
        Scope    : USER_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserFollowedProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserFollowedProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/follows" -Authentication Required

    }

}
