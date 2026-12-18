function Set-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Modifies a gallery image of a Modrinth project

    .DESCRIPTION
        The Set-ModrinthGalleryImage cmdlet modifies the featured state, title, description,
        and/or ordering of a gallery image of a project

        Only the parameters that are used are sent, all other properties of the image are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Url
        The URL of the gallery image to modify

    .PARAMETER Featured
        Whether the image is featured

    .PARAMETER Title
        The new title of the image

    .PARAMETER Description
        The new description of the image

    .PARAMETER Ordering
        The new ordering of the image

    .EXAMPLE
        Set-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Title 'New title'

        Changes the title of the gallery image after asking for confirmation

    .EXAMPLE
        Set-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Featured $true -Ordering 0 -Confirm:$false

        Features the gallery image & moves it to the first position without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Url,

        [Parameter(Mandatory = $false)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [int]$Ordering
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Featured', 'Title', 'Description', 'Ordering'

        if ($QueryParameter.Count -eq 0) { throw 'No properties to modify were defined' }

        $ChangedProperties = ($QueryParameter.Keys | Sort-Object) -join ', '
        $QueryParameter['url'] = $Url

        if ($PSCmdlet.ShouldProcess("Project [ $Id ] gallery image [ $Url ]", "Modify [ $ChangedProperties ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/gallery" -QueryParameter $QueryParameter -Authentication Required
        }

    }

}
