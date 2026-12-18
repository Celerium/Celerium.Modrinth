function Set-ModrinthVersion {
<#
    .SYNOPSIS
        Modifies a Modrinth version

    .DESCRIPTION
        The Set-ModrinthVersion cmdlet modifies the properties of a version

        Only the parameters that are used are sent, all other properties of the version are not changed

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Id
        The ID of the version

    .PARAMETER Name
        The name of this version

    .PARAMETER VersionNumber
        The version number. Ideally will follow semantic versioning

    .PARAMETER Changelog
        The changelog for this version (markdown)

    .PARAMETER Dependencies
        A list of specific versions of projects that this version depends on, this replaces all
        of the existing dependencies

        Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
        & a version_id, project_id, and/or file_name, such as
        @{ project_id = 'AANobbMI'; dependency_type = 'required' }

    .PARAMETER GameVersions
        A list of versions of Minecraft that this version supports, such as 1.20.1

    .PARAMETER VersionType
        The release channel for this version

        Allowed values:
        'release', 'beta', 'alpha'

    .PARAMETER Loaders
        The mod loaders that this version supports, such as fabric or forge.
        In case of resource packs, use minecraft

    .PARAMETER Featured
        Whether the version is featured or not

    .PARAMETER Status
        The status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown'

    .PARAMETER RequestedStatus
        The requested status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted'

    .PARAMETER PrimaryFile
        The hash algorithm & the hash of the new primary file, such as
        'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'

    .PARAMETER FileTypes
        A list of file types to edit

        Each item is a hashtable with the algorithm & hash of the file and its file_type, such as
        @{ algorithm = 'sha1'; hash = 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'; file_type = 'sources-jar' }

        Allowed file types:
        'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature', or $null

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ changelog = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthVersion -Id 'IIJJKKLL' -Name 'Version 1.0.1' -Changelog 'Fixed a crash'

        Changes the name & changelog of the version IIJJKKLL after asking for confirmation

    .EXAMPLE
        Set-ModrinthVersion -Id 'IIJJKKLL' -PrimaryFile 'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj' -Featured $true -Confirm:$false

        Changes the primary file of the version IIJJKKLL & features it without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/version/{id}
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Set-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [string]$VersionNumber,

        [Parameter(Mandatory = $false)]
        [string]$Changelog,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$Dependencies,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $false)]
        [ValidateSet('release', 'beta', 'alpha')]
        [string]$VersionType,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateCount(2, 2)]
        [string[]]$PrimaryFile,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$FileTypes,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Name', 'VersionNumber', 'Changelog', 'Dependencies', 'GameVersions', 'VersionType', 'Loaders', 'Featured',
                              'Status', 'RequestedStatus', 'PrimaryFile', 'FileTypes'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
