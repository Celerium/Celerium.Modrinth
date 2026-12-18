function Import-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Imports the Modrinth base URI, token, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-ModrinthModuleSettings cmdlet imports the Modrinth base URI, token, & JSON configuration
        information stored in the Modrinth configuration file to the current session

        The MODRINTH_BASE_URI & MODRINTH_API_KEY environment variables are also supported and take
        precedence over the values stored in the configuration file

        When no base URI is found the default base URI (https://api.modrinth.com/v2) is used

        The cmdlet also sets the uniquely identifying User-Agent header that the Modrinth API requires

        This cmdlet runs automatically when the module is imported

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-ModrinthModuleSettings

        Imports the settings from the default configuration file & the environment variables

    .EXAMPLE
        Import-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1

        Imports the settings from C:\Celerium.Modrinth\MyConfig.psd1 & the environment variables

    .NOTES
        Endpoint : N/A (reads a local file & environment variables, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Import-ModrinthModuleSettings.html
#>

    [CmdletBinding()]
    [Alias('Import-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1'
    )

    process {

        $ModrinthConfig = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        $Module         = $MyInvocation.MyCommand.Module
        $ModuleVersion  = if ($Module -and $Module.Version -and $Module.Version -ne [version]'0.0') { $Module.Version.ToString() } else { '0.0.0' }

        # The version of a root module (the built psm1) is still 0.0 while it is loading, so it is read from its manifest
        if ($ModuleVersion -eq '0.0.0' -and $Module -and $Module.ModuleBase) {
            $ModuleManifest = Join-Path -Path $Module.ModuleBase -ChildPath 'Celerium.Modrinth.psd1'
            if (Test-Path -Path $ModuleManifest -PathType Leaf) {
                try {
                    $ManifestVersion = [string](Import-PowerShellDataFile -Path $ModuleManifest -ErrorAction Stop).ModuleVersion
                    if ($ManifestVersion) { $ModuleVersion = $ManifestVersion }
                }
                catch { Write-Verbose "The module version could not be read from [ $ModuleManifest ]" }
            }
        }

        # The Modrinth API requires a uniquely identifying User-Agent, the value must also be a valid RFC 9110 User-Agent for PowerShell 7+
        $Platform = if ($PSVersionTable.PSEdition -eq 'Core') { "PowerShell/$($PSVersionTable.PSVersion)" } else { "WindowsPowerShell/$($PSVersionTable.PSVersion)" }
        $UserAgent = "Celerium.Modrinth/$ModuleVersion (+https://github.com/Celerium/Celerium.Modrinth) $Platform"

        Set-Variable -Name 'ModrinthModuleUserAgent'            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name 'ModrinthModuleJSONConversionDepth'  -Value 100 -Scope Global -Force

        if (Test-Path -Path $ModrinthConfig -PathType Leaf) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ModrinthConfig -ErrorAction Stop

                if ($TempConfig.ModrinthModuleBaseURI) { Add-ModrinthBaseURI -BaseUri $TempConfig.ModrinthModuleBaseURI }

                if ($TempConfig.ModrinthModuleJSONConversionDepth) {
                    Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value ([int]$TempConfig.ModrinthModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.ModrinthModuleApiKey) {
                    Add-ModrinthAPIKey -ApiKeySecureString (ConvertTo-SecureString -String $TempConfig.ModrinthModuleApiKey)
                }

                Write-Verbose "The Celerium.Modrinth module configuration was loaded from [ $ModrinthConfig ]"
            }
            catch {
                Write-Warning "The Celerium.Modrinth module configuration at [ $ModrinthConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                $TempConfig = $null
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ModrinthConfig ], run Add-ModrinthAPIKey to add a token"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:MODRINTH_BASE_URI) {
            try { Add-ModrinthBaseURI -BaseUri $env:MODRINTH_BASE_URI }
            catch { Write-Warning "The MODRINTH_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:MODRINTH_API_KEY) { Add-ModrinthAPIKey -ApiKey $env:MODRINTH_API_KEY }

        if (-not $ModrinthModuleBaseURI) { Add-ModrinthBaseURI }

    }

}
