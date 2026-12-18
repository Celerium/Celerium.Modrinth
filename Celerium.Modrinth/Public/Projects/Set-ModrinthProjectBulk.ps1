function Set-ModrinthProjectBulk {
<#
    .SYNOPSIS
        Modifies multiple Modrinth projects at once

    .DESCRIPTION
        The Set-ModrinthProjectBulk cmdlet bulk-edits the categories, donation links, & external
        links of multiple projects with a single request

        Only the parameters that are used are sent, all other properties of the projects are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Ids
        The IDs and/or slugs of the projects

    .PARAMETER Categories
        Set all of the categories to the categories specified here

    .PARAMETER AddCategories
        Add all of the categories specified here

    .PARAMETER RemoveCategories
        Remove all of the categories specified here

    .PARAMETER AdditionalCategories
        Set all of the additional categories to the categories specified here

    .PARAMETER AddAdditionalCategories
        Add all of the additional categories specified here

    .PARAMETER RemoveAdditionalCategories
        Remove all of the additional categories specified here

    .PARAMETER DonationUrls
        Set all of the donation links to the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link, such as
        @{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

    .PARAMETER AddDonationUrls
        Add all of the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link

    .PARAMETER RemoveDonationUrls
        Remove all of the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link

    .PARAMETER IssuesUrl
        An optional link to where to submit bugs or issues with the projects

    .PARAMETER SourceUrl
        An optional link to the source code of the projects

    .PARAMETER WikiUrl
        An optional link to the projects' wiki page or other relevant information

    .PARAMETER DiscordUrl
        An optional invite link to the projects' discord

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ issues_url = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthProjectBulk -Ids 'AABBCCDD', 'EEFFGGHH' -AddCategories 'technology'

        Adds the technology category to both projects after asking for confirmation

    .EXAMPLE
        Set-ModrinthProjectBulk -Ids 'my_project', 'my_other_project' -AdditionalProperty @{ discord_url = $null } -Confirm:$false

        Removes the discord link of both projects without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/projects
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectBulk.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProjectBulk')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AddCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$RemoveCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AddAdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$RemoveAdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$DonationUrls,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$AddDonationUrls,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$RemoveDonationUrls,

        [Parameter(Mandatory = $false)]
        [string]$IssuesUrl,

        [Parameter(Mandatory = $false)]
        [string]$SourceUrl,

        [Parameter(Mandatory = $false)]
        [string]$WikiUrl,

        [Parameter(Mandatory = $false)]
        [string]$DiscordUrl,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Categories', 'AddCategories', 'RemoveCategories', 'AdditionalCategories', 'AddAdditionalCategories',
                              'RemoveAdditionalCategories', 'DonationUrls', 'AddDonationUrls', 'RemoveDonationUrls',
                              'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Projects [ $($Ids -join ', ') ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/projects' -QueryParameter @{ ids = $Ids } -Body $RequestBody -Authentication Required
        }

    }

}
