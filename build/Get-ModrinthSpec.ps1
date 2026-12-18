<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-ModrinthSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Downloads the official Modrinth OpenAPI spec & converts it to JSON

.DESCRIPTION
    The Get-ModrinthSpec.ps1 script downloads the official Modrinth (Labrinth) OpenAPI YAML spec
    (https://docs.modrinth.com/openapi.yaml), saves it unchanged as docs\Modrinth-openapi.yaml, &
    converts it to docs\Modrinth-openapi.json with ConvertTo-ModrinthSpecJson.ps1

    The YAML file is the source of truth & is saved byte for byte as it was downloaded. The JSON file
    is created from it, so running ConvertTo-ModrinthSpecJson.ps1 again always creates the same file

    After a download, run Update-EndpointCsv.ps1 to find endpoints that were added or removed

    PowerShell 7+ & the powershell-yaml module are required

.PARAMETER Uri
    Url of the online OpenAPI YAML spec

    Default value: https://docs.modrinth.com/openapi.yaml

.PARAMETER ReferencePath
    Uses a local YAML spec file instead of downloading one, helpful for testing or offline use

.PARAMETER OutputPath
    The folder to save the spec in

    Default value: the docs folder of the repository

.EXAMPLE
    .\Get-ModrinthSpec.ps1

    Downloads the spec & saves docs\Modrinth-openapi.yaml & docs\Modrinth-openapi.json

.EXAMPLE
    .\Get-ModrinthSpec.ps1 -ReferencePath .\openapi.yaml -Verbose

    Saves a local copy of the spec & shows the progress

.EXAMPLE
    .\Get-ModrinthSpec.ps1 -WhatIf

    Shows what would be saved without writing any files

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 7.0

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
    [ValidateNotNullOrEmpty()]
    [string]$Uri = 'https://docs.modrinth.com/openapi.yaml',

    [Parameter(Mandatory = $true, ParameterSetName = 'File')]
    [ValidateNotNullOrEmpty()]
    [string]$ReferencePath,

    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$OutputPath = (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'docs')
)

$YamlPath = Join-Path -Path $OutputPath -ChildPath 'Modrinth-openapi.yaml'
$JsonPath = Join-Path -Path $OutputPath -ChildPath 'Modrinth-openapi.json'

Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting the spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {
    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }
    $Source = $ReferencePath
    $Bytes  = [System.IO.File]::ReadAllBytes((Resolve-Path -Path $ReferencePath).ProviderPath)
}
else {
    if (-not $Uri.StartsWith('https://', [System.StringComparison]::OrdinalIgnoreCase)) { throw "The spec url [ $Uri ] must use https" }
    $Source = $Uri
    try     { $Bytes = (Invoke-WebRequest -Uri $Uri -Method GET -UseBasicParsing -ErrorAction Stop).RawContentStream.ToArray() }
    catch   { throw "Unable to download the spec from [ $Uri ] - $($_.Exception.Message)" }
}

Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Validating the spec"

$Text = [System.Text.Encoding]::UTF8.GetString($Bytes)
if ($Text.TrimStart([char]0xFEFF).TrimStart() -notmatch '^openapi\s*:') { throw "The file from [ $Source ] is not an OpenAPI YAML spec" }

Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Saving [ $YamlPath ]"

$Existing   = if (Test-Path -Path $YamlPath -PathType Leaf) { [System.IO.File]::ReadAllBytes($YamlPath) } else { $null }
$Status     = if ($null -eq $Existing) { 'Created' } elseif ([System.Linq.Enumerable]::SequenceEqual([byte[]]$Existing, [byte[]]$Bytes)) { 'Unchanged' } else { 'Updated' }

if ($Status -ne 'Unchanged' -and $PSCmdlet.ShouldProcess($YamlPath, 'Save the OpenAPI YAML spec')) {
    if (-not (Test-Path -Path $OutputPath -PathType Container)) { New-Item -Path $OutputPath -ItemType Directory -Force > $null }
    [System.IO.File]::WriteAllBytes($YamlPath, $Bytes)
}

$Conversion = $null
if (Test-Path -Path $YamlPath -PathType Leaf) {
    $Conversion = & (Join-Path -Path $PSScriptRoot -ChildPath 'ConvertTo-ModrinthSpecJson.ps1') -YamlPath $YamlPath -JsonPath $JsonPath -WhatIf:$WhatIfPreference
}

[PSCustomObject]@{
    Status      = $Status
    YamlPath    = $YamlPath
    JsonPath    = $JsonPath
    JsonChanged = [bool]$Conversion.Changed
    Version     = $Conversion.Version
    Endpoints   = $Conversion.Endpoints
    Source      = $Source
}
