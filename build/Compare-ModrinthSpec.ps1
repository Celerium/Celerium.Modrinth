<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Compare-ModrinthSpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Compares the local Modrinth OpenAPI spec with the official online spec

.DESCRIPTION
    The Compare-ModrinthSpec.ps1 script downloads the official Modrinth OpenAPI YAML spec
    (https://docs.modrinth.com/openapi.yaml), converts it to JSON with ConvertTo-ModrinthSpecJson.ps1,
    & compares it with the local spec (docs\Modrinth-openapi.json)

    The script reports the operations (method & path) & the schemas (components) that were added,
    removed, or modified. An operation is modified when any part of its definition is different,
    such as its parameters, request body, responses, security, or description

    The specs are compared by their content, so formatting differences are not reported

    Nothing is changed unless -UpdateLocal is used, which runs Get-ModrinthSpec.ps1. After an update
    run Update-EndpointCsv.ps1 to find the endpoints that need a function

.PARAMETER LocalPath
    Path to the local OpenAPI JSON spec

    Default value: docs\Modrinth-openapi.json

.PARAMETER Uri
    Url of the online OpenAPI YAML spec

    Default value: https://docs.modrinth.com/openapi.yaml

.PARAMETER ReferencePath
    Compares the local spec with a local YAML spec instead of the online spec

.PARAMETER UpdateLocal
    Saves the online spec in the docs folder when the specs are different

.PARAMETER FailOnDifference
    Throws an error after the report is written when the specs are different

.PARAMETER ReportPath
    Saves the report as markdown in this file

.PARAMETER SummaryPath
    Appends the report as markdown to this file, such as $env:GITHUB_STEP_SUMMARY

.EXAMPLE
    .\Compare-ModrinthSpec.ps1

    Compares the local spec with the online spec & returns the differences

.EXAMPLE
    .\Compare-ModrinthSpec.ps1 -ReportPath .\api-spec-report.md -SummaryPath $env:GITHUB_STEP_SUMMARY -FailOnDifference

    Writes the report & fails when the specs are different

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
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$LocalPath = (Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'docs') -ChildPath 'Modrinth-openapi.json'),

    [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
    [ValidateNotNullOrEmpty()]
    [string]$Uri = 'https://docs.modrinth.com/openapi.yaml',

    [Parameter(Mandatory = $true, ParameterSetName = 'File')]
    [ValidateNotNullOrEmpty()]
    [string]$ReferencePath,

    [Parameter(Mandatory = $false)]
    [switch]$UpdateLocal,

    [Parameter(Mandatory = $false)]
    [switch]$FailOnDifference,

    [Parameter(Mandatory = $false)]
    [string]$ReportPath,

    [Parameter(Mandatory = $false)]
    [string]$SummaryPath
)

if (-not (Test-Path -Path $LocalPath -PathType Leaf)) { throw "The local spec was not found at [ $LocalPath ], run ./build/Get-ModrinthSpec.ps1" }

$TempFolder = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "ModrinthSpec-$([guid]::NewGuid().ToString('N'))"
New-Item -Path $TempFolder -ItemType Directory -Force -WhatIf:$false > $null

