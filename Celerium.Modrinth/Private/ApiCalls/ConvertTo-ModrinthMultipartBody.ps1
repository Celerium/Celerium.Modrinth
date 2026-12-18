function ConvertTo-ModrinthMultipartBody {
<#
    .SYNOPSIS
        Creates a multipart/form-data request body

    .DESCRIPTION
        The ConvertTo-ModrinthMultipartBody cmdlet creates a multipart/form-data request body
        that contains a JSON "data" part & one binary part for each file

        The Modrinth API uses multipart requests to create projects & versions and to add files
        to a version. The name of each file part must match the names that are listed in the
        JSON data, such as the file_parts property of a new version

        The body is created in memory as a byte array so that the same code works on
        Windows PowerShell 5.1 & PowerShell 7+. Files are read when the body is created,
        so the size of a request is limited by the available memory

        This is an internal helper function that is used by the public functions. No API request is made

    .PARAMETER Data
        The object that is sent as the JSON "data" part

    .PARAMETER File
        One or more hashtables that describe a file part

        Each hashtable must have a Name (the part name) & a Path (the path of the file)
        and can have a ContentType. When no ContentType is defined, it is based on the file extension

    .EXAMPLE
        ConvertTo-ModrinthMultipartBody -Data @{ file_parts = @('file0') } -File @{ Name = 'file0'; Path = '.\MyMod.jar' }

        Returns an object with the Body (byte array) & ContentType (multipart/form-data with the boundary)

    .NOTES
        Endpoint : N/A (internal helper, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthMultipartBody.html
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    [Alias('ConvertTo-LabrinthMultipartBody')]
    param (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [object]$Data,

        [Parameter(Mandatory = $false)]
        [hashtable[]]$File = @()
    )

    begin {

        $ContentTypes = @{
            '.jar'      = 'application/java-archive'
            '.zip'      = 'application/zip'
            '.mrpack'   = 'application/x-modrinth-modpack+zip'
            '.json'     = 'application/json'
            '.png'      = 'image/png'
            '.jpg'      = 'image/jpeg'
            '.jpeg'     = 'image/jpeg'
            '.bmp'      = 'image/bmp'
            '.gif'      = 'image/gif'
            '.webp'     = 'image/webp'
            '.svg'      = 'image/svg+xml'
            '.svgz'     = 'image/svg+xml'
            '.rgb'      = 'image/x-rgb'
        }

        $JsonDepth = if ($ModrinthModuleJSONConversionDepth) { [int]$ModrinthModuleJSONConversionDepth } else { 100 }
        $Utf8NoBom = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false

    }

    process {
        $Boundary   = '----CeleriumModrinth' + [guid]::NewGuid().ToString('N')
        $Stream     = New-Object -TypeName System.IO.MemoryStream

        try {

            $WriteText = {
                param ([string]$Text)
                $Bytes = $Utf8NoBom.GetBytes($Text)
                $Stream.Write($Bytes, 0, $Bytes.Length)
            }

            $Json = if ($Data -is [string]) { $Data } else { ConvertTo-Json -InputObject $Data -Depth $JsonDepth -Compress }

            & $WriteText "--$Boundary`r`n"
            & $WriteText "Content-Disposition: form-data; name=`"data`"`r`n"
            & $WriteText "Content-Type: application/json`r`n`r`n"
            & $WriteText $Json
            & $WriteText "`r`n"

            foreach ($Part in $File) {

                if (-not $Part.Name) { throw 'Every file part requires a Name' }

                $FilePath = (Resolve-Path -LiteralPath $Part.Path -ErrorAction Stop).ProviderPath
                if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) { throw "The file [ $($Part.Path) ] was not found" }

                $FileName       = [System.IO.Path]::GetFileName($FilePath)
                $Extension      = [System.IO.Path]::GetExtension($FilePath).ToLowerInvariant()
                $PartType       = if ($Part.ContentType) { $Part.ContentType } elseif ($ContentTypes.ContainsKey($Extension)) { $ContentTypes[$Extension] } else { 'application/octet-stream' }
                $SafeFileName   = $FileName -replace '["\r\n]', '_'

                & $WriteText "--$Boundary`r`n"
                & $WriteText "Content-Disposition: form-data; name=`"$($Part.Name)`"; filename=`"$SafeFileName`"`r`n"
                & $WriteText "Content-Type: $PartType`r`n`r`n"

                $FileStream = [System.IO.File]::OpenRead($FilePath)
                try     { $FileStream.CopyTo($Stream) }
                finally { $FileStream.Dispose() }

                & $WriteText "`r`n"

            }

            & $WriteText "--$Boundary--`r`n"

            [PSCustomObject]@{
                Body        = $Stream.ToArray()
                ContentType = "multipart/form-data; boundary=$Boundary"
            }

        }
        finally {
            $Stream.Dispose()
        }

    }

}
