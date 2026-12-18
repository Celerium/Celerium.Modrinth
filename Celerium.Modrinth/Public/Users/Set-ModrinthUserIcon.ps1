function Set-ModrinthUserIcon {
<#
    .SYNOPSIS
        Changes the avatar of a Modrinth user

    .DESCRIPTION
        The Set-ModrinthUserIcon cmdlet uploads an image file as the avatar (icon) of a user

        The image extension is read from the file name & must be one of:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        The new avatar may be up to 2MiB in size

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Path
        The path of the image file to upload

    .EXAMPLE
        Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.png

        Uploads avatar.png as the avatar of the user my_user after asking for confirmation

    .EXAMPLE
        Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.webp -Confirm:$false

        Uploads avatar.webp as the avatar of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/user/{id|username}/icon
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUserIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthUserIcon')]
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

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Change the avatar to [ $Path ]")) {

            $RequestParams = @{
                Method          = 'PATCH'
                ResourceUri     = "/user/$([System.Uri]::EscapeDataString($Id))/icon"
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
