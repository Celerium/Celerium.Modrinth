function New-ModrinthVersionFileUpdate {
<#
    .SYNOPSIS
        Gets the latest Modrinth version of one or more projects from file hashes

    .DESCRIPTION
        The New-ModrinthVersionFileUpdate cmdlet gets the latest version of the project of a file,
        or of the projects of multiple files, that matches the defined loaders & game versions

        This is a read-only lookup that is sent as a POST request, nothing is created or modified

        A token is not required, but it is sent when it is set so that
        private & draft versions that the token can access are returned

    .PARAMETER Hash
        The hash of the file, considering its byte content, & encoded in hexadecimal

    .PARAMETER Hashes
        The hashes of the files

        The results are returned as an object with a property for each hash that was found

    .PARAMETER Algorithm
        The algorithm of the hash(es)

        The algorithm is always sent, the default is sha1

        Allowed values:
        'sha1', 'sha512'

    .PARAMETER Loaders
        The loaders that the latest version must support, such as fabric

    .PARAMETER GameVersions
        The game versions that the latest version must support, such as 1.20.1

    .PARAMETER VersionTypes
        The release channels that the latest version can have

        Allowed values:
        'release', 'beta', 'alpha'

    .EXAMPLE
        New-ModrinthVersionFileUpdate -Hash '619e250c133106bacc3e3b560839bd4b324dfda8' -Loaders 'fabric' -GameVersions '1.20.1'

        Returns the latest Fabric version for Minecraft 1.20.1 of the project of the file

    .EXAMPLE
        $Hashes = (Get-ChildItem -Path .\mods -Filter *.jar | Get-FileHash -Algorithm SHA512).Hash.ToLower()
        New-ModrinthVersionFileUpdate -Hashes $Hashes -Algorithm sha512 -Loaders 'fabric', 'quilt' -GameVersions '1.20.1' -VersionTypes release

        Returns the latest Fabric or Quilt release for Minecraft 1.20.1 of the projects of all of the jar files in the mods folder

    .NOTES
        Endpoint : POST /v2/version_file/{hash}/update
        Endpoint : POST /v2/version_files/update

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileUpdate.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByHash', SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [Alias('New-LabrinthVersionFileUpdate')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ByHash')]
        [ValidateNotNullOrEmpty()]
        [string]$Hash,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Hashes,

        [Parameter(Mandatory = $false)]
        [ValidateSet('sha1', 'sha512')]
        [string]$Algorithm = 'sha1',

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Loaders,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $false)]
        [ValidateSet('release', 'beta', 'alpha')]
        [string[]]$VersionTypes
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Loaders', 'GameVersions', 'VersionTypes'

        switch ($PSCmdlet.ParameterSetName) {
            'ByHash' {
                if ($PSCmdlet.ShouldProcess("File [ $Hash ]", 'Get the latest version')) {
                    Invoke-ModrinthRequest -Method POST -ResourceUri "/version_file/$([System.Uri]::EscapeDataString($Hash))/update" -QueryParameter @{ algorithm = $Algorithm } -Body $RequestBody
                }
            }
            'Multiple' {
                $RequestBody['hashes']      = $Hashes
                $RequestBody['algorithm']   = $Algorithm
                if ($PSCmdlet.ShouldProcess("Files [ $($Hashes.Count) ]", 'Get the latest versions')) {
                    Invoke-ModrinthRequest -Method POST -ResourceUri '/version_files/update' -Body $RequestBody
                }
            }
        }

    }

}
