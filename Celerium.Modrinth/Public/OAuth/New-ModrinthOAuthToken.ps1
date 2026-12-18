function New-ModrinthOAuthToken {
<#
    .SYNOPSIS
        Exchanges a Modrinth OAuth authorization code for an access token

    .DESCRIPTION
        The New-ModrinthOAuthToken cmdlet exchanges the authorization code that was returned
        to the redirect URI of an OAuth application for an access token

        Use Get-ModrinthOAuthAuthorizationUri to build the authorization URL that returns the code

        The request is authenticated with the client secret of the application instead of a token,
        the token defined by Add-ModrinthAPIKey is never sent. The client secret is only converted
        to plain text immediately before the request, the code, client secret, & access token are
        never written to the verbose stream, errors, or the debug variable

        The access token is returned as a SecureString, it can be used with
        Add-ModrinthAPIKey -ApiKeySecureString

        The confirmation impact is Low because an access token is created but no Modrinth
        resource is changed

    .PARAMETER Code
        The authorization code that was returned to the redirect URI

    .PARAMETER ClientId
        The application identifier (client ID), the same as in the authorization request

    .PARAMETER RedirectUri
        The redirect URI that was redirected to after the authorization

    .PARAMETER ClientSecret
        The client secret of the application as a SecureString

    .EXAMPLE
        $Token = New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret (Read-Host -Prompt 'Client secret' -AsSecureString); Add-ModrinthAPIKey -ApiKeySecureString $Token.AccessToken

        Exchanges the code for an access token & uses the access token for the following requests

    .EXAMPLE
        (New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret $ClientSecret -Confirm:$false).ExpiresAt

        Exchanges the code for an access token without asking for confirmation & returns
        the date (UTC) that the access token expires

    .NOTES
        Endpoint : POST /_internal/oauth/token

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/OAuth/New-ModrinthOAuthToken.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [Alias('New-LabrinthOAuthToken')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Code,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ClientId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$RedirectUri,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [securestring]$ClientSecret
    )

    process {

        # The code is removed from the bound parameters so that it is not part of the invocation information of an error
        [void]$PSBoundParameters.Remove('Code')

        $FormBody = @{
            code            = $Code
            client_id       = $ClientId
            redirect_uri    = $RedirectUri
            grant_type      = 'authorization_code'
        }

        if ($PSCmdlet.ShouldProcess("OAuth application [ $ClientId ]", 'Exchange the authorization code for an access token')) {

            $Bstr           = [System.IntPtr]::Zero
            $PlainSecret    = $null
            $Headers        = $null
            $Response       = $null

            try {

                # The expiry is calculated from the time before the request so that it is never later than the real expiry
                $RequestTime    = (Get-Date).ToUniversalTime()

                $Bstr           = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ClientSecret)
                $PlainSecret    = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
                $Headers        = @{ Authorization = $PlainSecret }

                $RequestParams = @{
                    Method          = 'POST'
                    ResourceUri     = '/_internal/oauth/token'
                    FormBody        = $FormBody
                    Headers         = $Headers
                    Authentication  = 'None'
                    Unversioned     = $true
                    SensitiveBody   = $true
                }

                $ErrorCount = $Global:Error.Count

                try {
                    $Response = Invoke-ModrinthRequest @RequestParams
                }
                catch {

                    # The original errors are removed & replaced because their inner exceptions can contain the request headers & body
                    $RequestError = $_

                    $Exceptions = @()
                    $Inner = $RequestError.Exception
                    while ($Inner) { $Exceptions += $Inner; $Inner = $Inner.InnerException }

                    $NewCount = $Global:Error.Count - $ErrorCount
                    if ($NewCount -gt 0) { $Global:Error.RemoveRange(0, $NewCount) }
                    foreach ($Item in @($Global:Error)) {
                        $ItemException = if ($Item -is [System.Management.Automation.ErrorRecord]) { $Item.Exception } else { $Item }
                        if ($Exceptions -contains $ItemException) { $Global:Error.Remove($Item) }
                    }

                    $Exception = New-Object -TypeName System.InvalidOperationException -ArgumentList $RequestError.Exception.Message
                    foreach ($Key in 'StatusCode', 'Method', 'ResourceUri') { $Exception.Data[$Key] = $RequestError.Exception.Data[$Key] }

                    $ErrorRecord = New-Object -TypeName System.Management.Automation.ErrorRecord -ArgumentList $Exception, "ModrinthApi.$($Exception.Data['StatusCode'])", $RequestError.CategoryInfo.Category, $ClientId
                    $RequestError = $null

                    $PSCmdlet.ThrowTerminatingError($ErrorRecord)

                }

                $PlainSecret    = $null

                if (-not $Response -or -not $Response.PSObject.Properties['access_token'] -or -not $Response.access_token) {
                    throw 'The response did not contain an access token'
                }

                $AccessToken = New-Object -TypeName System.Security.SecureString
                foreach ($Character in ([string]$Response.access_token).ToCharArray()) { $AccessToken.AppendChar($Character) }
                $AccessToken.MakeReadOnly()

                $ExpiresIn = $null
                $ExpiresAt = $null
                if ($null -ne $Response.expires_in) {
                    $ExpiresIn = [int64]$Response.expires_in
                    $ExpiresAt = $RequestTime.AddSeconds($ExpiresIn)
                }

                [PSCustomObject]@{
                    AccessToken = $AccessToken
                    TokenType   = $Response.token_type
                    ExpiresIn   = $ExpiresIn
                    ExpiresAt   = $ExpiresAt
                }

            }
            finally {

                if ($Bstr -ne [System.IntPtr]::Zero) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }

                # The hashtables are cleared because they are also referenced by the bound parameters of Invoke-ModrinthRequest
                if ($Headers) { $Headers.Clear() }
                $FormBody.Clear()

                $PlainSecret    = $null
                $Headers        = $null
                $RequestParams  = $null
                $Response       = $null

            }

        }

        $FormBody = $null

    }

}
