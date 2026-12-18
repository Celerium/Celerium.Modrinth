function Get-ModrinthTagLicense {
<#
    .SYNOPSIS
        Gets the Modrinth licenses or the text of a license

    .DESCRIPTION
        The Get-ModrinthTagLicense cmdlet gets an array of licenses, or gets
        the title & body text of a license by its ID

        The list of licenses is deprecated by Modrinth, use SPDX IDs instead

        A token is not required

    .PARAMETER Id
        The ID of the license to get the text of, such as LGPL-3.0-or-later

    .EXAMPLE
        Get-ModrinthTagLicense

        Returns the short identifier & the name of every license

    .EXAMPLE
        Get-ModrinthTagLicense -Id 'LGPL-3.0-or-later'

        Returns the title & body text of the LGPL-3.0-or-later license

    .EXAMPLE
        'MIT', 'Apache-2.0' | Get-ModrinthTagLicense

        Returns the title & body text of the MIT & Apache-2.0 licenses, one request is made for each license

    .NOTES
        Endpoint : GET /v2/tag/license
        Endpoint : GET /v2/tag/license/{id}

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLicense.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    [Alias('Get-LabrinthTagLicense')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'List'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/license' }
            'ById'  { Invoke-ModrinthRequest -Method GET -ResourceUri "/tag/license/$([System.Uri]::EscapeDataString($Id))" }
        }

    }

}
