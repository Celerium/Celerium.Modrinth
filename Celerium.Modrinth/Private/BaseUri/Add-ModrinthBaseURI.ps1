function Add-ModrinthBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Modrinth API connection

    .DESCRIPTION
        The Add-ModrinthBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseUri
        Sets the base URI for the Modrinth API connection

        The URL must use https

        Default value: https://api.modrinth.com/v2

    .PARAMETER Environment
        Defines the Modrinth environment to use, which sets a predefined base URI

        Allowed values:
        'Production', 'Staging'

        Production  = https://api.modrinth.com/v2
        Staging     = https://staging-api.modrinth.com/v2

    .EXAMPLE
        Add-ModrinthBaseURI

        The base URI will use https://api.modrinth.com/v2

    .EXAMPLE
        Add-ModrinthBaseURI -Environment Staging

        The base URI will use https://staging-api.modrinth.com/v2, which is recommended while testing

    .EXAMPLE
        'https://myapi.gateway.celerium.org/v2' | Add-ModrinthBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org/v2

    .NOTES
        Endpoint : N/A (stores the base URI in memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-ModrinthBaseURI', 'Add-LabrinthBaseURI', 'Set-LabrinthBaseURI')]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = 'https://api.modrinth.com/v2',

        [Parameter(Mandatory = $true, ParameterSetName = 'Environment')]
        [ValidateSet('Production', 'Staging')]
        [string]$Environment
    )

    process {

        if ($PSCmdlet.ParameterSetName -eq 'Environment') {
            $BaseUri = switch ($Environment) {
                'Production'    { 'https://api.modrinth.com/v2' }
                'Staging'       { 'https://staging-api.modrinth.com/v2' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseUri ] is not valid, it must be an absolute https url such as https://api.modrinth.com/v2"
        }

        # The query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'ModrinthModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

}
