function Get-ModrinthProjectValidity {
<#
    .SYNOPSIS
        Checks if a Modrinth project ID or slug is valid

    .DESCRIPTION
        The Get-ModrinthProjectValidity cmdlet checks if a project ID or slug exists &
        returns the ID of the project

        A "Not found" error is returned when the ID or slug does not exist

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are found

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Get-ModrinthProjectValidity -Id 'sodium'

        Returns the ID of the project with the slug sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthProjectValidity

        Returns the IDs of the projects with the slugs sodium & lithium

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/check

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectValidity.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthProjectValidity')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/check"

    }

}
