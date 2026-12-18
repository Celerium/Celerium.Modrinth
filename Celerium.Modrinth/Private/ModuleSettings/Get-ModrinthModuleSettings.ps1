function Get-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Modrinth configuration settings

    .DESCRIPTION
        The Get-ModrinthModuleSettings cmdlet gets the saved Modrinth configuration settings
        from the local system

        The token is returned as it is stored in the file (encrypted on Windows, empty on Linux & macOS)

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Modrinth configuration file

    .EXAMPLE
        Get-ModrinthModuleSettings

        Gets the contents of the configuration file that was created with Export-ModrinthModuleSettings

    .EXAMPLE
        Get-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file C:\Celerium.Modrinth\MyConfig.psd1 in the default editor

    .NOTES
        Endpoint : N/A (reads a local file, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthModuleSettings.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1',

        [Parameter(Mandatory = $false)]
        [switch]$OpenConfigFile
    )

    process {

        $ModrinthConfig = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        if (-not (Test-Path -Path $ModrinthConfig -PathType Leaf)) {
            Write-Verbose "No configuration file found at [ $ModrinthConfig ]"
            return
        }

        if ($OpenConfigFile) { Invoke-Item -Path $ModrinthConfig }
        else { Import-PowerShellDataFile -Path $ModrinthConfig }

    }

}
