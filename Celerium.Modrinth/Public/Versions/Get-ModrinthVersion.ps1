function Get-ModrinthVersion {
<#
    .SYNOPSIS
        Gets one or more Modrinth versions

    .DESCRIPTION
        The Get-ModrinthVersion cmdlet gets a version by its ID, gets multiple versions at once
        by their IDs, lists the versions of a project, or gets a version of a project by its
        ID or version number

        When a version number matches multiple versions of a project, only the oldest
        matching version is returned

        A token is not required, but it is sent when it is set so that
        private & draft versions that the token can access are returned

    .PARAMETER Id
        The ID of the version

    .PARAMETER Ids
        The IDs of the versions

    .PARAMETER ProjectId
        The ID or slug of the project

    .PARAMETER Loaders
        The types of loaders to filter for, such as fabric

    .PARAMETER GameVersions
        The game versions to filter for, such as 1.20.1

    .PARAMETER Featured
        Filters for featured ($true) or non-featured ($false) versions only

    .PARAMETER IncludeChangelog
        Includes the changelog of each version in the response

        The API includes the changelog by default, $false is highly recommended
        unless the changelog of every version is needed

    .PARAMETER VersionNumber
        The version ID or version number

    .EXAMPLE
        Get-ModrinthVersion -Id 'IIJJKKLL'

        Returns the version with the ID IIJJKKLL

    .EXAMPLE
        Get-ModrinthVersion -Ids 'IIJJKKLL', 'MMNNOOPP'

        Returns both versions with a single request

    .EXAMPLE
        Get-ModrinthVersion -ProjectId 'sodium' -Loaders 'fabric' -GameVersions '1.20.1' -IncludeChangelog $false

        Returns the Fabric versions of the project sodium for Minecraft 1.20.1 without their changelogs

    .EXAMPLE
        Get-ModrinthVersion -ProjectId 'sodium' -VersionNumber 'mc1.20.1-0.5.3'

        Returns the version of the project sodium with the version number mc1.20.1-0.5.3

    .NOTES
        Endpoint : GET /v2/version/{id}
        Endpoint : GET /v2/versions
        Endpoint : GET /v2/project/{id|slug}/version
        Endpoint : GET /v2/project/{id|slug}/version/{id|number}

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Get-ModrinthVersion.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByProject')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByProjectVersion')]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [bool]$Featured,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [bool]$IncludeChangelog,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByProjectVersion')]
        [ValidateNotNullOrEmpty()]
        [string]$VersionNumber
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/versions' -QueryParameter @{ ids = $Ids } }
            'ByProject' {
                $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Loaders', 'GameVersions', 'Featured', 'IncludeChangelog'
                Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/version" -QueryParameter $QueryParameter
            }
            'ByProjectVersion' {
                Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/version/$([System.Uri]::EscapeDataString($VersionNumber))"
            }
        }

    }

}
