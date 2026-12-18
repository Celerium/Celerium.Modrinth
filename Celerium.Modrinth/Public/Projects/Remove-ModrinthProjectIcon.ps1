function Remove-ModrinthProjectIcon {
<#
    .SYNOPSIS
        Deletes the icon of a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProjectIcon cmdlet deletes the icon of a project

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProjectIcon -Id 'my_project'

        Deletes the icon of the project my_project after asking for confirmation

    .EXAMPLE
        'my_project' | Remove-ModrinthProjectIcon -Confirm:$false

        Deletes the icon of the project my_project without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/icon
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProjectIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProjectIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Delete the icon')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/icon" -Authentication Required
        }

    }

}
