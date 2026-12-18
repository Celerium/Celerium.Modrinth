function Get-ModrinthTagDonationPlatform {
<#
    .SYNOPSIS
        Gets the Modrinth donation platforms

    .DESCRIPTION
        The Get-ModrinthTagDonationPlatform cmdlet gets an array of donation platforms,
        the short identifier & the name of each platform

        A token is not required

    .EXAMPLE
        Get-ModrinthTagDonationPlatform

        Returns all donation platforms

    .NOTES
        Endpoint : GET /v2/tag/donation_platform

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagDonationPlatform.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagDonationPlatform')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/donation_platform'

    }

}
