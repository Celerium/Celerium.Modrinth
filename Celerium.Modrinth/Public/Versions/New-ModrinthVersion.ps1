function New-ModrinthVersion {
<#
    .SYNOPSIS
        Creates a new version of a Modrinth project

    .DESCRIPTION
        The New-ModrinthVersion cmdlet creates a version on an existing project & uploads its files

        The request is a multipart request with a JSON data part & one part for each file.
        The part names (file0, file1, ...) are created automatically & listed in file_parts

        There must be at least one file, unless the status of the new version is draft.
        The API accepts .mrpack, .jar, .zip, & .litemod files

        Requires a token with the VERSION_CREATE scope

    .PARAMETER ProjectId
        The ID of the project this version is for

    .PARAMETER Name
        The name of this version

    .PARAMETER VersionNumber
        The version number. Ideally will follow semantic versioning

    .PARAMETER Changelog
        The changelog for this version (markdown)

    .PARAMETER Dependencies
        A list of specific versions of projects that this version depends on

        Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
        & a version_id, project_id, and/or file_name, such as
        @{ project_id = 'AANobbMI'; dependency_type = 'required' }

        By default an empty list is sent

    .PARAMETER GameVersions
        A list of versions of Minecraft that this version supports, such as 1.20.1

    .PARAMETER VersionType
        The release channel for this version

        Allowed values:
        'release', 'beta', 'alpha'

    .PARAMETER Loaders
        The mod loaders that this version supports, such as fabric or forge

    .PARAMETER Featured
        Marks the version as featured

    .PARAMETER Status
        The status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown'

    .PARAMETER RequestedStatus
        The requested status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted'

    .PARAMETER Environment
        The environment the version supports

        Allowed values:
        'client_and_server', 'client_only', 'client_only_server_optional', 'singleplayer_only', 'server_only',
        'server_only_client_optional', 'dedicated_server_only', 'client_or_server', 'client_or_server_prefers_both'

    .PARAMETER FilePath
        The paths of the files to upload

    .PARAMETER PrimaryFile
        The file name or path of the primary file, which must be one of the -FilePath files

        By default the first file is the primary file

    .PARAMETER FileTypes
        A hashtable that maps the file name of an additional file to its file type, such as
        @{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }

        Allowed file types:
        'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature'

    .PARAMETER AdditionalProperty
        A hashtable of additional properties to send in the JSON data part

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthVersion -ProjectId 'AABBCCDD' -Name 'Version 1.0.0' -VersionNumber '1.0.0' -GameVersions '1.20.1' -VersionType release -Loaders 'fabric' -FilePath .\MyMod-1.0.0.jar

        Creates version 1.0.0 of the project AABBCCDD & uploads MyMod-1.0.0.jar after asking for confirmation

    .EXAMPLE
        New-ModrinthVersion -ProjectId 'AABBCCDD' -Name '1.1.0' -VersionNumber '1.1.0' -GameVersions '1.20.1', '1.20.4' -VersionType beta -Loaders 'fabric', 'quilt' -Dependencies @{ project_id = 'P7dR8mSH'; dependency_type = 'required' } -FilePath .\MyMod-1.1.0.jar, .\MyMod-1.1.0-sources.jar -FileTypes @{ 'MyMod-1.1.0-sources.jar' = 'sources-jar' }

        Creates a beta version with a required dependency, a primary file, & a sources jar

    .NOTES
        Endpoint : POST /v2/version
        Scope    : VERSION_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$VersionNumber,

        [Parameter(Mandatory = $false)]
        [string]$Changelog,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$Dependencies = @(),

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $true)]
        [ValidateSet('release', 'beta', 'alpha')]
        [string]$VersionType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false)]
        [switch]$Featured,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateSet('client_and_server', 'client_only', 'client_only_server_optional', 'singleplayer_only', 'server_only', 'server_only_client_optional', 'dedicated_server_only', 'client_or_server', 'client_or_server_prefers_both')]
        [string]$Environment,

        [Parameter(Mandatory = $false)]
        [string[]]$FilePath = @(),

        [Parameter(Mandatory = $false)]
        [string]$PrimaryFile,

        [Parameter(Mandatory = $false)]
        [hashtable]$FileTypes,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        if ($FilePath.Count -eq 0 -and $Status -ne 'draft') { throw 'At least one file is required, unless the status of the new version is draft' }

        $Files = for ($Index = 0; $Index -lt $FilePath.Count; $Index++) {
            @{ Name = "file$Index"; Path = $FilePath[$Index]; FileName = [System.IO.Path]::GetFileName($FilePath[$Index]) }
        }
        $Files = @($Files)

        $DataParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Name', 'VersionNumber', 'Changelog', 'GameVersions', 'VersionType', 'Loaders', 'Status', 'RequestedStatus', 'Environment'
            InputObject     = $AdditionalProperty
        }
        $Data = ConvertTo-ModrinthApiParameter @DataParams

        $Data['project_id']     = $ProjectId
        $Data['dependencies']   = @($Dependencies)
        $Data['featured']       = $Featured.IsPresent
        $Data['file_parts']     = [string[]]@($Files | ForEach-Object { $_.Name })

        if ($Files.Count -gt 0) {

            $Primary = $Files[0]
            if ($PrimaryFile) {
                $PrimaryName    = [System.IO.Path]::GetFileName($PrimaryFile)
                $Primary        = $Files | Where-Object { $_.FileName -eq $PrimaryName } | Select-Object -First 1
                if (-not $Primary) { throw "The primary file [ $PrimaryFile ] is not one of the -FilePath files" }
            }
            $Data['primary_file'] = $Primary.Name

        }

        if ($FileTypes) {
            $FileTypeMap = @{}
            foreach ($Key in $FileTypes.Keys) {
                $KeyName    = [System.IO.Path]::GetFileName([string]$Key)
                $Part       = $Files | Where-Object { $_.FileName -eq $KeyName } | Select-Object -First 1
                if (-not $Part) { throw "The file type key [ $Key ] is not one of the -FilePath files" }
                $FileTypeMap[$Part.Name] = $FileTypes[$Key]
            }
            $Data['file_types'] = $FileTypeMap
        }

        if ($PSCmdlet.ShouldProcess("Project [ $ProjectId ]", "Create version [ $VersionNumber ] with [ $($Files.Count) ] file(s)")) {

            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File @($Files | ForEach-Object { @{ Name = $_.Name; Path = $_.Path } })

            Invoke-ModrinthRequest -Method POST -ResourceUri '/version' -RawBody $Multipart.Body -ContentType $Multipart.ContentType -Authentication Required

        }

    }

}
