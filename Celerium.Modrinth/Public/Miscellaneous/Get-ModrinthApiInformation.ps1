function Get-ModrinthApiInformation {
<#
    .SYNOPSIS
        Gets information about the Modrinth API

    .DESCRIPTION
        The Get-ModrinthApiInformation cmdlet gets information about the Modrinth API,
        the about message, the documentation link, the name, & the version of the API

        This can be used to test that the API can be reached. The request is sent to the
        root of the API host, such as https://staging-api.modrinth.com

        The production API host (https://api.modrinth.com) currently redirects this request to
        the documentation (https://docs.modrinth.com) instead of returning the information, an
        error is written when the response is not the API information. The staging API returns
        the information, use Add-ModrinthBaseURI -Environment Staging to use the staging API

        A token is not required

    .EXAMPLE
        Get-ModrinthApiInformation

        Returns the about message, documentation link, name, & version of the API

    .EXAMPLE
        Add-ModrinthBaseURI -Environment Staging; (Get-ModrinthApiInformation).version

        Uses the staging API & returns the version of the API

    .NOTES
        Endpoint : GET /
        This endpoint is documented in the description of the OpenAPI spec, not in its paths

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthApiInformation.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthApiInformation')]
    param ()

    process {

        $Response = Invoke-ModrinthRequest -Method GET -ResourceUri '/' -Unversioned

        # A redirect to an HTML page, such as the documentation, is followed & returned as a string
        if ($null -eq $Response -or $Response -is [string] -or -not $Response.PSObject.Properties['name']) {
            Write-Error -Message 'The API host did not return the API information, the production API redirects this request to the documentation. Use Add-ModrinthBaseURI -Environment Staging to use the staging API' -Category InvalidResult
            return
        }

        $Response

    }

}
