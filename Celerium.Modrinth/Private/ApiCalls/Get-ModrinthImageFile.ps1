function Get-ModrinthImageFile {
<#
    .SYNOPSIS
        Reads an image file that is uploaded to the Modrinth API

    .DESCRIPTION
        The Get-ModrinthImageFile cmdlet reads an image file & returns its bytes, its
        extension (the ext query parameter of the image endpoints), & its content type

        The extension must be one of the image extensions that the Modrinth API supports:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, & rgb

        This is an internal helper function that is used by the icon & gallery functions.
        No API request is made

    .PARAMETER Path
        The path of the image file

    .EXAMPLE
        Get-ModrinthImageFile -Path .\icon.png

        Returns the bytes of icon.png with the extension png & the content type image/png

    .NOTES
        Endpoint : N/A (internal helper, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthImageFile.html
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    [Alias('Get-LabrinthImageFile')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    process {

        # The content types are the request body types of the image endpoints in the OpenAPI spec
        $ContentTypes = @{
            png     = 'image/png'
            jpg     = 'image/jpeg'
            jpeg    = 'image/jpeg'
            bmp     = 'image/bmp'
            gif     = 'image/gif'
            webp    = 'image/webp'
            svg     = 'image/svg'
            svgz    = 'image/svgz'
            rgb     = 'image/rgb'
        }

        $FilePath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).ProviderPath
        if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) { throw "The image file [ $Path ] was not found" }

        $Extension = [System.IO.Path]::GetExtension($FilePath).TrimStart('.').ToLowerInvariant()
        if (-not $ContentTypes.ContainsKey($Extension)) {
            throw "The image file [ $Path ] has an unsupported extension [ $Extension ], supported extensions: $(($ContentTypes.Keys | Sort-Object) -join ', ')"
        }

        [PSCustomObject]@{
            Bytes       = [System.IO.File]::ReadAllBytes($FilePath)
            Extension   = $Extension
            ContentType = $ContentTypes[$Extension]
        }

    }

}
