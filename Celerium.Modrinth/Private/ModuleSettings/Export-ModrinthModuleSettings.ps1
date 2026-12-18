function Export-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Exports the Modrinth base URI, token, & JSON configuration information to file

    .DESCRIPTION
        The Export-ModrinthModuleSettings cmdlet exports the Modrinth base URI, token,
        & JSON configuration information to file

        On Windows the token is encrypted with the Windows Data Protection API (DPAPI), so it can
        only be decrypted by the same Windows account on the same computer

        On Linux & macOS a SecureString is NOT encrypted, so the token is never written to the file.
        Use the MODRINTH_API_KEY environment variable or a secret store, such as
        Microsoft.PowerShell.SecretManagement, to provide the token instead

    .PARAMETER ModrinthConfigPath
        Define the location to store the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-ModrinthModuleSettings

        Validates that the base URI & JSON depth are set then exports their values (& the
        encrypted token on Windows) to the current user's Modrinth configuration file

    .EXAMPLE
        Export-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1

        Exports the settings to C:\Celerium.Modrinth\MyConfig.psd1

    .NOTES
        Endpoint : N/A (writes a local file, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Export-ModrinthModuleSettings.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Export-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1'
    )

    process {

        $IsWindowsPlatform  = $IsWindows -or $PSEdition -eq 'Desktop'
        $ModrinthConfig     = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        $MissingVariables = foreach ($GlobalVariable in 'ModrinthModuleBaseURI', 'ModrinthModuleJSONConversionDepth') {
            if (-not (Get-Variable -Name $GlobalVariable -Scope Global -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }
        if ($MissingVariables) {
            throw "Failed to export the Modrinth module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $EncryptedApiKey = ''
        if ($ModrinthModuleApiKey) {
            if ($IsWindowsPlatform) {
                Write-Verbose 'The token is encrypted with the Windows Data Protection API (DPAPI)'
                $EncryptedApiKey = ConvertFrom-SecureString -SecureString $ModrinthModuleApiKey
            }
            else {
                Write-Warning 'The token is not exported because a SecureString is not encrypted on Linux & macOS. Use the MODRINTH_API_KEY environment variable or a secret store instead'
            }
        }

        $Content = @"
@{
    ModrinthModuleBaseURI             = '$($ModrinthModuleBaseURI -replace "'","''")'
    ModrinthModuleApiKey              = '$EncryptedApiKey'
    ModrinthModuleJSONConversionDepth = '$([int]$ModrinthModuleJSONConversionDepth)'
}
"@

        if ($PSCmdlet.ShouldProcess($ModrinthConfig, 'Export the Modrinth module settings')) {

            $Folder = New-Item -Path $ModrinthConfigPath -ItemType Directory -Force
            if ($IsWindowsPlatform) { $Folder.Attributes = $Folder.Attributes -bor [System.IO.FileAttributes]::Hidden }

            Set-Content -Path $ModrinthConfig -Value $Content -Encoding UTF8 -Force

        }

    }

}
