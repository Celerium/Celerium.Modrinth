function Get-ModrinthTeamMember {
<#
    .SYNOPSIS
        Gets the members of one or more Modrinth teams

    .DESCRIPTION
        The Get-ModrinthTeamMember cmdlet gets the team members of a project, the members
        of a team by the team ID, or the members of multiple teams at once

        The ByProject & Multiple parameter sets do not require a token, but it is sent when it is set
        so that the members that the token can access are returned

        The ByTeam parameter set requires a token with the PROJECT_READ scope

    .PARAMETER ProjectId
        The ID or slug of the project

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER TeamIds
        The IDs of the teams

        An array of team members is returned for each team

    .EXAMPLE
        Get-ModrinthTeamMember -ProjectId 'sodium'

        Returns the team members of the project sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthTeamMember

        Returns the team members of both projects, one request is made for each project

    .EXAMPLE
        Get-ModrinthTeamMember -TeamId 'MMNNOOPP'

        Returns the members of the team MMNNOOPP

    .EXAMPLE
        Get-ModrinthTeamMember -TeamIds 'MMNNOOPP', 'QQRRSSTT'

        Returns the members of both teams with a single request

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/members
        Endpoint : GET /v2/team/{id}/members
        Endpoint : GET /v2/teams
        Scope    : PROJECT_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Get-ModrinthTeamMember.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByProject')]
    [Alias('Get-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ByProject')]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByTeam')]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$TeamIds
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ByProject' { Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/members" }
            'ByTeam'    { Invoke-ModrinthRequest -Method GET -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/members" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/teams' -QueryParameter @{ ids = $TeamIds } }
        }

    }

}
