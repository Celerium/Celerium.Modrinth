function Remove-ModrinthProjectFollow {
<#
    .SYNOPSIS
        Unfollows a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProjectFollow cmdlet unfollows a project as the user of the token

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProjectFollow -Id 'sodium'

        Unfollows the project sodium after asking for confirmation

    .EXAMPLE
        'sodium', 'lithium' | Remove-ModrinthProjectFollow -Confirm:$false

        Unfollows the projects sodium & lithium without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/follow
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProjectFollow.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProjectFollow')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Unfollow')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/follow" -Authentication Required
        }

    }

}
