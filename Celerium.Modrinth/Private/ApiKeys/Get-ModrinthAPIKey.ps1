function Get-ModrinthAPIKey {
<#
    .SYNOPSIS
        Gets the Modrinth token

    .DESCRIPTION
        The Get-ModrinthAPIKey cmdlet gets the Modrinth token that was defined
        by Add-ModrinthAPIKey

        By default the token is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the token in plain text

        Avoid writing the plain text token to the console, logs, or transcripts

    .EXAMPLE
        Get-ModrinthAPIKey

        Gets the token and returns it as a SecureString

    .EXAMPLE
        $Token = Get-ModrinthAPIKey -AsPlainText

        Gets the token as plain text & stores it in a variable

    .NOTES
        Endpoint : N/A (reads the token from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthAPIKey.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    process {

        if (-not $ModrinthModuleApiKey) {
            Write-Warning 'The Modrinth token is not set. Run Add-ModrinthAPIKey to set the token'
            return
        }

        if (-not $AsPlainText) { return $ModrinthModuleApiKey }

        $Bstr = [IntPtr]::Zero
        try {
            $Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ModrinthModuleApiKey)
            [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
        }
        finally {
            if ($Bstr -ne [IntPtr]::Zero) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }
        }

    }

}
