function Get-ModrinthThread {
<#
    .SYNOPSIS
        Gets one or more Modrinth threads

    .DESCRIPTION
        The Get-ModrinthThread cmdlet gets a thread (such as the moderation thread of a
        project or a report) by its ID, or gets multiple threads at once by their IDs

        Requires a token with the THREAD_READ scope

    .PARAMETER Id
        The ID of the thread

    .PARAMETER Ids
        The IDs of the threads

    .EXAMPLE
        Get-ModrinthThread -Id 'QQRRSSTT'

        Returns the thread with the ID QQRRSSTT & its messages

    .EXAMPLE
        (Get-ModrinthReport -Id 'RRSSTTUU').thread_id | Get-ModrinthThread

        Returns the thread of the report RRSSTTUU

    .EXAMPLE
        Get-ModrinthThread -Ids 'QQRRSSTT', 'TTUUVVWW'

        Returns both threads with a single request

    .NOTES
        Endpoint : GET /v2/thread/{id}
        Endpoint : GET /v2/threads
        Scope    : THREAD_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthThread.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthThread')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/thread/$([System.Uri]::EscapeDataString($Id))" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/threads' -QueryParameter @{ ids = $Ids } -Authentication Required }
        }

    }

}
