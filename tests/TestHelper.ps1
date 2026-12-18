# Shared helpers for the Celerium.Modrinth Pester tests
# This file is dot-sourced by each test file & is not a test file itself

function Get-TestRootPath {
    # The tests folder lives directly under the repository root
    $Path = $PSScriptRoot
    while ($Path -and -not (Test-Path -Path (Join-Path -Path $Path -ChildPath 'Celerium.Modrinth'))) { $Path = Split-Path -Path $Path -Parent }
    return $Path
}

function Get-TestModulePath {
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget
    )

    $RootPath = Get-TestRootPath

    switch ($BuildTarget) {
        'built'     { return Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath $ModuleName) -ChildPath $Version }
        'notBuilt'  { return Join-Path -Path $RootPath -ChildPath $ModuleName }
    }
}

function Import-TestModule {
    <#
        Imports the module that is being tested

        The environment variables that configure the module are removed during the import so that
        unit tests always start from a clean state, unless -KeepEnvironment is used (live tests).
        The configuration file is never read because a path without a configuration file is used
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$ModuleName,

        [Parameter(Mandatory = $true)]
        [string]$Version,

        [Parameter(Mandatory = $true)]
        [ValidateSet('built', 'notBuilt')]
        [string]$BuildTarget,

        [switch]$KeepEnvironment
    )

    $ModulePath = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    $ModulePsd1 = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    Remove-TestModule -ModuleName $ModuleName

    $Saved = @{}
    if (-not $KeepEnvironment) {
        foreach ($Name in 'MODRINTH_BASE_URI', 'MODRINTH_API_KEY') {
            $Saved[$Name] = [Environment]::GetEnvironmentVariable($Name)
            [Environment]::SetEnvironmentVariable($Name, $null)
        }
    }

    try     { Import-Module -Name $ModulePsd1 -Force -ErrorAction Stop *> $null }
    finally { foreach ($Name in $Saved.Keys) { [Environment]::SetEnvironmentVariable($Name, $Saved[$Name]) } }

    # A token saved by Export-ModrinthModuleSettings on the test machine is never used by unit tests
    if (-not $KeepEnvironment) {
        Remove-Variable -Name 'ModrinthModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
        Set-Variable -Name 'ModrinthModuleBaseURI' -Value 'https://api.modrinth.com/v2' -Option ReadOnly -Scope Global -Force
    }
}

function Remove-TestModule {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param ([string]$ModuleName = 'Celerium.Modrinth')

    if (-not $PSCmdlet.ShouldProcess($ModuleName, 'Remove the test module & its variables')) { return }

    foreach ($Name in 'ModrinthModuleApiKey', 'ModrinthModuleBaseURI', 'ModrinthModuleUserAgent', 'ModrinthModuleJSONConversionDepth', 'Invoke_ModrinthRequest_Parameters') {
        Remove-Variable -Name $Name -Scope Global -Force -ErrorAction SilentlyContinue
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

function Get-TestModuleVersion {
    param ([string]$ModuleName = 'Celerium.Modrinth')
    $Manifest = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
    return (Import-PowerShellDataFile -Path $Manifest).ModuleVersion
}

function Test-IsWindowsPlatform {
    return ($PSEdition -eq 'Desktop' -or $IsWindows)
}

function ConvertTo-TestWebResponse {
    <#
        Creates an object that looks like the output of Invoke-WebRequest on Windows PowerShell & PowerShell 7+

        -Content is the response body (an object is converted to JSON). Use it as the output of a
        mocked Invoke-WebRequest
    #>
    param (
        [AllowNull()]
        $Content = $null,

        [int]$StatusCode = 200,

        [hashtable]$Headers = @{}
    )

    $Text = if ($null -eq $Content) { '' } elseif ($Content -is [string]) { $Content } else { ConvertTo-Json -InputObject $Content -Depth 20 -Compress }

    $ResponseHeaders = @{}
    foreach ($Key in $Headers.Keys) { $ResponseHeaders[$Key] = $Headers[$Key] }
    if ($Text -and -not $ResponseHeaders.ContainsKey('Content-Type')) { $ResponseHeaders['Content-Type'] = 'application/json' }

    [PSCustomObject]@{
        StatusCode          = $StatusCode
        Headers             = $ResponseHeaders
        Content             = $Text
        RawContentStream    = New-Object -TypeName System.IO.MemoryStream -ArgumentList (, [System.Text.Encoding]::UTF8.GetBytes($Text))
    }
}

function New-TestHttpError {
    <#
        Creates the ErrorRecord that Invoke-WebRequest throws for an unsuccessful status code

        Windows PowerShell & PowerShell 7+ use different exception types, this exception has the
        Response.StatusCode & Response.Headers properties that both expose
    #>
    param (
        [Parameter(Mandatory = $true)]
        [int]$StatusCode,

        [string]$Body,

        [hashtable]$Headers = @{}
    )

    if (-not ('CeleriumModrinthTestHttpException' -as [type])) {
        Add-Type -TypeDefinition @'
public class CeleriumModrinthTestHttpException : System.Exception
{
    public object Response { get; set; }
    public CeleriumModrinthTestHttpException(string message) : base(message) { }
}
'@
    }

    $Exception = New-Object -TypeName CeleriumModrinthTestHttpException -ArgumentList "Response status code does not indicate success: $StatusCode"
    $Exception.Response = [PSCustomObject]@{ StatusCode = $StatusCode; Headers = $Headers }

    $ErrorRecord = New-Object -TypeName System.Management.Automation.ErrorRecord -ArgumentList $Exception, 'WebCmdletWebResponseException', ([System.Management.Automation.ErrorCategory]::InvalidOperation), $null
    if ($Body) { $ErrorRecord.ErrorDetails = New-Object -TypeName System.Management.Automation.ErrorDetails -ArgumentList $Body }

    return $ErrorRecord
}

function Get-TestEndpointData {
    # Reads docs/Endpoints.csv, the tracking file of every endpoint & the function that implements it
    $CsvPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -ChildPath 'Endpoints.csv'
    return @(Import-Csv -Path $CsvPath)
}

function Get-TestSpec {
    # The converted OpenAPI spec that the functions are based on
    $SpecPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath 'docs') -ChildPath 'Modrinth-openapi.json'
    return (Get-Content -Path $SpecPath -Raw | ConvertFrom-Json)
}

function Invoke-TestScriptAnalyzer {
    <#
        Runs Invoke-ScriptAnalyzer & retries it when it fails with an internal error

        PSScriptAnalyzer runs its rules in parallel & on Windows PowerShell 5.1 it sometimes fails with
        "Collection was modified; enumeration operation may not execute". The analysis is repeated so
        that this does not fail the tests, findings are never ignored
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [string]$Settings
    )

    $Attempt = 0
    while ($true) {
        $Attempt++
        try { return @(Invoke-ScriptAnalyzer -Path $Path -Recurse -Settings $Settings -ErrorAction Stop) }
        catch {
            if ($Attempt -ge 3 -or $_.Exception.Message -notmatch 'Collection was modified') { throw }
            Write-Warning "PSScriptAnalyzer failed with an internal error, retrying [ $Attempt/3 ] - $($_.Exception.Message)"
        }
    }
}