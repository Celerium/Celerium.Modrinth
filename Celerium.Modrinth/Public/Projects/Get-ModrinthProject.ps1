function Get-ModrinthProject {
<#
    .SYNOPSIS
        Gets one or more Modrinth projects

    .DESCRIPTION
        The Get-ModrinthProject cmdlet gets a project by its ID or slug, or
        gets multiple projects at once by their IDs and/or slugs

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Ids
        The IDs and/or slugs of the projects

        Projects that are not found are left out of the results

    .EXAMPLE
        Get-ModrinthProject -Id 'sodium'

        Returns the project with the slug sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthProject

        Returns the projects with the slugs sodium & lithium, one request is made for each project

    .EXAMPLE
        Get-ModrinthProject -Ids 'sodium', 'AANobbMI'

        Returns both projects with a single request

    .NOTES
        Endpoint : GET /v2/project/{id|slug}
        Endpoint : GET /v2/projects

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProject.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthProject')]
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
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/projects' -QueryParameter @{ ids = $Ids } }
        }

    }

}
