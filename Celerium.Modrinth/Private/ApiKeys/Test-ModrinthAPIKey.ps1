function Test-ModrinthAPIKey {
<#
    .SYNOPSIS
        Tests the Modrinth token

    .DESCRIPTION
        The Test-ModrinthAPIKey cmdlet tests the base URI & token that are defined
        by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

        The test makes a single GET request to the /user endpoint, which returns the
        user that the token belongs to & requires the USER_READ scope

        A 200 status code means the token is valid. A 401 status code means the token
        was not accepted or does not have the USER_READ scope

        The token is never part of the output

    .PARAMETER BaseUri
        Define the base URI for the Modrinth API connection

        By default the value used is the one defined by the Add-ModrinthBaseURI function

    .EXAMPLE
        Test-ModrinthAPIKey

        Tests the base URI & token that are defined by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

    .EXAMPLE
        Test-ModrinthAPIKey -BaseUri 'https://staging-api.modrinth.com/v2'

        Tests the token against the staging API

    .NOTES
        Endpoint : GET /v2/user

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Test-ModrinthAPIKey.html
#>

    [CmdletBinding()]
    [Alias('Test-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $ModrinthModuleBaseURI
    )

    process {

        $ApiKey = Get-ModrinthAPIKey -AsPlainText -WarningAction SilentlyContinue

        if (-not $BaseUri -or -not $ApiKey) {
            Write-Error 'The base URI and or token are not set. Please run the Add-ModrinthAPIKey & Add-ModrinthBaseURI cmdlets before running this function'
            return
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri, [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            Write-Error "The base URI [ $BaseUri ] is not valid, it must be an absolute https url"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + '/user'
        Write-Verbose "Testing the token against [ $TargetUri ]"

        $UserAgent = if ($ModrinthModuleUserAgent) { $ModrinthModuleUserAgent } else { 'Celerium.Modrinth (+https://github.com/Celerium/Celerium.Modrinth)' }

        $RestOutput = $null
        try {

            $Parameters = @{
                Method          = 'GET'
                Uri             = $TargetUri
                Headers         = @{ Authorization = $ApiKey }
                UserAgent       = $UserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            $RestOutput = Invoke-WebRequest @Parameters

        }
        catch {

            # On PowerShell 7+ the exception keeps the request message with its Authorization header
            $ErrorList = Get-Variable -Name 'Error' -Scope Global -ValueOnly
            foreach ($Item in @($ErrorList)) {
                if (($Item -is [System.Management.Automation.ErrorRecord] -and [object]::ReferenceEquals($Item.Exception, $_.Exception)) -or [object]::ReferenceEquals($Item, $_)) { $ErrorList.Remove($Item) }
            }

            $StatusCode = $null
            if ($_.Exception.PSObject.Properties['Response'] -and $_.Exception.Response) {
                try { $StatusCode = [int]$_.Exception.Response.StatusCode } catch { $StatusCode = $null }
            }

            [PSCustomObject]@{
                Method      = 'GET'
                StatusCode  = $StatusCode
                Valid       = $false
                Message     = $_.Exception.Message
                URI         = $TargetUri
            }

        }
        finally {
            $ApiKey     = $null
            $Parameters = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                Method      = 'GET'
                StatusCode  = [int]$RestOutput.StatusCode
                Valid       = $true
                Message     = 'The token is valid'
                URI         = $TargetUri
            }

        }

    }

}
