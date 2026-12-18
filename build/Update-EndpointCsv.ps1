<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Update-EndpointCsv.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-18
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Creates the endpoint tracking CSV from the OpenAPI spec & the module functions

.DESCRIPTION
    The Update-EndpointCsv.ps1 script creates docs\Endpoints.csv, which lists every endpoint of the
    Modrinth API & the function that implements it

    Endpoints are read from:
        - Every operation (method & path) of the OpenAPI spec (docs\Modrinth-openapi.json)
        - The endpoints that are documented outside of the OpenAPI paths, which are listed in this script
          (the API information endpoint & the OAuth endpoints)

    Functions are matched to endpoints with the "Endpoint : METHOD /path" lines in the .NOTES section of
    their comment based help. The category of a function is the name of its folder (Public\<Category>)

    The script fails when:
        - An endpoint of the spec has no function & is not listed in $Unsupported with a reason
        - A function documents an endpoint that is not in the spec or in the documented endpoints
        - The .LINK of a function does not point to its category page

    Use -Test to only check whether the CSV is up to date (used by the CI workflow & the Pester tests)

.PARAMETER ModuleName
    The name of the module

    Default value: Celerium.Modrinth

.PARAMETER SpecPath
    Path to the OpenAPI JSON spec

    Default value: docs\Modrinth-openapi.json

.PARAMETER CsvPath
    Path of the CSV file

    Default value: docs\Endpoints.csv

.PARAMETER Test
    Checks whether the CSV is up to date without changing it, throws an error when it is not

.EXAMPLE
    .\Update-EndpointCsv.ps1

    Creates or updates docs\Endpoints.csv

.EXAMPLE
    .\Update-EndpointCsv.ps1 -Test

    Throws an error when docs\Endpoints.csv is out of date or an endpoint has no function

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
#Requires -Version 5.1

[CmdletBinding(SupportsShouldProcess = $true)]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Modrinth',

    [Parameter(Mandatory = $false)]
    [string]$SpecPath,

    [Parameter(Mandatory = $false)]
    [string]$CsvPath,

    [Parameter(Mandatory = $false)]
    [switch]$Test
)

$RootPath   = Split-Path -Path $PSScriptRoot -Parent
$DocsPath   = Join-Path -Path $RootPath -ChildPath 'docs'
$ModulePath = Join-Path -Path $RootPath -ChildPath $ModuleName
if (-not $SpecPath) { $SpecPath = Join-Path -Path $DocsPath -ChildPath 'Modrinth-openapi.json' }
if (-not $CsvPath)  { $CsvPath  = Join-Path -Path $DocsPath -ChildPath 'Endpoints.csv' }

$GithubPageUri  = 'https://celerium.github.io/Celerium.Modrinth'
$ApiPrefix      = '/v2'

# Endpoints that are documented outside of the paths of the OpenAPI spec
$DocumentedEndpoints = @(
    [PSCustomObject]@{ Method = 'GET';  EndpointUri = '/';                                      OperationId = '';   Scope = ''; Summary = 'API information (documented in the info.description of the OpenAPI spec)' }
    [PSCustomObject]@{ Method = 'POST'; EndpointUri = '/_internal/oauth/token';                 OperationId = '';   Scope = ''; Summary = 'Exchange an OAuth authorization code for an access token (https://docs.modrinth.com/guide/oauth/)' }
    [PSCustomObject]@{ Method = 'GET';  EndpointUri = 'https://modrinth.com/auth/authorize';    OperationId = '';   Scope = ''; Summary = 'OAuth authorization page, a browser page so the function only builds the URL (https://docs.modrinth.com/guide/oauth/)' }
)

# Endpoints of the spec that intentionally do not have a function: 'METHOD /path' = 'Reason'
$Unsupported = @{}

$Spec = Get-Content -Path $SpecPath -Raw | ConvertFrom-Json

#Region     [ Endpoints ]

