function Get-ModrinthUserProject {
<#
    .SYNOPSIS
        Gets the projects of a Modrinth user

    .DESCRIPTION
        The Get-ModrinthUserProject cmdlet gets the projects of a user

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserProject -Id 'my_user'

        Returns the projects of the user my_user

    .EXAMPLE
        'my_user', 'EEFFGGHH' | Get-ModrinthUserProject

        Returns the projects of both users, one request is made for each user

    .NOTES
        Endpoint : GET /v2/user/{id|username}/projects

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/projects"

    }

}
