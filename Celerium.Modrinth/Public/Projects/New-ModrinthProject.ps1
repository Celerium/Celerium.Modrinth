function New-ModrinthProject {
<#
    .SYNOPSIS
        Creates a new Modrinth project

    .DESCRIPTION
        The New-ModrinthProject cmdlet creates a project & optionally uploads its icon

        The request is a multipart request with a JSON data part & an optional icon part

        The project is always created as a draft (is_draft = true) without initial versions
        (initial_versions = an empty list), as the API documentation recommends. Upload versions with
        New-ModrinthVersion & gallery images with New-ModrinthGalleryImage after the project is created,
        then submit the project for review by changing its requested status

        Requires a token with the PROJECT_CREATE scope

    .PARAMETER Slug
        The slug of the project, used for vanity URLs

        3 to 64 characters: letters, numbers, & the characters !@$()`.+,"-'_

    .PARAMETER Title
        The title or name of the project

    .PARAMETER Description
        A short sentence summarizing the project, no more than a sentence or two

    .PARAMETER Body
        A long form description of the project (markdown)

    .PARAMETER Categories
        A list of the featured categories that the project has

    .PARAMETER AdditionalCategories
        A list of additional categories that the project also has. These are supplementary
        to the featured categories & do not include them again

    .PARAMETER ClientSide
        The client side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ServerSide
        The server side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ProjectType
        The project type of the project

        Allowed values:
        'mod', 'modpack'

    .PARAMETER LicenseId
        The SPDX license ID of the project, such as LGPL-3.0-or-later

    .PARAMETER LicenseUrl
        The URL to the license of the project

    .PARAMETER IssuesUrl
        An optional link to where to submit bugs or issues with the project

    .PARAMETER SourceUrl
        An optional link to the source code of the project

    .PARAMETER WikiUrl
        An optional link to the project's wiki page or other relevant information

    .PARAMETER DiscordUrl
        An optional invite link to the project's discord

    .PARAMETER DonationUrls
        A list of donation links for the project

        Each item is a hashtable with the id, platform, & url of the donation link, such as
        @{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

    .PARAMETER Status
        The status of the project

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER RequestedStatus
        The requested status when submitting for review or scheduling the project for release.
        The approved status refers to "Public" visibility

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

    .PARAMETER IconPath
        The path of an image file to upload as the icon of the project

        The image extension must be one of: png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

    .PARAMETER AdditionalProperty
        A hashtable of additional properties to send in the JSON data part, such as the deprecated
        is_draft, initial_versions, or gallery_items properties

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthProject -Slug 'my_project' -Title 'My Project' -Description 'A short description' -Body 'A long description' -Categories 'technology' -ClientSide required -ServerSide optional -ProjectType mod -LicenseId 'MIT'

        Creates the draft project my_project after asking for confirmation

    .EXAMPLE
        New-ModrinthProject -Slug 'my_pack' -Title 'My Pack' -Description 'A modpack' -Body 'A long description' -Categories 'adventure' -ClientSide required -ServerSide required -ProjectType modpack -LicenseId 'LGPL-3.0-or-later' -IconPath .\icon.png -Confirm:$false

        Creates the draft modpack my_pack with an icon without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project
        Scope    : PROJECT_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Slug,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Title,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Description,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Body,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $true)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ClientSide,

        [Parameter(Mandatory = $true)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ServerSide,

        [Parameter(Mandatory = $true)]
        [ValidateSet('mod', 'modpack')]
        [string]$ProjectType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$LicenseId,

        [Parameter(Mandatory = $false)]
        [string]$LicenseUrl,

        [Parameter(Mandatory = $false)]
        [string]$IssuesUrl,

        [Parameter(Mandatory = $false)]
        [string]$SourceUrl,

        [Parameter(Mandatory = $false)]
        [string]$WikiUrl,

        [Parameter(Mandatory = $false)]
        [string]$DiscordUrl,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$DonationUrls,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$IconPath,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        # Validates the icon file & extension before the request is confirmed
        if ($IconPath) { $null = Get-ModrinthImageFile -Path $IconPath }

        $DataParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Slug', 'Title', 'Description', 'Body', 'Categories', 'AdditionalCategories', 'ClientSide', 'ServerSide',
                              'ProjectType', 'LicenseId', 'LicenseUrl', 'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl', 'DonationUrls',
                              'Status', 'RequestedStatus'
            InputObject     = $AdditionalProperty
        }
        $Data = ConvertTo-ModrinthApiParameter @DataParams

        if (-not $Data.ContainsKey('is_draft'))         { $Data['is_draft']         = $true }
        if (-not $Data.ContainsKey('initial_versions')) { $Data['initial_versions'] = @() }

        if ($PSCmdlet.ShouldProcess("Project [ $Slug ]", 'Create')) {

            $Files = @()
            if ($IconPath) { $Files = @( @{ Name = 'icon'; Path = $IconPath } ) }

            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File $Files

            Invoke-ModrinthRequest -Method POST -ResourceUri '/project' -RawBody $Multipart.Body -ContentType $Multipart.ContentType -Authentication Required

        }

    }

}