$Endpoints = [System.Collections.Generic.List[object]]::new()

foreach ($PathProperty in $Spec.paths.PSObject.Properties) {

    $PathItem   = $PathProperty.Value
    $Versioned  = -not ($PathItem.PSObject.Properties['servers'] -and @($PathItem.servers | Where-Object { $_.url -notmatch '/v\d+/?$' }).Count)

    foreach ($Method in 'get', 'post', 'put', 'patch', 'delete') {

        if (-not $PathItem.PSObject.Properties[$Method]) { continue }
        $Operation = $PathItem.$Method

        $Scopes = @(foreach ($Requirement in @($Operation.security)) { foreach ($Property in @($Requirement.PSObject.Properties)) { @($Property.Value) } }) | Where-Object { $_ }

        $Endpoints.Add([PSCustomObject]@{
            Method      = $Method.ToUpperInvariant()
            EndpointUri = if ($Versioned) { $ApiPrefix + $PathProperty.Name } else { $PathProperty.Name }
            OperationId = [string]$Operation.operationId
            Scope       = ($Scopes -join ' ')
            Summary     = [string]$Operation.summary
        })

    }

}
foreach ($Endpoint in $DocumentedEndpoints) { $Endpoints.Add($Endpoint) }

#EndRegion  [ Endpoints ]

#Region     [ Functions ]

$Problems   = [System.Collections.Generic.List[string]]::new()
$Functions  = [System.Collections.Generic.List[object]]::new()

foreach ($Folder in 'Private', 'Public') {

    foreach ($File in Get-ChildItem -Path (Join-Path -Path $ModulePath -ChildPath $Folder) -Filter '*.ps1' -File -Recurse) {

        $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)

        foreach ($FunctionAst in $Ast.FindAll({ param ($Node) $Node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $false)) {

            $Help       = $FunctionAst.GetHelpContent()
            $Category   = if ($Folder -eq 'Private') { 'Internal' } else { $File.Directory.Name }

            $ExpectedLink = "$GithubPageUri/site/$Category/$($FunctionAst.Name).html"
            if (-not $Help -or @($Help.Links | ForEach-Object { $_.Trim() }) -notcontains $ExpectedLink) {
                $Problems.Add("[ $($FunctionAst.Name) ] .LINK must be [ $ExpectedLink ]")
            }

            $Documented = @()
            if ($Help -and $Help.Notes) {
                $Documented = @([regex]::Matches($Help.Notes, '(?m)^\s*Endpoint\s*:\s*(?<Method>GET|POST|PUT|PATCH|DELETE)\s+(?<Uri>\S+)') | ForEach-Object {
                    [PSCustomObject]@{ Method = $_.Groups['Method'].Value; EndpointUri = $_.Groups['Uri'].Value }
                })
            }

            $Example = ''
            if ($Help -and $Help.Examples.Count) { $Example = (($Help.Examples[0] -split "`n") | Where-Object { $_.Trim() } | Select-Object -First 1).Trim() }

            $Functions.Add([PSCustomObject]@{
                Name        = $FunctionAst.Name
                Category    = $Category
                Endpoints   = $Documented
                Example     = $Example
            })

        }

    }

}

#EndRegion  [ Functions ]

#Region     [ Rows ]

$Rows = [System.Collections.Generic.List[object]]::new()

