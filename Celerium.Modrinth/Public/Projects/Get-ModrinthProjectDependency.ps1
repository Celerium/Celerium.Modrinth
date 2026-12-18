function Get-ModrinthProjectDependency {
<#
    .SYNOPSIS
        Gets all of the dependencies of a Modrinth project

    .DESCRIPTION
        The Get-ModrinthProjectDependency cmdlet gets the projects & versions that the
        versions of a project depend on

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Get-ModrinthProjectDependency -Id 'my_modpack'

        Returns the projects & versions that the project my_modpack depends on

    .EXAMPLE
        'my_modpack' | Get-ModrinthProjectDependency

        Returns the projects & versions that the project my_modpack depends on

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/dependencies

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectDependency.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthProjectDependency')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/dependencies"

    }

}
