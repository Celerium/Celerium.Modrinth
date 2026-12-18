function New-ModrinthVersionFile {
<#
    .SYNOPSIS
        Adds files to a Modrinth version

    .DESCRIPTION
        The New-ModrinthVersionFile cmdlet uploads one or more files to an existing version

        The request is a multipart request with a JSON data part & one part for each file.
        The part names (file0, file1, ...) are created automatically

        The API accepts .mrpack & .jar files

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Id
        The ID of the version

    .PARAMETER FilePath
        The paths of the files to upload

    .PARAMETER FileTypes
        A hashtable that maps the file name of an uploaded file to its file type, such as
        @{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }

        Allowed file types:
        'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature'

    .EXAMPLE
        New-ModrinthVersionFile -Id 'IIJJKKLL' -FilePath .\MyMod-1.0.0-sources.jar -FileTypes @{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }

        Uploads a sources jar to the version IIJJKKLL after asking for confirmation

    .EXAMPLE
        New-ModrinthVersionFile -Id 'IIJJKKLL' -FilePath .\MyMod-1.0.0-dev.jar, .\MyMod-1.0.0-javadoc.jar -Confirm:$false

        Uploads two files to the version IIJJKKLL without asking for confirmation

    .NOTES
        Endpoint : POST /v2/version/{id}/file
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionFile.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthVersionFile')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$FilePath,

        [Parameter(Mandatory = $false)]
        [hashtable]$FileTypes
    )

    process {

        $Files = for ($Index = 0; $Index -lt $FilePath.Count; $Index++) {
            @{ Name = "file$Index"; Path = $FilePath[$Index]; FileName = [System.IO.Path]::GetFileName($FilePath[$Index]) }
        }
        $Files = @($Files)

        $Data = @{}

        if ($FileTypes) {
            $FileTypeMap = @{}
            foreach ($Key in $FileTypes.Keys) {
                $KeyName    = [System.IO.Path]::GetFileName([string]$Key)
                $Part       = $Files | Where-Object { $_.FileName -eq $KeyName } | Select-Object -First 1
                if (-not $Part) { throw "The file type key [ $Key ] is not one of the -FilePath files" }
                $FileTypeMap[$Part.Name] = $FileTypes[$Key]
            }
            $Data['file_types'] = $FileTypeMap
        }

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", "Add [ $($Files.Count) ] file(s)")) {

            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File @($Files | ForEach-Object { @{ Name = $_.Name; Path = $_.Path } })

            Invoke-ModrinthRequest -Method POST -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))/file" -RawBody $Multipart.Body -ContentType $Multipart.ContentType -Authentication Required

        }

    }

}
