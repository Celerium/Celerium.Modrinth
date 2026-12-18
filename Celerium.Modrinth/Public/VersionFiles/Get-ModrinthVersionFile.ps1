function Get-ModrinthVersionFile {
<#
    .SYNOPSIS
        Gets a Modrinth version from the hash of one of its files

    .DESCRIPTION
        The Get-ModrinthVersionFile cmdlet gets the version that contains a file with the
        defined hash

        A token is not required, but it is sent when it is set so that
        private & draft versions that the token can access are returned

    .PARAMETER Hash
        The hash of the file, considering its byte content, & encoded in hexadecimal

    .PARAMETER Algorithm
        The algorithm of the hash

        The algorithm is always sent, the default is sha1

        Allowed values:
        'sha1', 'sha512'

    .PARAMETER Multiple
        Whether to return multiple results when looking for this hash

    .EXAMPLE
        Get-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8'

        Returns the version that contains the file with the sha1 hash 619e250c133106bacc3e3b560839bd4b324dfda8

    .EXAMPLE
        (Get-FileHash -Path .\MyMod.jar -Algorithm SHA512).Hash.ToLower() | Get-ModrinthVersionFile -Algorithm sha512 -Multiple $true

        Returns all of the versions that contain the file MyMod.jar

    .NOTES
        Endpoint : GET /v2/version_file/{hash}

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Get-ModrinthVersionFile.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthVersionFile')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Hash,

        [Parameter(Mandatory = $false)]
        [ValidateSet('sha1', 'sha512')]
        [string]$Algorithm = 'sha1',

        [Parameter(Mandatory = $false)]
        [bool]$Multiple
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Multiple'
        $QueryParameter['algorithm'] = $Algorithm

        Invoke-ModrinthRequest -Method GET -ResourceUri "/version_file/$([System.Uri]::EscapeDataString($Hash))" -QueryParameter $QueryParameter

    }

}
