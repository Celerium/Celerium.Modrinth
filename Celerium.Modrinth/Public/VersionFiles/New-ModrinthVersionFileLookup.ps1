function New-ModrinthVersionFileLookup {
<#
    .SYNOPSIS
        Gets Modrinth versions from the hashes of their files

    .DESCRIPTION
        The New-ModrinthVersionFileLookup cmdlet gets the versions that contain the files with
        the defined hashes with a single request

        The results are returned as an object with a property for each hash that was found

        This is a read-only lookup that is sent as a POST request, nothing is created or modified

        A token is not required, but it is sent when it is set so that
        private & draft versions that the token can access are returned

    .PARAMETER Hashes
        The hashes of the files, considering their byte content, & encoded in hexadecimal

    .PARAMETER Algorithm
        The algorithm of the hashes

        The algorithm is always sent, the default is sha1

        Allowed values:
        'sha1', 'sha512'

    .EXAMPLE
        New-ModrinthVersionFileLookup -Hashes '619e250c133106bacc3e3b560839bd4b324dfda8', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'

        Returns the versions that contain the files with the sha1 hashes

    .EXAMPLE
        $Hashes = (Get-ChildItem -Path .\mods -Filter *.jar | Get-FileHash -Algorithm SHA512).Hash.ToLower()
        New-ModrinthVersionFileLookup -Hashes $Hashes -Algorithm sha512

        Returns the versions of all of the jar files in the mods folder

    .NOTES
        Endpoint : POST /v2/version_files

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileLookup.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [Alias('New-LabrinthVersionFileLookup')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Hashes,

        [Parameter(Mandatory = $false)]
        [ValidateSet('sha1', 'sha512')]
        [string]$Algorithm = 'sha1'
    )

    process {

        $RequestBody = @{
            hashes      = $Hashes
            algorithm   = $Algorithm
        }

        if ($PSCmdlet.ShouldProcess("Files [ $($Hashes.Count) ]", 'Get the versions')) {
            Invoke-ModrinthRequest -Method POST -ResourceUri '/version_files' -Body $RequestBody
        }

    }

}
