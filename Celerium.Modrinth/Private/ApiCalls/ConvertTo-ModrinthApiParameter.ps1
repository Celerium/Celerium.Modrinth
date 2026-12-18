function ConvertTo-ModrinthApiParameter {
<#
    .SYNOPSIS
        Converts the bound parameters of a function into API parameters

    .DESCRIPTION
        The ConvertTo-ModrinthApiParameter cmdlet converts the bound parameters of a
        public function into a hashtable that uses the parameter names of the Modrinth API

        Only the parameters listed in -Include are converted, so path parameters & switches
        are never sent by mistake. A parameter that was not bound is not added, which keeps an
        omitted parameter different from an explicit $null, $false, 0, or empty array

        PascalCase parameter names are converted to the snake_case names of the API,
        such as GameVersions = game_versions, unless the name is defined in -NameMap

        This is an internal helper function that is used by the public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Include
        The names of the parameters to convert

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to an API parameter name

    .PARAMETER InputObject
        An optional hashtable of API parameters that the converted parameters are added to

        Converted parameters replace values with the same name

    .EXAMPLE
        ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'GameVersions', 'Loaders'

        Returns @{ game_versions = ...; loaders = ... } for the parameters that were bound

    .EXAMPLE
        ConvertTo-ModrinthApiParameter -BoundParameter @{ NeoForge = 'only' } -Include 'NeoForge' -NameMap @{ NeoForge = 'neoforge' }

        Returns @{ neoforge = 'only' }

    .NOTES
        Endpoint : N/A (internal helper, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthApiParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    [Alias('ConvertTo-LabrinthApiParameter')]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.IDictionary]$BoundParameter,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Include,

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{},

        [Parameter(Mandatory = $false)]
        [System.Collections.IDictionary]$InputObject
    )

    process {

        $Result = @{}
        if ($InputObject) { foreach ($Key in $InputObject.Keys) { $Result[[string]$Key] = $InputObject[$Key] } }

        foreach ($Name in $Include) {

            if (@($BoundParameter.Keys) -notcontains $Name) { continue }

            $ApiName = if ($NameMap.ContainsKey($Name)) { $NameMap[$Name] }
                       else { ([regex]::Replace($Name, '(?<=[a-z0-9])([A-Z])', '_$1')).ToLowerInvariant() }

            $Value = $BoundParameter[$Name]
            if ($Value -is [System.Management.Automation.SwitchParameter]) { $Value = $Value.IsPresent }

            $Result[$ApiName] = $Value

        }

        return $Result

    }

}
