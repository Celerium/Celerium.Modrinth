function Add-ModrinthAPIKey {
<#
    .SYNOPSIS
        Sets the token used to authenticate API calls

    .DESCRIPTION
        The Add-ModrinthAPIKey cmdlet sets the token which is used to authenticate
        API calls made to the Modrinth API

        The token can be a personal access token (PAT) or an OAuth access token. It is
        stored in memory as a SecureString & sent in the Authorization header of a request

        Personal access tokens are created in Modrinth
            Settings > Personal access tokens (https://modrinth.com/settings/pats)

        Most read requests do not require a token. Give the token only the scopes you need

    .PARAMETER ApiKey
        Defines your token as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the token which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the token

    .EXAMPLE
        Add-ModrinthAPIKey

        Prompts to enter in the token which will be stored as a SecureString

    .EXAMPLE
        Add-ModrinthAPIKey -ApiKeySecureString (Read-Host -Prompt 'Modrinth token' -AsSecureString)

        Stores a SecureString object as the token

    .EXAMPLE
        $env:MODRINTH_API_KEY | Add-ModrinthAPIKey

        The token is passed in from the pipeline, here from an environment variable

    .NOTES
        Endpoint : N/A (stores the token in memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-ModrinthAPIKey', 'Add-LabrinthAPIKey', 'Set-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText' {
                if ($ApiKey) {
                    $SecureString = New-Object -TypeName System.Security.SecureString
                    foreach ($Character in $ApiKey.Trim().ToCharArray()) { $SecureString.AppendChar($Character) }
                    $SecureString.MakeReadOnly()
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your Modrinth token' -AsSecureString
                }
            }

            'AsSecureString' { $SecureString = $ApiKeySecureString }

        }

        $ApiKey = $null
        Set-Variable -Name 'ModrinthModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

}
