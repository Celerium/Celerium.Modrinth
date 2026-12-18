function Get-ModrinthForgeUpdate {
<#
    .SYNOPSIS
        Gets the Forge update checker JSON of a Modrinth project

    .DESCRIPTION
        The Get-ModrinthForgeUpdate cmdlet gets the automatically generated updates JSON
        of a project that is consumed by the Forge update checker

        The URL of this JSON can be used as the updateJSONURL in the [[mods]] section of the
        mods.toml file of a Forge mod, such as
        https://api.modrinth.com/updates/{slug|ID}/forge_updates.json

        NeoForge versions are not included by default, use -NeoForge to include them

        This endpoint is not part of the versioned API, the request is sent to the root of the API host

        A token is not required

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER NeoForge
        Whether to include NeoForge versions. When omitted only Forge versions are returned

        Allowed values:
        'only', 'include'

        only        - Only NeoForge versions are returned
        include     - Both Forge & NeoForge versions are returned

    .EXAMPLE
        Get-ModrinthForgeUpdate -Id 'my_project'

        Returns the Forge update checker JSON of the project my_project

    .EXAMPLE
        'my_project' | Get-ModrinthForgeUpdate -NeoForge include

        Returns the update checker JSON of the project my_project with both the Forge & NeoForge versions

    .NOTES
        Endpoint : GET /updates/{id|slug}/forge_updates.json

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthForgeUpdate.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthForgeUpdate')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateSet('only', 'include')]
        [string]$NeoForge
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'NeoForge' -NameMap @{ NeoForge = 'neoforge' }

        Invoke-ModrinthRequest -Method GET -ResourceUri "/updates/$([System.Uri]::EscapeDataString($Id))/forge_updates.json" -QueryParameter $QueryParameter -Unversioned

    }

}
