function Set-ModrinthProject {
<#
    .SYNOPSIS
        Modifies a Modrinth project

    .DESCRIPTION
        The Set-ModrinthProject cmdlet modifies the properties of a project

        Only the parameters that are used are sent, all other properties of the project are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Slug
        The slug of the project, used for vanity URLs

    .PARAMETER Title
        The title or name of the project

    .PARAMETER Description
        A short description of the project

    .PARAMETER Body
        A long form description of the project (markdown)

    .PARAMETER Categories
        A list of the categories that the project has

    .PARAMETER AdditionalCategories
        A list of categories which are searchable but non-primary

    .PARAMETER Status
        The status of the project

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER RequestedStatus
        The requested status when submitting for review or scheduling the project for release

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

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

    .PARAMETER ClientSide
        The client side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ServerSide
        The server side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ModerationMessage
        The title of the moderators' message for the project

    .PARAMETER ModerationMessageBody
        The body of the moderators' message for the project

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ issues_url = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthProject -Id 'my_project' -Title 'My Project' -Description 'A short description'

        Changes the title & description of the project my_project after asking for confirmation

    .EXAMPLE
        Set-ModrinthProject -Id 'my_project' -AdditionalProperty @{ wiki_url = $null } -Confirm:$false

        Removes the wiki link of the project my_project without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Slug,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus,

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
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ClientSide,

        [Parameter(Mandatory = $false)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ServerSide,

        [Parameter(Mandatory = $false)]
        [string]$ModerationMessage,

        [Parameter(Mandatory = $false)]
        [string]$ModerationMessageBody,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Slug', 'Title', 'Description', 'Body', 'Categories', 'AdditionalCategories', 'Status', 'RequestedStatus',
                              'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl', 'DonationUrls', 'ClientSide', 'ServerSide',
                              'ModerationMessage', 'ModerationMessageBody'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
