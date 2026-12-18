function Remove-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Deletes a gallery image of a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthGalleryImage cmdlet deletes an image from the gallery of a project

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Url
        The URL of the gallery image to delete

    .EXAMPLE
        Remove-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png'

        Deletes the gallery image after asking for confirmation

    .EXAMPLE
        Remove-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Confirm:$false

        Deletes the gallery image without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Url
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ] gallery image [ $Url ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/gallery" -QueryParameter @{ url = $Url } -Authentication Required
        }

    }

}
