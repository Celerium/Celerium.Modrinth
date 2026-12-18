function New-ModrinthTeamJoin {
<#
    .SYNOPSIS
        Joins a Modrinth team

    .DESCRIPTION
        The New-ModrinthTeamJoin cmdlet accepts the pending invite of the user of the token to a team

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .EXAMPLE
        New-ModrinthTeamJoin -TeamId 'MMNNOOPP'

        Accepts the invite to the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        (Get-ModrinthProject -Id 'my_project').team | New-ModrinthTeamJoin -Confirm:$false

        Accepts the invite to the team of the project my_project without asking for confirmation

    .NOTES
        Endpoint : POST /v2/team/{id}/join
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamJoin.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthTeamJoin')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId
    )

    process {

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", 'Accept the invite & join the team')) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/join" -Authentication Required
        }

    }

}