foreach ($Endpoint in $Endpoints) {

    $Key = "$($Endpoint.Method) $($Endpoint.EndpointUri)"
    $Implementing = @($Functions | Where-Object { @($_.Endpoints | Where-Object { "$($_.Method) $($_.EndpointUri)" -eq $Key }).Count })

    if ($Implementing.Count -eq 0) {

        $Reason = $Unsupported[$Key -replace "^(\w+) $([regex]::Escape($ApiPrefix))", '$1 ']
        if (-not $Reason) { $Problems.Add("[ $Key ] has no function & is not listed as unsupported") }

        $Rows.Add([PSCustomObject][ordered]@{
            Category = 'Unsupported'; EndpointUri = $Endpoint.EndpointUri; Method = $Endpoint.Method; Function = ''; Example = ''
            Complete = 'No'; OperationId = $Endpoint.OperationId; Scope = $Endpoint.Scope; Notes = "$Reason"
        })
        continue

    }

    foreach ($Function in $Implementing) {
        $Rows.Add([PSCustomObject][ordered]@{
            Category = $Function.Category; EndpointUri = $Endpoint.EndpointUri; Method = $Endpoint.Method; Function = $Function.Name; Example = $Function.Example
            Complete = 'Yes'; OperationId = $Endpoint.OperationId; Scope = $Endpoint.Scope; Notes = $Endpoint.Summary
        })
    }

}

$KnownKeys = @($Endpoints | ForEach-Object { "$($_.Method) $($_.EndpointUri)" })
foreach ($Function in $Functions) {

    foreach ($Documented in $Function.Endpoints) {
        if ($KnownKeys -notcontains "$($Documented.Method) $($Documented.EndpointUri)") {
            $Problems.Add("[ $($Function.Name) ] documents [ $($Documented.Method) $($Documented.EndpointUri) ], which is not a known endpoint")
        }
    }

    # Functions without an endpoint (module configuration & internal helpers) are tracked as Internal
    if ($Function.Endpoints.Count -eq 0) {

        if ($Function.Category -ne 'Internal') { $Problems.Add("[ $($Function.Name) ] is a public function without an Endpoint line in its .NOTES") }

        $Verb   = ($Function.Name -split '-')[0]
        $Method = switch ($Verb) { 'Add' { 'PUT' } 'Export' { 'PUT' } 'Remove' { 'DELETE' } default { 'GET' } }

        $Rows.Add([PSCustomObject][ordered]@{
            Category = 'Internal'; EndpointUri = ''; Method = $Method; Function = $Function.Name; Example = $Function.Example
            Complete = 'Yes'; OperationId = ''; Scope = ''; Notes = 'Module helper, no API endpoint'
        })

    }

}

$SortedRows = @($Rows | Sort-Object -Property @{ Expression = { if ($_.Category -eq 'Internal') { 0 } elseif ($_.Category -eq 'Unsupported') { 2 } else { 1 } } }, Category, EndpointUri, Method, Function)

#EndRegion  [ Rows ]

#Region     [ Save ]

$CsvText    = ((@($SortedRows | ConvertTo-Csv -NoTypeInformation) -join "`n") + "`n")
$Existing   = if (Test-Path -Path $CsvPath -PathType Leaf) { ([System.IO.File]::ReadAllText($CsvPath)) -replace "`r`n", "`n" } else { $null }
$Changed    = $Existing -cne $CsvText

if ($Problems.Count) { throw "The endpoint tracking has problems:`n - $($Problems -join "`n - ")" }

if ($Test) {
    if ($Changed) { throw "[ $CsvPath ] is out of date, run ./build/Update-EndpointCsv.ps1" }
}
elseif ($Changed -and $PSCmdlet.ShouldProcess($CsvPath, 'Save the endpoint tracking CSV')) {
    [System.IO.File]::WriteAllText($CsvPath, $CsvText, (New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false))
}

[PSCustomObject]@{
    CsvPath         = $CsvPath
    Changed         = $Changed
    Endpoints       = $Endpoints.Count
    Implemented     = @($SortedRows | Where-Object { $_.Complete -eq 'Yes' -and $_.EndpointUri } | ForEach-Object { "$($_.Method) $($_.EndpointUri)" } | Sort-Object -Unique).Count
    Unsupported     = @($SortedRows | Where-Object { $_.Category -eq 'Unsupported' }).Count
    Functions       = $Functions.Count
}

#EndRegion  [ Save ]
