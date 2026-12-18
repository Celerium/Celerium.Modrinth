function Remove-ModrinthAPIKey {
<#
    .SYNOPSIS
        Removes the Modrinth token from memory

    .DESCRIPTION
        The Remove-ModrinthAPIKey cmdlet removes the Modrinth token that was
        defined by Add-ModrinthAPIKey from memory

        The token itself is not revoked, revoke a token in the Modrinth settings

    .EXAMPLE
        Remove-ModrinthAPIKey

        Removes the Modrinth token from memory

    .NOTES
        Endpoint : N/A (removes the token from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthAPIKey.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'None')]
    [Alias('Remove-LabrinthAPIKey')]
    param ()

    process {

        if ($ModrinthModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('ModrinthModuleApiKey', 'Remove variable')) {
                Remove-Variable -Name 'ModrinthModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning 'The Modrinth token is not set. Nothing to remove' }

    }

}
