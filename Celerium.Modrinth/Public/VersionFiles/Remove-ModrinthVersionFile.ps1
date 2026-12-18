function Remove-ModrinthVersionFile {
<#
    .SYNOPSIS
        Deletes a file of a Modrinth version by its hash

    .DESCRIPTION
        The Remove-ModrinthVersionFile cmdlet deletes the file with the defined hash from its version

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Hash
        The hash of the file, considering its byte content, & encoded in hexadecimal

    .PARAMETER Algorithm
        The algorithm of the hash

        The algorithm is always sent, the default is sha1

        Allowed values:
        'sha1', 'sha512'

    .PARAMETER VersionId
        The ID of the version to delete the file from, if multiple files with the same hash exist

    .EXAMPLE
        Remove-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8'

        Deletes the file with the sha1 hash 619e250c133106bacc3e3b560839bd4b324dfda8 after asking for confirmation

    .EXAMPLE
        Remove-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8' -VersionId 'IIJJKKLL' -Confirm:$false

        Deletes the file from the version IIJJKKLL without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/version_file/{hash}
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Remove-ModrinthVersionFile.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthVersionFile')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Hash,

        [Parameter(Mandatory = $false)]
        [ValidateSet('sha1', 'sha512')]
        [string]$Algorithm = 'sha1',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$VersionId
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'VersionId'
        $QueryParameter['algorithm'] = $Algorithm

        if ($PSCmdlet.ShouldProcess("File [ $Hash ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/version_file/$([System.Uri]::EscapeDataString($Hash))" -QueryParameter $QueryParameter -Authentication Required
        }

    }

}
