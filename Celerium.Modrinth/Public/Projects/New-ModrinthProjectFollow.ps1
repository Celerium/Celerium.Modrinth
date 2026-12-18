function New-ModrinthProjectFollow {
<#
    .SYNOPSIS
        Follows a Modrinth project

    .DESCRIPTION
        The New-ModrinthProjectFollow cmdlet follows a project as the user of the token

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        New-ModrinthProjectFollow -Id 'sodium'

        Follows the project sodium after asking for confirmation

    .EXAMPLE
        'sodium', 'lithium' | New-ModrinthProjectFollow -Confirm:$false

        Follows the projects sodium & lithium without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/follow
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectFollow.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProjectFollow')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Follow')) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/follow" -Authentication Required
        }

    }

}