try {

    $SpecParams = if ($PSCmdlet.ParameterSetName -eq 'File') { @{ ReferencePath = $ReferencePath } } else { @{ Uri = $Uri } }
    $Online     = & (Join-Path -Path $PSScriptRoot -ChildPath 'Get-ModrinthSpec.ps1') @SpecParams -OutputPath $TempFolder -WhatIf:$false

    $LocalSpec  = Get-Content -Path $LocalPath -Raw | ConvertFrom-Json -AsHashtable
    $OnlineSpec = Get-Content -Path $Online.JsonPath -Raw | ConvertFrom-Json -AsHashtable

    function Get-Operation {
        param ($Spec)
        $Result = [ordered]@{}
        foreach ($Path in $Spec['paths'].Keys) {
            $PathItem = $Spec['paths'][$Path]
            foreach ($Method in 'get', 'post', 'put', 'patch', 'delete', 'head', 'options') {
                if ($PathItem.Contains($Method)) {
                    # Path level parameters & servers are part of every operation of the path
                    $Definition = [ordered]@{ operation = $PathItem[$Method]; parameters = $PathItem['parameters']; servers = $PathItem['servers'] }
                    $Result["$($Method.ToUpperInvariant()) $Path"] = ConvertTo-Json -InputObject $Definition -Depth 100 -Compress
                }
            }
        }
        return $Result
    }

    function Compare-Section {
        param ([System.Collections.IDictionary]$Local, [System.Collections.IDictionary]$Remote, [string]$Area)
        foreach ($Key in @($Remote.Keys | Where-Object { -not $Local.Contains($_) } | Sort-Object)) { [PSCustomObject]@{ Category = 'Added'; Area = $Area; Name = $Key } }
        foreach ($Key in @($Local.Keys | Where-Object { -not $Remote.Contains($_) } | Sort-Object)) { [PSCustomObject]@{ Category = 'Removed'; Area = $Area; Name = $Key } }
        foreach ($Key in @($Local.Keys | Where-Object { $Remote.Contains($_) -and $Local[$_] -cne $Remote[$_] } | Sort-Object)) { [PSCustomObject]@{ Category = 'Modified'; Area = $Area; Name = $Key } }
    }

    $LocalSchemas = [ordered]@{}
    foreach ($Key in $LocalSpec['components']['schemas'].Keys) { $LocalSchemas[$Key] = ConvertTo-Json -InputObject $LocalSpec['components']['schemas'][$Key] -Depth 100 -Compress }
    $OnlineSchemas = [ordered]@{}
    foreach ($Key in $OnlineSpec['components']['schemas'].Keys) { $OnlineSchemas[$Key] = ConvertTo-Json -InputObject $OnlineSpec['components']['schemas'][$Key] -Depth 100 -Compress }

    $Changes = @(
        Compare-Section -Local (Get-Operation -Spec $LocalSpec) -Remote (Get-Operation -Spec $OnlineSpec) -Area 'Operation'
        Compare-Section -Local $LocalSchemas -Remote $OnlineSchemas -Area 'Schema'
    )

    $LocalVersion   = [string]$LocalSpec['info']['version']
    $OnlineVersion  = [string]$OnlineSpec['info']['version']
    $Identical      = (Get-Content -Path $LocalPath -Raw) -ceq (Get-Content -Path $Online.JsonPath -Raw)

    if (-not $Identical -and $Changes.Count -eq 0) {
        $Changes = @([PSCustomObject]@{ Category = 'Modified'; Area = 'Spec'; Name = 'info, tags, or other top level content' })
    }

    $Report = [System.Collections.Generic.List[string]]::new()
    $Report.Add('## Modrinth OpenAPI spec comparison')
    $Report.Add('')
    $Report.Add("Local version: ``$LocalVersion`` - Online version: ``$OnlineVersion``")
    $Report.Add('')
    if ($Identical) { $Report.Add('The local spec is up to date') }
    else {
        $Report.Add('| Category | Area | Name |')
        $Report.Add('|----------|------|------|')
        foreach ($Change in $Changes) { $Report.Add("| $($Change.Category) | $($Change.Area) | ``$($Change.Name)`` |") }
        $Report.Add('')
        $Report.Add('Run `./build/Get-ModrinthSpec.ps1` then `./build/Update-EndpointCsv.ps1` & review the functions of the changed endpoints')
    }
    $ReportText = ($Report -join "`n") + "`n"

    if ($ReportPath)    { [System.IO.File]::WriteAllText($ReportPath, $ReportText, [System.Text.UTF8Encoding]::new($false)) }
    if ($SummaryPath)   { [System.IO.File]::AppendAllText($SummaryPath, $ReportText, [System.Text.UTF8Encoding]::new($false)) }

    if ($UpdateLocal -and -not $Identical) {
        & (Join-Path -Path $PSScriptRoot -ChildPath 'Get-ModrinthSpec.ps1') @SpecParams -OutputPath (Split-Path -Path $LocalPath -Parent) > $null
    }

    [PSCustomObject]@{
        Identical       = $Identical
        LocalVersion    = $LocalVersion
        OnlineVersion   = $OnlineVersion
        Changes         = $Changes
        Report          = $ReportText
    }

    if ($FailOnDifference -and -not $Identical) { throw "The local Modrinth spec [ $LocalVersion ] differs from the online spec [ $OnlineVersion ]" }

}
finally {
    Remove-Item -Path $TempFolder -Recurse -Force -ErrorAction SilentlyContinue -WhatIf:$false
}
