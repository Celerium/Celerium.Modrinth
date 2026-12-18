function Remove-ModrinthBaseURI {
<#
    .SYNOPSIS
        Removes the Modrinth base URI from memory

    .DESCRIPTION
        The Remove-ModrinthBaseURI cmdlet removes the Modrinth base URI that was
        defined by Add-ModrinthBaseURI from memory

    .EXAMPLE
        Remove-ModrinthBaseURI

        Removes the Modrinth base URI from memory

    .NOTES
        Endpoint : N/A (removes the base URI from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthBaseURI.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'None')]
    [Alias('Remove-LabrinthBaseURI')]
    param ()

    process {

        if ($ModrinthModuleBaseURI) {
            if ($PSCmdlet.ShouldProcess('ModrinthModuleBaseURI', 'Remove variable')) {
                Remove-Variable -Name 'ModrinthModuleBaseURI' -Scope Global -Force
            }
        }
        else { Write-Warning 'The Modrinth base URI is not set. Nothing to remove' }

    }

}
