function Remove-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Modrinth configuration folder

    .DESCRIPTION
        The Remove-ModrinthModuleSettings cmdlet removes the Modrinth configuration folder and its files

        The cmdlet can also remove the token & base URI from memory

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration folder

        By default the configuration folder is located at:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER AndVariables
        Also removes the token & base URI from memory

    .EXAMPLE
        Remove-ModrinthModuleSettings

        Removes the default configuration folder when it exists

    .EXAMPLE
        Remove-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -AndVariables

        Removes the C:\Celerium.Modrinth configuration folder & the token & base URI from memory

    .NOTES
        Endpoint : N/A (removes a local folder, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthModuleSettings.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    [Alias('Remove-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [switch]$AndVariables
    )

    process {

        if (-not (Test-Path -Path $ModrinthConfigPath)) {
            Write-Warning "No configuration folder found at [ $ModrinthConfigPath ]"
            return
        }

        if ($PSCmdlet.ShouldProcess($ModrinthConfigPath, 'Remove the Modrinth configuration folder')) {

            Remove-Item -Path $ModrinthConfigPath -Recurse -Force -Confirm:$false

            if ($AndVariables) {
                Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
                Remove-ModrinthBaseURI -Confirm:$false -WarningAction SilentlyContinue
            }

            if (Test-Path -Path $ModrinthConfigPath) { Write-Error "The configuration folder could not be removed from [ $ModrinthConfigPath ]" }
            else { Write-Verbose "The configuration folder was removed from [ $ModrinthConfigPath ]" }

        }

    }

}
