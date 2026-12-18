function Get-ModrinthBaseURI {
<#
    .SYNOPSIS
        Shows the Modrinth base URI

    .DESCRIPTION
        The Get-ModrinthBaseURI cmdlet shows the Modrinth base URI that was
        defined by Add-ModrinthBaseURI

    .EXAMPLE
        Get-ModrinthBaseURI

        Shows the Modrinth base URI, such as https://api.modrinth.com/v2

    .NOTES
        Endpoint : N/A (reads the base URI from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthBaseURI.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthBaseURI')]
    param ()

    process {

        if ($ModrinthModuleBaseURI) { $ModrinthModuleBaseURI }
        else { Write-Warning 'The Modrinth base URI is not set. Run Add-ModrinthBaseURI to set the base URI' }

    }

}
