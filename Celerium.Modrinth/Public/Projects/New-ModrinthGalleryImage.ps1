function New-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Adds an image to the gallery of a Modrinth project

    .DESCRIPTION
        The New-ModrinthGalleryImage cmdlet uploads an image file to the gallery of a project

        Images of up to 5 MiB can be uploaded. The image extension is read from the file name
        & must be one of: png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Path
        The path of the image file to upload

    .PARAMETER Featured
        Whether the image is featured

    .PARAMETER Title
        The title of the image

    .PARAMETER Description
        The description of the image

    .PARAMETER Ordering
        The ordering of the image. Gallery images are sorted by this value & then alphabetically by title

    .EXAMPLE
        New-ModrinthGalleryImage -Id 'my_project' -Path .\screenshot.png -Featured $false

        Adds screenshot.png to the gallery of the project my_project after asking for confirmation

    .EXAMPLE
        New-ModrinthGalleryImage -Id 'my_project' -Path .\banner.webp -Featured $true -Title 'Banner' -Description 'The banner of my project' -Ordering 0 -Confirm:$false

        Adds banner.webp as a featured gallery image with a title, description, & ordering without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [int]$Ordering
    )

    process {

        $Image = Get-ModrinthImageFile -Path $Path

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Featured', 'Title', 'Description', 'Ordering'
        $QueryParameter['ext'] = $Image.Extension

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Add the gallery image [ $Path ]")) {

            $RequestParams = @{
                Method          = 'POST'
                ResourceUri     = "/project/$([System.Uri]::EscapeDataString($Id))/gallery"
                QueryParameter  = $QueryParameter
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
