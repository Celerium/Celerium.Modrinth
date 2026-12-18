function Remove-ModrinthProject {
<#
    .SYNOPSIS
        Deletes a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProject cmdlet deletes a project & all of its versions

        Requires a token with the PROJECT_DELETE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProject -Id 'my_project'

        Deletes the project my_project after asking for confirmation

    .EXAMPLE
        'my_project' | Remove-ModrinthProject -Confirm:$false

        Deletes the project my_project without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}
        Scope    : PROJECT_DELETE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
