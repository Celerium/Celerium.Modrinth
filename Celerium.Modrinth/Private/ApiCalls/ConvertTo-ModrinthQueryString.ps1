function ConvertTo-ModrinthQueryString {
<#
    .SYNOPSIS
        Converts query parameters into a url encoded query string

    .DESCRIPTION
        The ConvertTo-ModrinthQueryString cmdlet converts & formats a hashtable
        of query parameters into a url encoded query string that is appended to
        the resource uri of an API call

        This is an internal helper function that is used by Invoke-ModrinthRequest

        Conversion rules:
            - $null values are skipped
            - Arrays are sent as JSON arrays, such as ids=["AABBCCDD","EEFFGGHH"],
              because the Modrinth API expects JSON encoded arrays in the query string
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ssZ
            - Booleans are sent as lowercase true\false
            - Keys are sorted so that the same parameters always create the same query string

    .PARAMETER QueryParameter
        Hashtable of query string parameters, the keys must be the API parameter names

    .EXAMPLE
        ConvertTo-ModrinthQueryString -QueryParameter @{ ids = 'AABBCCDD','EEFFGGHH' }

        Returns 'ids=%5B%22AABBCCDD%22%2C%22EEFFGGHH%22%5D'

    .EXAMPLE
        ConvertTo-ModrinthQueryString -QueryParameter @{ featured = $true; limit = 10 }

        Returns 'featured=true&limit=10'

    .NOTES
        Endpoint : N/A (internal helper, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthQueryString.html
#>

    [CmdletBinding()]
    [OutputType([string])]
    [Alias('ConvertTo-LabrinthQueryString')]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$QueryParameter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }
            if ($Value -is [System.Management.Automation.SwitchParameter]) { return $Value.IsPresent.ToString().ToLowerInvariant() }
            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $QueryParameter -or @($QueryParameter.Keys).Count -eq 0) { return '' }

        $Keys = [string[]]@($QueryParameter.Keys)
        [System.Array]::Sort($Keys, [System.StringComparer]::Ordinal)

        $Pairs = foreach ($Key in $Keys) {

            $Value = $QueryParameter[$Key]
            if ($null -eq $Value) { continue }

            $EncodedKey = [System.Uri]::EscapeDataString($Key)

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {
                $Items      = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { ConvertTo-QueryValue -Value $_ })
                $JsonArray  = ConvertTo-Json -InputObject ([string[]]$Items) -Compress
                "$EncodedKey=$([System.Uri]::EscapeDataString($JsonArray))"
            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return (@($Pairs) -join '&')

    }

    end {}

}
