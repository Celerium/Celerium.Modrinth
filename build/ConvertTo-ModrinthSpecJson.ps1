<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: ConvertTo-ModrinthSpecJson.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Converts the Modrinth OpenAPI YAML spec to JSON

.DESCRIPTION
    The ConvertTo-ModrinthSpecJson.ps1 script converts the official Modrinth OpenAPI YAML spec
    (https://docs.modrinth.com/openapi.yaml) to JSON so that the build scripts & tests can read
    it with ConvertFrom-Json on every platform

    The conversion is reproducible:
        - The property order of the YAML file is kept
        - Date values (if any) are written as ISO 8601 UTC strings so the result does not depend on the time zone
        - The JSON file is UTF-8 without a BOM, uses LF line endings, & ends with a single LF

    The YAML file is read with the powershell-yaml module (see build\Dependencies.psd1), the
    YAML source file is never changed

    PowerShell 7+ is required so that the JSON formatting is identical on Windows, Linux, & macOS

.PARAMETER YamlPath
    Path to the OpenAPI YAML file

    Default value: docs\Modrinth-openapi.yaml

.PARAMETER JsonPath
    Path of the JSON file to create

    Default value: the YamlPath with a .json extension

.PARAMETER Test
    Checks whether the JSON file is up to date without changing it, throws an error when it is not

.EXAMPLE
    .\ConvertTo-ModrinthSpecJson.ps1

    Converts docs\Modrinth-openapi.yaml to docs\Modrinth-openapi.json

.EXAMPLE
    .\ConvertTo-ModrinthSpecJson.ps1 -Test

    Throws an error when docs\Modrinth-openapi.json does not match docs\Modrinth-openapi.yaml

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

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$YamlPath = (Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'docs') -ChildPath 'Modrinth-openapi.yaml'),

    [Parameter(Mandatory = $false)]
    [string]$JsonPath,

    [Parameter(Mandatory = $false)]
    [switch]$Test
)

if (-not (Test-Path -Path $YamlPath -PathType Leaf)) { throw "The OpenAPI YAML file was not found at [ $YamlPath ]" }
if (-not $JsonPath) { $JsonPath = [System.IO.Path]::ChangeExtension($YamlPath, '.json') }

if (-not (Get-Module -Name powershell-yaml)) {
    try { Import-Module -Name powershell-yaml -ErrorAction Stop -Verbose:$false }
    catch { throw 'The powershell-yaml module is required, run ./build/Install-Prerequisites.ps1' }
}

function ConvertTo-StableValue {
    # Date values are converted to ISO 8601 UTC strings, everything else is returned as is
    param ($Value)

    if ($null -eq $Value) { return $null }

    if ($Value -is [System.Collections.IDictionary]) {
        $Ordered = [ordered]@{}
        foreach ($Key in $Value.Keys) { $Ordered[[string]$Key] = ConvertTo-StableValue -Value $Value[$Key] }
        return $Ordered
    }

    if ($Value -is [System.Collections.IList]) {
        $List = [System.Collections.Generic.List[object]]::new()
        foreach ($Item in $Value) { $List.Add((ConvertTo-StableValue -Value $Item)) }
        return , $List.ToArray()
    }

    if ($Value -is [datetime])          { return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture) }
    if ($Value -is [datetimeoffset])    { return $Value.UtcDateTime.ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture) }

    return $Value
}

$Yaml   = [System.IO.File]::ReadAllText((Resolve-Path -Path $YamlPath).ProviderPath, [System.Text.Encoding]::UTF8)
$Object = ConvertTo-StableValue -Value (ConvertFrom-Yaml -Yaml $Yaml -Ordered)

if (-not $Object.Contains('openapi'))   { throw "[ $YamlPath ] is not an OpenAPI spec, it does not have an openapi property" }
if (-not $Object.Contains('paths'))     { throw "[ $YamlPath ] does not have any paths" }

$Json = (ConvertTo-Json -InputObject $Object -Depth 100) -replace "`r`n", "`n"
$Json = $Json.TrimEnd("`n") + "`n"

$Existing   = if (Test-Path -Path $JsonPath -PathType Leaf) { [System.IO.File]::ReadAllText((Resolve-Path -Path $JsonPath).ProviderPath) } else { $null }
$Changed    = $Existing -cne $Json

if ($Test) {
    if ($Changed) { throw "[ $JsonPath ] is out of date, run ./build/ConvertTo-ModrinthSpecJson.ps1" }
}
elseif ($Changed -and $PSCmdlet.ShouldProcess($JsonPath, 'Save the converted OpenAPI spec')) {
    [System.IO.File]::WriteAllText($JsonPath, $Json, [System.Text.UTF8Encoding]::new($false))
}

[PSCustomObject]@{
    YamlPath    = $YamlPath
    JsonPath    = $JsonPath
    Changed     = $Changed
    Version     = [string]$Object['info']['version']
    Endpoints   = @($Object['paths'].Keys).Count
}
