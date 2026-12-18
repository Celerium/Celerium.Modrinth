function Remove-ModrinthVersion {
<#
    .SYNOPSIS
        Deletes a Modrinth version

    .DESCRIPTION
        The Remove-ModrinthVersion cmdlet deletes a version & its files

        Requires a token with the VERSION_DELETE scope

    .PARAMETER Id
        The ID of the version

    .EXAMPLE
        Remove-ModrinthVersion -Id 'IIJJKKLL'

        Deletes the version IIJJKKLL after asking for confirmation

    .EXAMPLE
        'IIJJKKLL', 'MMNNOOPP' | Remove-ModrinthVersion -Confirm:$false

        Deletes the versions IIJJKKLL & MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/version/{id}
        Scope    : VERSION_DELETE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Remove-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
