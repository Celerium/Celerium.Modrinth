function Set-ModrinthProjectIcon {
<#
    .SYNOPSIS
        Changes the icon of a Modrinth project

    .DESCRIPTION
        The Set-ModrinthProjectIcon cmdlet uploads an image file as the icon of a project

        The image extension is read from the file name & must be one of:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Path
        The path of the image file to upload

    .EXAMPLE
        Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.png

        Uploads icon.png as the icon of the project my_project after asking for confirmation

    .EXAMPLE
        Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.webp -Confirm:$false

        Uploads icon.webp as the icon of the project my_project without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}/icon
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProjectIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    process {

        $Image = Get-ModrinthImageFile -Path $Path

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Change the icon to [ $Path ]")) {

            $RequestParams = @{
                Method          = 'PATCH'
                ResourceUri     = "/project/$([System.Uri]::EscapeDataString($Id))/icon"
                QueryParameter  = @{ ext = $Image.Extension }
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
