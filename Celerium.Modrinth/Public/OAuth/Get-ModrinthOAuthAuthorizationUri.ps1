function Get-ModrinthOAuthAuthorizationUri {
<#
    .SYNOPSIS
        Builds the Modrinth OAuth authorization URL

    .DESCRIPTION
        The Get-ModrinthOAuthAuthorizationUri cmdlet builds the URL of the Modrinth OAuth
        authorization page that a user is redirected to, to authorize an OAuth application

        No request is made, only the URL is built. The OAuth flow is:
            1. Redirect the user (browser) to the returned Uri to authorize the application
            2. Modrinth redirects the user to the redirect URI with a code & the state. Verify
               that the returned state is the same as the State of this cmdlet's output
            3. Exchange the code for an access token with New-ModrinthOAuthToken

        A state is generated from 32 cryptographically random bytes when -State is not used.
        The state protects against cross-site request forgery (CSRF) & clickjacking

        The scope identifiers can be found in the backend source code of Modrinth:
        https://github.com/modrinth/code/blob/main/apps/labrinth/src/models/v3/pats.rs

        The OAuth guide (https://docs.modrinth.com/guide/oauth/) once calls
        https://api.modrinth.com/_internal/oauth/token the authorization URL in its text, but
        its URL table lists https://modrinth.com/auth/authorize as the authorization page,
        which is the URL that is used here. The token URL is only used to exchange the code

        A token is not required

    .PARAMETER ClientId
        The application identifier (client ID) found in the settings of the application

    .PARAMETER RedirectUri
        The URI that the user is redirected to after the authorization

        The redirect URI must be allowlisted in the settings of the application

    .PARAMETER Scope
        The scope identifiers (permissions) that the application needs, such as USER_READ & PROJECT_READ

        The scopes are joined with a plus sign (+), such as USER_READ+PROJECT_READ. An item can
        also contain multiple scopes that are separated by a plus sign, a comma, or whitespace

    .PARAMETER State
        A value that is unique to this authorization request, it is returned unchanged to the
        redirect URI. Optional but recommended

        A cryptographically random state is generated when this parameter is not used

    .PARAMETER AuthorizationUri
        The URL of the authorization page, must be an https URL

        The default is https://modrinth.com/auth/authorize

    .EXAMPLE
        $Authorization = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ', 'PROJECT_READ'

        Builds the authorization URL with a random state, redirect the user to $Authorization.Uri &
        verify that the state returned to the redirect URI equals $Authorization.State

    .EXAMPLE
        Start-Process -FilePath (Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'http://localhost:8080/' -Scope 'USER_READ' -State 'my_unique_state').Uri

        Opens the authorization page in the default browser with the state my_unique_state

    .NOTES
        Endpoint : GET https://modrinth.com/auth/authorize (browser page, the URL is only built, no request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/OAuth/Get-ModrinthOAuthAuthorizationUri.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthOAuthAuthorizationUri')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ClientId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$RedirectUri,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Scope,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$State,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$AuthorizationUri = 'https://modrinth.com/auth/authorize'
    )

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($AuthorizationUri, [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The authorization URI [ $AuthorizationUri ] must be an absolute https URL"
        }

        $Scopes = @($Scope | ForEach-Object { $_ -split '[\s,+]+' } | Where-Object { $_ })
        if ($Scopes.Count -eq 0) { throw 'No scopes were defined' }

        if (-not $PSBoundParameters.ContainsKey('State')) {

            $Bytes  = New-Object -TypeName byte[] -ArgumentList 32
            $Random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
            try { $Random.GetBytes($Bytes) }
            finally { $Random.Dispose() }

            $State = -join ($Bytes | ForEach-Object { $_.ToString('x2') })

        }

        $Query = @(
            'response_type=code'
            'client_id=' + [System.Uri]::EscapeDataString($ClientId)
            'scope=' + (@($Scopes | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join '+')
            'redirect_uri=' + [System.Uri]::EscapeDataString($RedirectUri)
            'state=' + [System.Uri]::EscapeDataString($State)
        ) -join '&'

        $Separator = if ($ParsedUri.Query) { '&' } else { '?' }

        [PSCustomObject]@{
            Uri     = $AuthorizationUri + $Separator + $Query
            State   = $State
        }

    }

}
