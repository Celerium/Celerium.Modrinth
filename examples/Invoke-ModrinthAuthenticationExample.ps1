<#
.SYNOPSIS
    Shows how to authenticate with the Modrinth API

.DESCRIPTION
    The Invoke-ModrinthAuthenticationExample.ps1 example script shows the two authentication
    methods of the Modrinth API & then makes read-only requests as the authenticated user

    PersonalAccessToken (default)
        Uses a personal access token (PAT) from https://modrinth.com/settings/pats. The token is read
        from the MODRINTH_API_KEY environment variable or prompted for as a SecureString. The token
        needs the USER_READ & NOTIFICATION_READ scopes for this example

    OAuth
        Runs the OAuth authorization code flow: the script shows the authorization URL, you open it in
        a browser & approve the application, then paste the url that Modrinth redirected you to. The
        script checks the state value & exchanges the code for an access token

    No credential is written to disk, the console, or a log. The token is removed from memory at the end

.PARAMETER Method
    The authentication method

    Allowed values:
    'PersonalAccessToken', 'OAuth'

.PARAMETER ClientId
    The client ID of your Modrinth application (OAuth)

.PARAMETER RedirectUri
    A redirect URI that is allowed in the settings of your Modrinth application (OAuth)

.PARAMETER ClientSecret
    The client secret of your Modrinth application (OAuth), prompted for when not defined

.EXAMPLE
    $env:MODRINTH_API_KEY = $null; .\Invoke-ModrinthAuthenticationExample.ps1

    Prompts for a personal access token & shows the authenticated user & the number of unread notifications

.EXAMPLE
    .\Invoke-ModrinthAuthenticationExample.ps1 -Method OAuth -ClientId 'my_client_id' -RedirectUri 'https://localhost/callback'

    Runs the OAuth authorization code flow & shows the authenticated user

.NOTES
    Endpoint : GET /v2/user, GET /v2/user/{id|username}/notifications, POST /_internal/oauth/token (OAuth)

.LINK
    https://github.com/Celerium/Celerium.Modrinth/tree/main/examples
#>

#Requires -Version 5.1

[CmdletBinding(DefaultParameterSetName = 'PersonalAccessToken')]
param (
    [Parameter(Mandatory = $false)]
    [ValidateSet('PersonalAccessToken', 'OAuth')]
    [string]$Method = 'PersonalAccessToken',

    [Parameter(Mandatory = $false)]
    [string]$ClientId,

    [Parameter(Mandatory = $false)]
    [string]$RedirectUri,

    [Parameter(Mandatory = $false)]
    [securestring]$ClientSecret
)

if (-not (Get-Command -Name Get-ModrinthUser -ErrorAction SilentlyContinue)) {
    $SourceManifest = Join-Path -Path (Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Celerium.Modrinth') -ChildPath 'Celerium.Modrinth.psd1'
    if (Test-Path -Path $SourceManifest) { Import-Module -Name $SourceManifest -ErrorAction Stop }
    else { Import-Module -Name Celerium.Modrinth -ErrorAction Stop }
}

try {

    switch ($Method) {

        'PersonalAccessToken' {
            if ($env:MODRINTH_API_KEY) { Add-ModrinthAPIKey -ApiKey $env:MODRINTH_API_KEY }
            else { Add-ModrinthAPIKey -ApiKeySecureString (Read-Host -Prompt 'Modrinth personal access token' -AsSecureString) }
        }

        'OAuth' {
            if (-not $ClientId -or -not $RedirectUri) { throw 'The OAuth method requires -ClientId & -RedirectUri' }
            if (-not $ClientSecret) { $ClientSecret = Read-Host -Prompt 'Modrinth application client secret' -AsSecureString }

            $Authorization = Get-ModrinthOAuthAuthorizationUri -ClientId $ClientId -RedirectUri $RedirectUri -Scope 'USER_READ', 'NOTIFICATION_READ'
            Write-Output "Open this url in a browser & approve the application:`n$($Authorization.Uri)"

            $Callback = [System.Uri](Read-Host -Prompt 'Paste the url that Modrinth redirected you to')
            $Query = @{}
            foreach ($Pair in $Callback.Query.TrimStart('?').Split('&')) {
                $Parts = $Pair.Split('=', 2)
                if ($Parts.Count -eq 2) { $Query[[System.Uri]::UnescapeDataString($Parts[0])] = [System.Uri]::UnescapeDataString($Parts[1]) }
            }

            # The state protects against cross-site request forgery, a different state means the response is not for this request
            if ($Query['state'] -ne $Authorization.State) { throw 'The state of the redirect does not match the state of the authorization request' }
            if (-not $Query['code']) { throw 'The redirect url does not contain an authorization code' }

            $Token = New-ModrinthOAuthToken -Code $Query['code'] -ClientId $ClientId -RedirectUri $RedirectUri -ClientSecret $ClientSecret -Confirm:$false
            Add-ModrinthAPIKey -ApiKeySecureString $Token.AccessToken
            Write-Output "The access token expires at [ $($Token.ExpiresAt.ToString('u')) ]"
        }

    }

    $Test = Test-ModrinthAPIKey
    if (-not $Test.Valid) { throw "The token was not accepted [ $($Test.StatusCode) ]" }

    $User           = Get-ModrinthUser
    $Notifications  = @(Get-ModrinthNotification -UserId $User.id)

    [PSCustomObject]@{
        Id                  = $User.id
        Username            = $User.username
        Role                = $User.role
        Created             = $User.created
        UnreadNotifications = @($Notifications | Where-Object { -not $_.read }).Count
    }

}
finally {
    Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
}
