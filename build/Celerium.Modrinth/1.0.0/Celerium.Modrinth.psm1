#Region '.\Private\ApiCalls\ConvertTo-ModrinthApiParameter.ps1' -1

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
#EndRegion '.\Private\ApiCalls\ConvertTo-ModrinthApiParameter.ps1' 93
#Region '.\Private\ApiCalls\ConvertTo-ModrinthMultipartBody.ps1' -1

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
#EndRegion '.\Private\ApiCalls\ConvertTo-ModrinthMultipartBody.ps1' 135
#Region '.\Private\ApiCalls\ConvertTo-ModrinthQueryString.ps1' -1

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
#EndRegion '.\Private\ApiCalls\ConvertTo-ModrinthQueryString.ps1' 97
#Region '.\Private\ApiCalls\Get-ModrinthImageFile.ps1' -1

function Get-ModrinthImageFile {
<#
    .SYNOPSIS
        Reads an image file that is uploaded to the Modrinth API

    .DESCRIPTION
        The Get-ModrinthImageFile cmdlet reads an image file & returns its bytes, its
        extension (the ext query parameter of the image endpoints), & its content type

        The extension must be one of the image extensions that the Modrinth API supports:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, & rgb

        This is an internal helper function that is used by the icon & gallery functions.
        No API request is made

    .PARAMETER Path
        The path of the image file

    .EXAMPLE
        Get-ModrinthImageFile -Path .\icon.png

        Returns the bytes of icon.png with the extension png & the content type image/png

    .NOTES
        Endpoint : N/A (internal helper, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthImageFile.html
#>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    [Alias('Get-LabrinthImageFile')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    process {

        # The content types are the request body types of the image endpoints in the OpenAPI spec
        $ContentTypes = @{
            png     = 'image/png'
            jpg     = 'image/jpeg'
            jpeg    = 'image/jpeg'
            bmp     = 'image/bmp'
            gif     = 'image/gif'
            webp    = 'image/webp'
            svg     = 'image/svg'
            svgz    = 'image/svgz'
            rgb     = 'image/rgb'
        }

        $FilePath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).ProviderPath
        if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) { throw "The image file [ $Path ] was not found" }

        $Extension = [System.IO.Path]::GetExtension($FilePath).TrimStart('.').ToLowerInvariant()
        if (-not $ContentTypes.ContainsKey($Extension)) {
            throw "The image file [ $Path ] has an unsupported extension [ $Extension ], supported extensions: $(($ContentTypes.Keys | Sort-Object) -join ', ')"
        }

        [PSCustomObject]@{
            Bytes       = [System.IO.File]::ReadAllBytes($FilePath)
            Extension   = $Extension
            ContentType = $ContentTypes[$Extension]
        }

    }

}
#EndRegion '.\Private\ApiCalls\Get-ModrinthImageFile.ps1' 72
#Region '.\Private\ApiCalls\Invoke-ModrinthRequest.ps1' -1

function Invoke-ModrinthRequest {
<#
    .SYNOPSIS
        Makes an API request to the Modrinth API

    .DESCRIPTION
        The Invoke-ModrinthRequest cmdlet invokes an API request to the Modrinth (Labrinth) API

        This is an internal function that is used by all public functions, it can also be used
        to call an endpoint directly

        - The base URI is defined by Add-ModrinthBaseURI (default: https://api.modrinth.com/v2)
        - The token defined by Add-ModrinthAPIKey is sent in the Authorization header. Most read
          requests do not require a token, it is only sent when it is set or when it is required
        - The uniquely identifying User-Agent header that the Modrinth API requires is always sent
        - Query parameter arrays are sent as JSON arrays, such as ids=["AABBCCDD","EEFFGGHH"]
        - Rate limits (HTTP 429) are retried after the number of seconds in the X-Ratelimit-Reset header
        - GET requests are also retried after network errors & HTTP 502, 503, & 504 responses.
          Other requests are never sent twice because they could be applied twice
        - API errors ({ "error": "...", "description": "..." }) are returned as terminating errors

        The token & any request body marked as sensitive are masked in the
        Invoke_ModrinthRequest_Parameters debug variable

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceUri
        Defines the resource uri (url) path to use when creating the API call, such as /project/AABBCCDD

        The path is appended to the base URI defined by Add-ModrinthBaseURI

    .PARAMETER QueryParameter
        Hashtable of query string parameters that are appended to the resource uri

        The keys must be the API parameter names, see ConvertTo-ModrinthQueryString

    .PARAMETER Body
        Object that is sent as the JSON request body

        A string is sent as is & must already be JSON

    .PARAMETER RawBody
        Byte array that is sent as the request body as is, such as an image file or a multipart body

        Requires -ContentType

    .PARAMETER FormBody
        Hashtable that is sent as an application/x-www-form-urlencoded request body

    .PARAMETER ContentType
        The content type of -RawBody

    .PARAMETER Headers
        Hashtable of additional request headers

        The Authorization header can only be defined here when -Authentication is None,
        the User-Agent header cannot be changed

    .PARAMETER Authentication
        Defines when the token defined by Add-ModrinthAPIKey is sent

        Allowed values:
        'Optional', 'Required', 'None'

        Optional    - The token is sent when it is set (default)
        Required    - The token is sent & an error is thrown when it is not set
        None        - The token is never sent

    .PARAMETER Unversioned
        Sends the request to the root of the API host instead of the versioned base URI,
        for example https://api.modrinth.com instead of https://api.modrinth.com/v2

        Used by endpoints that are not part of a versioned API, such as /updates & /_internal/oauth/token

    .PARAMETER AllResults
        Returns all results of an offset based paged endpoint (offset, limit, & total_hits), such as /search

        The results (hits) of each page are written to the pipeline as soon as the page is received
        so the paging stops when a downstream command, such as Select-Object -First, stops the pipeline

    .PARAMETER SensitiveBody
        Masks the request body in the Invoke_ModrinthRequest_Parameters debug variable

    .EXAMPLE
        Invoke-ModrinthRequest -ResourceUri '/project/sodium'

        Returns the project with the slug sodium

    .EXAMPLE
        Invoke-ModrinthRequest -ResourceUri '/search' -QueryParameter @{ query = 'sodium'; limit = 100 } -AllResults

        Returns every search result by requesting every page of the results

    .EXAMPLE
        Invoke-ModrinthRequest -Method PATCH -ResourceUri '/project/AABBCCDD' -Body @{ title = 'My project' } -Authentication Required

        Sends a write request with a JSON body

    .NOTES
        Endpoint : N/A (sends a request to any endpoint)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Invoke-ModrinthRequest.html
#>

    [CmdletBinding(DefaultParameterSetName = 'NoBody')]
    [Alias('Invoke-LabrinthRequest')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceUri,

        [Parameter(Mandatory = $false)]
        [hashtable]$QueryParameter,

        [Parameter(Mandatory = $true, ParameterSetName = 'JsonBody')]
        [AllowNull()]
        [object]$Body,

        [Parameter(Mandatory = $true, ParameterSetName = 'RawBody')]
        [byte[]]$RawBody,

        [Parameter(Mandatory = $true, ParameterSetName = 'FormBody')]
        [hashtable]$FormBody,

        [Parameter(Mandatory = $true, ParameterSetName = 'RawBody')]
        [ValidateNotNullOrEmpty()]
        [string]$ContentType,

        [Parameter(Mandatory = $false)]
        [hashtable]$Headers,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Optional', 'Required', 'None')]
        [string]$Authentication = 'Optional',

        [Parameter(Mandatory = $false)]
        [switch]$Unversioned,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$SensitiveBody
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

        function Get-ResponseHeader {
            # Windows PowerShell & PowerShell 7+ expose response headers as different types
            param ($HeaderCollection, [string]$Name)

            if ($null -eq $HeaderCollection) { return $null }

            try {
                if ($HeaderCollection.GetType().FullName -like 'System.Net.Http.Headers.*') {
                    $Values = $null
                    if ($HeaderCollection.TryGetValues($Name, [ref]$Values)) { return [string](@($Values)[0]) }
                    return $null
                }
                $Value = $HeaderCollection[$Name]
                if ($null -eq $Value) { return $null }
                return [string](@($Value)[0])
            }
            catch { return $null }
        }

        function ConvertTo-WaitSeconds {
            param ([string]$Value, [int]$Default)

            $Seconds = 0
            if ($Value -and [int]::TryParse($Value, [ref]$Seconds) -and $Seconds -ge 0) { return [Math]::Min([Math]::Max($Seconds, 1), 60) }
            return $Default
        }

    }

    process {

        $BaseUri = Get-ModrinthBaseURI -WarningAction SilentlyContinue
        if (-not $BaseUri) { throw 'No base URI found, please run Add-ModrinthBaseURI to continue' }

        # The API host root, such as https://api.modrinth.com for https://api.modrinth.com/v2
        if ($Unversioned) { $BaseUri = $BaseUri -replace '/v\d+$', '' }

        $RequestHeaders = @{}
        if ($Headers) {
            foreach ($Key in @($Headers.Keys)) {
                if ($Key -eq 'User-Agent') { continue }
                if ($Key -eq 'Authorization' -and $Authentication -ne 'None') { continue }
                $RequestHeaders[$Key] = $Headers[$Key]
            }
        }

        if ($Authentication -ne 'None') {
            $ApiKey = Get-ModrinthAPIKey -AsPlainText -WarningAction SilentlyContinue
            if ($ApiKey) { $RequestHeaders['Authorization'] = $ApiKey }
            elseif ($Authentication -eq 'Required') {
                throw "The [ $Method $ResourceUri ] endpoint requires a token, please run Add-ModrinthAPIKey to continue"
            }
            $ApiKey = $null
        }

        $UserAgent = if ($ModrinthModuleUserAgent) { $ModrinthModuleUserAgent } else { 'Celerium.Modrinth (+https://github.com/Celerium/Celerium.Modrinth)' }

        $JsonDepth  = if ($ModrinthModuleJSONConversionDepth) { [int]$ModrinthModuleJSONConversionDepth } else { 100 }
        $Utf8NoBom  = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false

        $BodyBytes      = $null
        $BodyText       = $null
        $BodyType       = $null

        switch ($PSCmdlet.ParameterSetName) {
            'JsonBody' {
                $BodyText   = if ($Body -is [string]) { $Body } else { ConvertTo-Json -InputObject $Body -Depth $JsonDepth -Compress }
                $BodyBytes  = $Utf8NoBom.GetBytes($BodyText)
                $BodyType   = 'application/json; charset=utf-8'
            }
            'FormBody' {
                $BodyText   = (@($FormBody.Keys | Sort-Object | ForEach-Object {
                                    [System.Uri]::EscapeDataString([string]$_) + '=' + [System.Uri]::EscapeDataString([string]$FormBody[$_])
                                }) -join '&')
                $BodyBytes  = $Utf8NoBom.GetBytes($BodyText)
                $BodyType   = 'application/x-www-form-urlencoded'
            }
            'RawBody' {
                $BodyBytes  = $RawBody
                $BodyText   = "<$($RawBody.Length) bytes>"
                $BodyType   = $ContentType
            }
        }

        $ResourceUri    = '/' + $ResourceUri.TrimStart('/')
        $IsGet          = $Method -eq 'GET'

        $Query = @{}
        if ($QueryParameter) {
            foreach ($Key in @($QueryParameter.Keys)) { $Query[$Key] = $QueryParameter[$Key] }
        }

        if ($AllResults) {
            if (-not $Query.ContainsKey('limit') -or -not $Query['limit']) { $Query['limit'] = 100 }
            if (-not $Query.ContainsKey('offset') -or $null -eq $Query['offset']) { $Query['offset'] = 0 }
        }

        $ReceivedCount = 0

        do {

            $MorePages      = $false
            $QueryString    = ConvertTo-ModrinthQueryString -QueryParameter $Query
            $TargetUri      = $BaseUri + $ResourceUri
            if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

            $InvokeParams = @{
                Method          = $Method
                Uri             = $TargetUri
                Headers         = $RequestHeaders
                UserAgent       = $UserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            if ($null -ne $BodyBytes) {
                $InvokeParams.Body          = $BodyBytes
                $InvokeParams.ContentType   = $BodyType
            }

            # The token & sensitive bodies are masked so that the debug variable never contains a secret
            $DebugHeaders = @{}
            foreach ($Key in $RequestHeaders.Keys) { $DebugHeaders[$Key] = if ($Key -eq 'Authorization') { '*******' } else { $RequestHeaders[$Key] } }
            $DebugParams = @{}
            foreach ($Key in $InvokeParams.Keys) { $DebugParams[$Key] = $InvokeParams[$Key] }
            $DebugParams.Headers = $DebugHeaders
            if ($null -ne $BodyBytes) { $DebugParams.Body = if ($SensitiveBody) { '*******' } else { $BodyText } }
            Set-Variable -Name 'Invoke_ModrinthRequest_Parameters' -Value $DebugParams -Scope Global -Force -Confirm:$false -WhatIf:$false

            Write-Verbose "[ $FunctionName ] - $Method $TargetUri"

            $RetryCount     = 0
            $RetryMax       = 3
            $WebResponse    = $null

            while ($null -eq $WebResponse) {

                try {
                    $WebResponse = Invoke-WebRequest @InvokeParams
                }
                catch {

                    $ErrorRecord        = $_

                    # On PowerShell 7+ the exception keeps the request message with its Authorization header, so the
                    # original error is removed from $Error & is never used as an inner exception
                    $ErrorList = Get-Variable -Name 'Error' -Scope Global -ValueOnly
                    foreach ($Item in @($ErrorList)) {
                        if (($Item -is [System.Management.Automation.ErrorRecord] -and [object]::ReferenceEquals($Item.Exception, $ErrorRecord.Exception)) -or [object]::ReferenceEquals($Item, $ErrorRecord)) { $ErrorList.Remove($Item) }
                    }

                    $StatusCode         = $null
                    $ResponseHeaders    = $null

                    if ($ErrorRecord.Exception.PSObject.Properties['Response'] -and $ErrorRecord.Exception.Response) {
                        try { $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode } catch { $StatusCode = $null }
                        try { $ResponseHeaders = $ErrorRecord.Exception.Response.Headers } catch { $ResponseHeaders = $null }
                    }

                    $Detail = $ErrorRecord.Exception.Message
                    $ErrorBody = if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message) { $ErrorRecord.ErrorDetails.Message } else { $null }

                    # Windows PowerShell does not always add the response body to ErrorDetails
                    if (-not $ErrorBody -and $ErrorRecord.Exception.Response -and $ErrorRecord.Exception.Response.PSObject.Methods['GetResponseStream']) {
                        try {
                            $Reader     = New-Object -TypeName System.IO.StreamReader -ArgumentList $ErrorRecord.Exception.Response.GetResponseStream(), $Utf8NoBom
                            $ErrorBody  = $Reader.ReadToEnd()
                            $Reader.Dispose()
                        }
                        catch { Write-Verbose "[ $FunctionName ] - The error response could not be read" }
                    }

                    if ($ErrorBody) {
                        $Detail = $ErrorBody
                        try {
                            $ApiError = ConvertFrom-Json -InputObject $ErrorBody -ErrorAction Stop
                            $Parts = @($ApiError.error, $ApiError.description) | Where-Object { $_ }
                            if ($Parts) { $Detail = $Parts -join ' - ' }
                        }
                        catch { Write-Verbose "[ $FunctionName ] - The error response is not JSON" }
                    }

                    # A rate limited request was not processed, so it can be sent again. Other errors are only
                    # retried for GET requests & only when the server or the network failed
                    $IsNetworkError = $false
                    $Inner = $ErrorRecord.Exception
                    while ($Inner) {
                        if ($Inner.GetType().FullName -in 'System.Net.WebException', 'System.Net.Http.HttpRequestException', 'System.Threading.Tasks.TaskCanceledException', 'System.IO.IOException', 'System.Net.Sockets.SocketException') { $IsNetworkError = $true; break }
                        $Inner = $Inner.InnerException
                    }

                    $Retryable = ($StatusCode -eq 429) -or ($IsGet -and (($null -eq $StatusCode -and $IsNetworkError) -or ($StatusCode -in 500, 502, 503, 504)))

                    $RetryCount++
                    if (-not $Retryable -or $RetryCount -gt $RetryMax) {

                        $Reason = switch ($StatusCode) {
                            400     { 'Bad request' }
                            401     { 'Unauthorized, verify the token & its scopes' }
                            403     { 'Forbidden' }
                            404     { 'Not found, or no authorization to access the item' }
                            429     { 'Rate limited' }
                            $null   { 'No response' }
                            default { 'Request failed' }
                        }

                        $Message = "$FunctionName : [ $StatusCode ] $Reason - $Detail - [ $Method $ResourceUri ]"
                        if ($RetryCount -gt $RetryMax) { $Message = "$FunctionName : Maximum retry attempts reached [ $RetryMax ] - [ $StatusCode ] $Detail - [ $Method $ResourceUri ]" }

                        $Exception = New-Object -TypeName System.InvalidOperationException -ArgumentList $Message
                        $Exception.Data['StatusCode']   = $StatusCode
                        $Exception.Data['Method']       = $Method
                        $Exception.Data['ResourceUri']  = $ResourceUri

                        $Category = switch ($StatusCode) {
                            400     { [System.Management.Automation.ErrorCategory]::InvalidArgument }
                            401     { [System.Management.Automation.ErrorCategory]::AuthenticationError }
                            403     { [System.Management.Automation.ErrorCategory]::PermissionDenied }
                            404     { [System.Management.Automation.ErrorCategory]::ObjectNotFound }
                            429     { [System.Management.Automation.ErrorCategory]::LimitsExceeded }
                            default { [System.Management.Automation.ErrorCategory]::ConnectionError }
                        }

                        $PSCmdlet.ThrowTerminatingError( (New-Object -TypeName System.Management.Automation.ErrorRecord -ArgumentList $Exception, "ModrinthApi.$StatusCode", $Category, $TargetUri) )

                    }

                    $WaitTime = if ($StatusCode -eq 429) {
                                    ConvertTo-WaitSeconds -Value (Get-ResponseHeader -HeaderCollection $ResponseHeaders -Name 'X-Ratelimit-Reset') -Default 60
                                }
                                else { [Math]::Min([Math]::Pow(2, $RetryCount), 30) }

                    Write-Warning "$FunctionName : [ $StatusCode ] Retrying [ $Method $ResourceUri ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                    Start-Sleep -Seconds $WaitTime

                }

            }

            # The response is decoded as UTF-8 because Windows PowerShell decodes a response without a charset as ISO-8859-1
            $Content = ''
            if ($WebResponse.RawContentStream) { $Content = $Utf8NoBom.GetString($WebResponse.RawContentStream.ToArray()) }
            elseif ($WebResponse.Content -is [byte[]]) { $Content = $Utf8NoBom.GetString($WebResponse.Content) }
            elseif ($WebResponse.Content) { $Content = [string]$WebResponse.Content }
            $Content = $Content.TrimStart([char]0xFEFF)

            $Response = $null
            if ($Content.Trim()) {
                $ResponseType = Get-ResponseHeader -HeaderCollection $WebResponse.Headers -Name 'Content-Type'
                if ($ResponseType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') { $Response = ConvertFrom-Json -InputObject $Content }
                else { $Response = $Content }
            }

            # Waits for the rate limit window to reset instead of sending a request that is rejected
            $Remaining = Get-ResponseHeader -HeaderCollection $WebResponse.Headers -Name 'X-Ratelimit-Remaining'
            if ($Remaining -eq '0') {
                $WaitTime = ConvertTo-WaitSeconds -Value (Get-ResponseHeader -HeaderCollection $WebResponse.Headers -Name 'X-Ratelimit-Reset') -Default 60
                Write-Warning "$FunctionName : The rate limit was reached, waiting [ $WaitTime ] seconds"
                Start-Sleep -Seconds $WaitTime
            }

            if ($AllResults -and $Response -and $Response.PSObject.Properties['hits']) {

                $Hits = @($Response.hits | Where-Object { $null -ne $_ })
                foreach ($Hit in $Hits) { $Hit }

                $ReceivedCount += $Hits.Count
                $Total = if ($Response.PSObject.Properties['total_hits']) { [int64]$Response.total_hits } else { 0 }
                Write-Verbose "[ $FunctionName ] - Received [ $ReceivedCount ] of [ $Total ] results"

                # Stops on an empty page so that a wrong total never causes an endless loop
                $NextOffset = [int64]$Query['offset'] + $Hits.Count
                if ($Hits.Count -gt 0 -and $NextOffset -lt $Total) {
                    $Query['offset']    = $NextOffset
                    $MorePages          = $true
                }

            }
            elseif ($null -ne $Response) {
                $Response
            }

        } while ($MorePages)

    }

}
#EndRegion '.\Private\ApiCalls\Invoke-ModrinthRequest.ps1' 446
#Region '.\Private\ApiKeys\Add-ModrinthAPIKey.ps1' -1

function Add-ModrinthAPIKey {
<#
    .SYNOPSIS
        Sets the token used to authenticate API calls

    .DESCRIPTION
        The Add-ModrinthAPIKey cmdlet sets the token which is used to authenticate
        API calls made to the Modrinth API

        The token can be a personal access token (PAT) or an OAuth access token. It is
        stored in memory as a SecureString & sent in the Authorization header of a request

        Personal access tokens are created in Modrinth
            Settings > Personal access tokens (https://modrinth.com/settings/pats)

        Most read requests do not require a token. Give the token only the scopes you need

    .PARAMETER ApiKey
        Defines your token as plain text

        If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
        you to enter the token which will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the token

    .EXAMPLE
        Add-ModrinthAPIKey

        Prompts to enter in the token which will be stored as a SecureString

    .EXAMPLE
        Add-ModrinthAPIKey -ApiKeySecureString (Read-Host -Prompt 'Modrinth token' -AsSecureString)

        Stores a SecureString object as the token

    .EXAMPLE
        $env:MODRINTH_API_KEY | Add-ModrinthAPIKey

        The token is passed in from the pipeline, here from an environment variable

    .NOTES
        Endpoint : N/A (stores the token in memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-ModrinthAPIKey', 'Add-LabrinthAPIKey', 'Set-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText' {
                if ($ApiKey) {
                    $SecureString = New-Object -TypeName System.Security.SecureString
                    foreach ($Character in $ApiKey.Trim().ToCharArray()) { $SecureString.AppendChar($Character) }
                    $SecureString.MakeReadOnly()
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your Modrinth token' -AsSecureString
                }
            }

            'AsSecureString' { $SecureString = $ApiKeySecureString }

        }

        $ApiKey = $null
        Set-Variable -Name 'ModrinthModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

}
#EndRegion '.\Private\ApiKeys\Add-ModrinthAPIKey.ps1' 86
#Region '.\Private\ApiKeys\Get-ModrinthAPIKey.ps1' -1

function Get-ModrinthAPIKey {
<#
    .SYNOPSIS
        Gets the Modrinth token

    .DESCRIPTION
        The Get-ModrinthAPIKey cmdlet gets the Modrinth token that was defined
        by Add-ModrinthAPIKey

        By default the token is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the token in plain text

        Avoid writing the plain text token to the console, logs, or transcripts

    .EXAMPLE
        Get-ModrinthAPIKey

        Gets the token and returns it as a SecureString

    .EXAMPLE
        $Token = Get-ModrinthAPIKey -AsPlainText

        Gets the token as plain text & stores it in a variable

    .NOTES
        Endpoint : N/A (reads the token from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthAPIKey.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    process {

        if (-not $ModrinthModuleApiKey) {
            Write-Warning 'The Modrinth token is not set. Run Add-ModrinthAPIKey to set the token'
            return
        }

        if (-not $AsPlainText) { return $ModrinthModuleApiKey }

        $Bstr = [IntPtr]::Zero
        try {
            $Bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ModrinthModuleApiKey)
            [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
        }
        finally {
            if ($Bstr -ne [IntPtr]::Zero) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }
        }

    }

}
#EndRegion '.\Private\ApiKeys\Get-ModrinthAPIKey.ps1' 62
#Region '.\Private\ApiKeys\Remove-ModrinthAPIKey.ps1' -1

function Remove-ModrinthAPIKey {
<#
    .SYNOPSIS
        Removes the Modrinth token from memory

    .DESCRIPTION
        The Remove-ModrinthAPIKey cmdlet removes the Modrinth token that was
        defined by Add-ModrinthAPIKey from memory

        The token itself is not revoked, revoke a token in the Modrinth settings

    .EXAMPLE
        Remove-ModrinthAPIKey

        Removes the Modrinth token from memory

    .NOTES
        Endpoint : N/A (removes the token from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthAPIKey.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'None')]
    [Alias('Remove-LabrinthAPIKey')]
    param ()

    process {

        if ($ModrinthModuleApiKey) {
            if ($PSCmdlet.ShouldProcess('ModrinthModuleApiKey', 'Remove variable')) {
                Remove-Variable -Name 'ModrinthModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning 'The Modrinth token is not set. Nothing to remove' }

    }

}
#EndRegion '.\Private\ApiKeys\Remove-ModrinthAPIKey.ps1' 40
#Region '.\Private\ApiKeys\Test-ModrinthAPIKey.ps1' -1

function Test-ModrinthAPIKey {
<#
    .SYNOPSIS
        Tests the Modrinth token

    .DESCRIPTION
        The Test-ModrinthAPIKey cmdlet tests the base URI & token that are defined
        by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

        The test makes a single GET request to the /user endpoint, which returns the
        user that the token belongs to & requires the USER_READ scope

        A 200 status code means the token is valid. A 401 status code means the token
        was not accepted or does not have the USER_READ scope

        The token is never part of the output

    .PARAMETER BaseUri
        Define the base URI for the Modrinth API connection

        By default the value used is the one defined by the Add-ModrinthBaseURI function

    .EXAMPLE
        Test-ModrinthAPIKey

        Tests the base URI & token that are defined by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

    .EXAMPLE
        Test-ModrinthAPIKey -BaseUri 'https://staging-api.modrinth.com/v2'

        Tests the token against the staging API

    .NOTES
        Endpoint : GET /v2/user

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Test-ModrinthAPIKey.html
#>

    [CmdletBinding()]
    [Alias('Test-LabrinthAPIKey')]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $ModrinthModuleBaseURI
    )

    process {

        $ApiKey = Get-ModrinthAPIKey -AsPlainText -WarningAction SilentlyContinue

        if (-not $BaseUri -or -not $ApiKey) {
            Write-Error 'The base URI and or token are not set. Please run the Add-ModrinthAPIKey & Add-ModrinthBaseURI cmdlets before running this function'
            return
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri, [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            Write-Error "The base URI [ $BaseUri ] is not valid, it must be an absolute https url"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + '/user'
        Write-Verbose "Testing the token against [ $TargetUri ]"

        $UserAgent = if ($ModrinthModuleUserAgent) { $ModrinthModuleUserAgent } else { 'Celerium.Modrinth (+https://github.com/Celerium/Celerium.Modrinth)' }

        $RestOutput = $null
        try {

            $Parameters = @{
                Method          = 'GET'
                Uri             = $TargetUri
                Headers         = @{ Authorization = $ApiKey }
                UserAgent       = $UserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            $RestOutput = Invoke-WebRequest @Parameters

        }
        catch {

            # On PowerShell 7+ the exception keeps the request message with its Authorization header
            $ErrorList = Get-Variable -Name 'Error' -Scope Global -ValueOnly
            foreach ($Item in @($ErrorList)) {
                if (($Item -is [System.Management.Automation.ErrorRecord] -and [object]::ReferenceEquals($Item.Exception, $_.Exception)) -or [object]::ReferenceEquals($Item, $_)) { $ErrorList.Remove($Item) }
            }

            $StatusCode = $null
            if ($_.Exception.PSObject.Properties['Response'] -and $_.Exception.Response) {
                try { $StatusCode = [int]$_.Exception.Response.StatusCode } catch { $StatusCode = $null }
            }

            [PSCustomObject]@{
                Method      = 'GET'
                StatusCode  = $StatusCode
                Valid       = $false
                Message     = $_.Exception.Message
                URI         = $TargetUri
            }

        }
        finally {
            $ApiKey     = $null
            $Parameters = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                Method      = 'GET'
                StatusCode  = [int]$RestOutput.StatusCode
                Valid       = $true
                Message     = 'The token is valid'
                URI         = $TargetUri
            }

        }

    }

}
#EndRegion '.\Private\ApiKeys\Test-ModrinthAPIKey.ps1' 125
#Region '.\Private\BaseUri\Add-ModrinthBaseURI.ps1' -1

function Add-ModrinthBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Modrinth API connection

    .DESCRIPTION
        The Add-ModrinthBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme, host, & path of the URL are kept, a trailing slash is removed

    .PARAMETER BaseUri
        Sets the base URI for the Modrinth API connection

        The URL must use https

        Default value: https://api.modrinth.com/v2

    .PARAMETER Environment
        Defines the Modrinth environment to use, which sets a predefined base URI

        Allowed values:
        'Production', 'Staging'

        Production  = https://api.modrinth.com/v2
        Staging     = https://staging-api.modrinth.com/v2

    .EXAMPLE
        Add-ModrinthBaseURI

        The base URI will use https://api.modrinth.com/v2

    .EXAMPLE
        Add-ModrinthBaseURI -Environment Staging

        The base URI will use https://staging-api.modrinth.com/v2, which is recommended while testing

    .EXAMPLE
        'https://myapi.gateway.celerium.org/v2' | Add-ModrinthBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org/v2

    .NOTES
        Endpoint : N/A (stores the base URI in memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-ModrinthBaseURI', 'Add-LabrinthBaseURI', 'Set-LabrinthBaseURI')]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = 'https://api.modrinth.com/v2',

        [Parameter(Mandatory = $true, ParameterSetName = 'Environment')]
        [ValidateSet('Production', 'Staging')]
        [string]$Environment
    )

    process {

        if ($PSCmdlet.ParameterSetName -eq 'Environment') {
            $BaseUri = switch ($Environment) {
                'Production'    { 'https://api.modrinth.com/v2' }
                'Staging'       { 'https://staging-api.modrinth.com/v2' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseUri ] is not valid, it must be an absolute https url such as https://api.modrinth.com/v2"
        }

        # The query string & a trailing slash are removed
        $NormalizedUri = ($ParsedUri.GetLeftPart([System.UriPartial]::Path)).TrimEnd('/')

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'ModrinthModuleBaseURI' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

}
#EndRegion '.\Private\BaseUri\Add-ModrinthBaseURI.ps1' 85
#Region '.\Private\BaseUri\Get-ModrinthBaseURI.ps1' -1

function Get-ModrinthBaseURI {
<#
    .SYNOPSIS
        Shows the Modrinth base URI

    .DESCRIPTION
        The Get-ModrinthBaseURI cmdlet shows the Modrinth base URI that was
        defined by Add-ModrinthBaseURI

    .EXAMPLE
        Get-ModrinthBaseURI

        Shows the Modrinth base URI, such as https://api.modrinth.com/v2

    .NOTES
        Endpoint : N/A (reads the base URI from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthBaseURI.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthBaseURI')]
    param ()

    process {

        if ($ModrinthModuleBaseURI) { $ModrinthModuleBaseURI }
        else { Write-Warning 'The Modrinth base URI is not set. Run Add-ModrinthBaseURI to set the base URI' }

    }

}
#EndRegion '.\Private\BaseUri\Get-ModrinthBaseURI.ps1' 34
#Region '.\Private\BaseUri\Remove-ModrinthBaseURI.ps1' -1

function Remove-ModrinthBaseURI {
<#
    .SYNOPSIS
        Removes the Modrinth base URI from memory

    .DESCRIPTION
        The Remove-ModrinthBaseURI cmdlet removes the Modrinth base URI that was
        defined by Add-ModrinthBaseURI from memory

    .EXAMPLE
        Remove-ModrinthBaseURI

        Removes the Modrinth base URI from memory

    .NOTES
        Endpoint : N/A (removes the base URI from memory, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthBaseURI.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'None')]
    [Alias('Remove-LabrinthBaseURI')]
    param ()

    process {

        if ($ModrinthModuleBaseURI) {
            if ($PSCmdlet.ShouldProcess('ModrinthModuleBaseURI', 'Remove variable')) {
                Remove-Variable -Name 'ModrinthModuleBaseURI' -Scope Global -Force
            }
        }
        else { Write-Warning 'The Modrinth base URI is not set. Nothing to remove' }

    }

}
#EndRegion '.\Private\BaseUri\Remove-ModrinthBaseURI.ps1' 38
#Region '.\Private\ModuleSettings\Export-ModrinthModuleSettings.ps1' -1

function Export-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Exports the Modrinth base URI, token, & JSON configuration information to file

    .DESCRIPTION
        The Export-ModrinthModuleSettings cmdlet exports the Modrinth base URI, token,
        & JSON configuration information to file

        On Windows the token is encrypted with the Windows Data Protection API (DPAPI), so it can
        only be decrypted by the same Windows account on the same computer

        On Linux & macOS a SecureString is NOT encrypted, so the token is never written to the file.
        Use the MODRINTH_API_KEY environment variable or a secret store, such as
        Microsoft.PowerShell.SecretManagement, to provide the token instead

    .PARAMETER ModrinthConfigPath
        Define the location to store the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-ModrinthModuleSettings

        Validates that the base URI & JSON depth are set then exports their values (& the
        encrypted token on Windows) to the current user's Modrinth configuration file

    .EXAMPLE
        Export-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1

        Exports the settings to C:\Celerium.Modrinth\MyConfig.psd1

    .NOTES
        Endpoint : N/A (writes a local file, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Export-ModrinthModuleSettings.html
#>

    [CmdletBinding(SupportsShouldProcess = $true)]
    [Alias('Export-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1'
    )

    process {

        $IsWindowsPlatform  = $IsWindows -or $PSEdition -eq 'Desktop'
        $ModrinthConfig     = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        $MissingVariables = foreach ($GlobalVariable in 'ModrinthModuleBaseURI', 'ModrinthModuleJSONConversionDepth') {
            if (-not (Get-Variable -Name $GlobalVariable -Scope Global -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }
        if ($MissingVariables) {
            throw "Failed to export the Modrinth module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $EncryptedApiKey = ''
        if ($ModrinthModuleApiKey) {
            if ($IsWindowsPlatform) {
                Write-Verbose 'The token is encrypted with the Windows Data Protection API (DPAPI)'
                $EncryptedApiKey = ConvertFrom-SecureString -SecureString $ModrinthModuleApiKey
            }
            else {
                Write-Warning 'The token is not exported because a SecureString is not encrypted on Linux & macOS. Use the MODRINTH_API_KEY environment variable or a secret store instead'
            }
        }

        $Content = @"
@{
    ModrinthModuleBaseURI             = '$($ModrinthModuleBaseURI -replace "'","''")'
    ModrinthModuleApiKey              = '$EncryptedApiKey'
    ModrinthModuleJSONConversionDepth = '$([int]$ModrinthModuleJSONConversionDepth)'
}
"@

        if ($PSCmdlet.ShouldProcess($ModrinthConfig, 'Export the Modrinth module settings')) {

            $Folder = New-Item -Path $ModrinthConfigPath -ItemType Directory -Force
            if ($IsWindowsPlatform) { $Folder.Attributes = $Folder.Attributes -bor [System.IO.FileAttributes]::Hidden }

            Set-Content -Path $ModrinthConfig -Value $Content -Encoding UTF8 -Force

        }

    }

}
#EndRegion '.\Private\ModuleSettings\Export-ModrinthModuleSettings.ps1' 100
#Region '.\Private\ModuleSettings\Get-ModrinthModuleSettings.ps1' -1

function Get-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Modrinth configuration settings

    .DESCRIPTION
        The Get-ModrinthModuleSettings cmdlet gets the saved Modrinth configuration settings
        from the local system

        The token is returned as it is stored in the file (encrypted on Windows, empty on Linux & macOS)

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Modrinth configuration file

    .EXAMPLE
        Get-ModrinthModuleSettings

        Gets the contents of the configuration file that was created with Export-ModrinthModuleSettings

    .EXAMPLE
        Get-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file C:\Celerium.Modrinth\MyConfig.psd1 in the default editor

    .NOTES
        Endpoint : N/A (reads a local file, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthModuleSettings.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1',

        [Parameter(Mandatory = $false)]
        [switch]$OpenConfigFile
    )

    process {

        $ModrinthConfig = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        if (-not (Test-Path -Path $ModrinthConfig -PathType Leaf)) {
            Write-Verbose "No configuration file found at [ $ModrinthConfig ]"
            return
        }

        if ($OpenConfigFile) { Invoke-Item -Path $ModrinthConfig }
        else { Import-PowerShellDataFile -Path $ModrinthConfig }

    }

}
#EndRegion '.\Private\ModuleSettings\Get-ModrinthModuleSettings.ps1' 72
#Region '.\Private\ModuleSettings\Import-ModrinthModuleSettings.ps1' -1

function Import-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Imports the Modrinth base URI, token, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-ModrinthModuleSettings cmdlet imports the Modrinth base URI, token, & JSON configuration
        information stored in the Modrinth configuration file to the current session

        The MODRINTH_BASE_URI & MODRINTH_API_KEY environment variables are also supported and take
        precedence over the values stored in the configuration file

        When no base URI is found the default base URI (https://api.modrinth.com/v2) is used

        The cmdlet also sets the uniquely identifying User-Agent header that the Modrinth API requires

        This cmdlet runs automatically when the module is imported

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration file

        By default the configuration file is stored in the following location:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER ModrinthConfigFile
        Define the name of the Modrinth configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-ModrinthModuleSettings

        Imports the settings from the default configuration file & the environment variables

    .EXAMPLE
        Import-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -ModrinthConfigFile MyConfig.psd1

        Imports the settings from C:\Celerium.Modrinth\MyConfig.psd1 & the environment variables

    .NOTES
        Endpoint : N/A (reads a local file & environment variables, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Import-ModrinthModuleSettings.html
#>

    [CmdletBinding()]
    [Alias('Import-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigFile = 'config.psd1'
    )

    process {

        $ModrinthConfig = Join-Path -Path $ModrinthConfigPath -ChildPath $ModrinthConfigFile

        $Module         = $MyInvocation.MyCommand.Module
        $ModuleVersion  = if ($Module -and $Module.Version -and $Module.Version -ne [version]'0.0') { $Module.Version.ToString() } else { '0.0.0' }

        # The version of a root module (the built psm1) is still 0.0 while it is loading, so it is read from its manifest
        if ($ModuleVersion -eq '0.0.0' -and $Module -and $Module.ModuleBase) {
            $ModuleManifest = Join-Path -Path $Module.ModuleBase -ChildPath 'Celerium.Modrinth.psd1'
            if (Test-Path -Path $ModuleManifest -PathType Leaf) {
                try {
                    $ManifestVersion = [string](Import-PowerShellDataFile -Path $ModuleManifest -ErrorAction Stop).ModuleVersion
                    if ($ManifestVersion) { $ModuleVersion = $ManifestVersion }
                }
                catch { Write-Verbose "The module version could not be read from [ $ModuleManifest ]" }
            }
        }

        # The Modrinth API requires a uniquely identifying User-Agent, the value must also be a valid RFC 9110 User-Agent for PowerShell 7+
        $Platform = if ($PSVersionTable.PSEdition -eq 'Core') { "PowerShell/$($PSVersionTable.PSVersion)" } else { "WindowsPowerShell/$($PSVersionTable.PSVersion)" }
        $UserAgent = "Celerium.Modrinth/$ModuleVersion (+https://github.com/Celerium/Celerium.Modrinth) $Platform"

        Set-Variable -Name 'ModrinthModuleUserAgent'            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name 'ModrinthModuleJSONConversionDepth'  -Value 100 -Scope Global -Force

        if (Test-Path -Path $ModrinthConfig -PathType Leaf) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ModrinthConfig -ErrorAction Stop

                if ($TempConfig.ModrinthModuleBaseURI) { Add-ModrinthBaseURI -BaseUri $TempConfig.ModrinthModuleBaseURI }

                if ($TempConfig.ModrinthModuleJSONConversionDepth) {
                    Set-Variable -Name 'ModrinthModuleJSONConversionDepth' -Value ([int]$TempConfig.ModrinthModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.ModrinthModuleApiKey) {
                    Add-ModrinthAPIKey -ApiKeySecureString (ConvertTo-SecureString -String $TempConfig.ModrinthModuleApiKey)
                }

                Write-Verbose "The Celerium.Modrinth module configuration was loaded from [ $ModrinthConfig ]"
            }
            catch {
                Write-Warning "The Celerium.Modrinth module configuration at [ $ModrinthConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                $TempConfig = $null
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ModrinthConfig ], run Add-ModrinthAPIKey to add a token"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:MODRINTH_BASE_URI) {
            try { Add-ModrinthBaseURI -BaseUri $env:MODRINTH_BASE_URI }
            catch { Write-Warning "The MODRINTH_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:MODRINTH_API_KEY) { Add-ModrinthAPIKey -ApiKey $env:MODRINTH_API_KEY }

        if (-not $ModrinthModuleBaseURI) { Add-ModrinthBaseURI }

    }

}
#EndRegion '.\Private\ModuleSettings\Import-ModrinthModuleSettings.ps1' 126
#Region '.\Private\ModuleSettings\Initialize-ModrinthModuleSettings.ps1' -1

# Loads the saved settings & the environment variables when the module is imported
Import-ModrinthModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-ModrinthModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-ModrinthModuleSettings.ps1' -1

function Remove-ModrinthModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Modrinth configuration folder

    .DESCRIPTION
        The Remove-ModrinthModuleSettings cmdlet removes the Modrinth configuration folder and its files

        The cmdlet can also remove the token & base URI from memory

    .PARAMETER ModrinthConfigPath
        Define the location of the Modrinth configuration folder

        By default the configuration folder is located at:
            $HOME\Celerium.Modrinth (Windows) or $HOME/.Celerium.Modrinth (Linux & macOS)

    .PARAMETER AndVariables
        Also removes the token & base URI from memory

    .EXAMPLE
        Remove-ModrinthModuleSettings

        Removes the default configuration folder when it exists

    .EXAMPLE
        Remove-ModrinthModuleSettings -ModrinthConfigPath C:\Celerium.Modrinth -AndVariables

        Removes the C:\Celerium.Modrinth configuration folder & the token & base URI from memory

    .NOTES
        Endpoint : N/A (removes a local folder, no API request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Internal/Remove-ModrinthModuleSettings.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    [Alias('Remove-LabrinthModuleSettings')]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ModrinthConfigPath = $(Join-Path -Path $HOME -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') { 'Celerium.Modrinth' } else { '.Celerium.Modrinth' })),

        [Parameter(Mandatory = $false)]
        [switch]$AndVariables
    )

    process {

        if (-not (Test-Path -Path $ModrinthConfigPath)) {
            Write-Warning "No configuration folder found at [ $ModrinthConfigPath ]"
            return
        }

        if ($PSCmdlet.ShouldProcess($ModrinthConfigPath, 'Remove the Modrinth configuration folder')) {

            Remove-Item -Path $ModrinthConfigPath -Recurse -Force -Confirm:$false

            if ($AndVariables) {
                Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
                Remove-ModrinthBaseURI -Confirm:$false -WarningAction SilentlyContinue
            }

            if (Test-Path -Path $ModrinthConfigPath) { Write-Error "The configuration folder could not be removed from [ $ModrinthConfigPath ]" }
            else { Write-Verbose "The configuration folder was removed from [ $ModrinthConfigPath ]" }

        }

    }

}
#EndRegion '.\Private\ModuleSettings\Remove-ModrinthModuleSettings.ps1' 71
#Region '.\Public\Miscellaneous\Get-ModrinthApiInformation.ps1' -1

function Get-ModrinthApiInformation {
<#
    .SYNOPSIS
        Gets information about the Modrinth API

    .DESCRIPTION
        The Get-ModrinthApiInformation cmdlet gets information about the Modrinth API,
        the about message, the documentation link, the name, & the version of the API

        This can be used to test that the API can be reached. The request is sent to the
        root of the API host, such as https://staging-api.modrinth.com

        The production API host (https://api.modrinth.com) currently redirects this request to
        the documentation (https://docs.modrinth.com) instead of returning the information, an
        error is written when the response is not the API information. The staging API returns
        the information, use Add-ModrinthBaseURI -Environment Staging to use the staging API

        A token is not required

    .EXAMPLE
        Get-ModrinthApiInformation

        Returns the about message, documentation link, name, & version of the API

    .EXAMPLE
        Add-ModrinthBaseURI -Environment Staging; (Get-ModrinthApiInformation).version

        Uses the staging API & returns the version of the API

    .NOTES
        Endpoint : GET /
        This endpoint is documented in the description of the OpenAPI spec, not in its paths

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthApiInformation.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthApiInformation')]
    param ()

    process {

        $Response = Invoke-ModrinthRequest -Method GET -ResourceUri '/' -Unversioned

        # A redirect to an HTML page, such as the documentation, is followed & returned as a string
        if ($null -eq $Response -or $Response -is [string] -or -not $Response.PSObject.Properties['name']) {
            Write-Error -Message 'The API host did not return the API information, the production API redirects this request to the documentation. Use Add-ModrinthBaseURI -Environment Staging to use the staging API' -Category InvalidResult
            return
        }

        $Response

    }

}
#EndRegion '.\Public\Miscellaneous\Get-ModrinthApiInformation.ps1' 57
#Region '.\Public\Miscellaneous\Get-ModrinthForgeUpdate.ps1' -1

function Get-ModrinthForgeUpdate {
<#
    .SYNOPSIS
        Gets the Forge update checker JSON of a Modrinth project

    .DESCRIPTION
        The Get-ModrinthForgeUpdate cmdlet gets the automatically generated updates JSON
        of a project that is consumed by the Forge update checker

        The URL of this JSON can be used as the updateJSONURL in the [[mods]] section of the
        mods.toml file of a Forge mod, such as
        https://api.modrinth.com/updates/{slug|ID}/forge_updates.json

        NeoForge versions are not included by default, use -NeoForge to include them

        This endpoint is not part of the versioned API, the request is sent to the root of the API host

        A token is not required

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER NeoForge
        Whether to include NeoForge versions. When omitted only Forge versions are returned

        Allowed values:
        'only', 'include'

        only        - Only NeoForge versions are returned
        include     - Both Forge & NeoForge versions are returned

    .EXAMPLE
        Get-ModrinthForgeUpdate -Id 'my_project'

        Returns the Forge update checker JSON of the project my_project

    .EXAMPLE
        'my_project' | Get-ModrinthForgeUpdate -NeoForge include

        Returns the update checker JSON of the project my_project with both the Forge & NeoForge versions

    .NOTES
        Endpoint : GET /updates/{id|slug}/forge_updates.json

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthForgeUpdate.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthForgeUpdate')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateSet('only', 'include')]
        [string]$NeoForge
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'NeoForge' -NameMap @{ NeoForge = 'neoforge' }

        Invoke-ModrinthRequest -Method GET -ResourceUri "/updates/$([System.Uri]::EscapeDataString($Id))/forge_updates.json" -QueryParameter $QueryParameter -Unversioned

    }

}
#EndRegion '.\Public\Miscellaneous\Get-ModrinthForgeUpdate.ps1' 70
#Region '.\Public\Miscellaneous\Get-ModrinthStatistic.ps1' -1

function Get-ModrinthStatistic {
<#
    .SYNOPSIS
        Gets statistics about Modrinth

    .DESCRIPTION
        The Get-ModrinthStatistic cmdlet gets various statistics about this Modrinth instance,
        the number of projects, versions, version files, & authors (users with projects)

        A token is not required

    .EXAMPLE
        Get-ModrinthStatistic

        Returns the number of projects, versions, files, & authors on Modrinth

    .NOTES
        Endpoint : GET /v2/statistics

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Miscellaneous/Get-ModrinthStatistic.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthStatistic')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/statistics'

    }

}
#EndRegion '.\Public\Miscellaneous\Get-ModrinthStatistic.ps1' 35
#Region '.\Public\Notifications\Get-ModrinthNotification.ps1' -1

function Get-ModrinthNotification {
<#
    .SYNOPSIS
        Gets one or more Modrinth notifications

    .DESCRIPTION
        The Get-ModrinthNotification cmdlet gets a notification by its ID, gets multiple
        notifications at once by their IDs, or gets all notifications of a user

        Requires a token with the NOTIFICATION_READ scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .PARAMETER UserId
        The ID or username of the user whose notifications are returned

    .EXAMPLE
        Get-ModrinthNotification -Id 'NNOOPPQQ'

        Returns the notification with the ID NNOOPPQQ

    .EXAMPLE
        Get-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU'

        Returns both notifications with a single request

    .EXAMPLE
        Get-ModrinthNotification -UserId 'my_user'

        Returns all notifications of the user my_user

    .NOTES
        Endpoint : GET /v2/notification/{id}
        Endpoint : GET /v2/notifications
        Endpoint : GET /v2/user/{id|username}/notifications
        Scope    : NOTIFICATION_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Get-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthNotification')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByUser')]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required }
            'ByUser'    { Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($UserId))/notifications" -Authentication Required }
        }

    }

}
#EndRegion '.\Public\Notifications\Get-ModrinthNotification.ps1' 75
#Region '.\Public\Notifications\Remove-ModrinthNotification.ps1' -1

function Remove-ModrinthNotification {
<#
    .SYNOPSIS
        Deletes one or more Modrinth notifications

    .DESCRIPTION
        The Remove-ModrinthNotification cmdlet deletes a notification, or multiple
        notifications at once

        Requires a token with the NOTIFICATION_WRITE scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .EXAMPLE
        Remove-ModrinthNotification -Id 'NNOOPPQQ'

        Deletes the notification NNOOPPQQ after asking for confirmation

    .EXAMPLE
        Remove-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false

        Deletes both notifications with a single request without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/notification/{id}
        Endpoint : DELETE /v2/notifications
        Scope    : NOTIFICATION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Remove-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthNotification')]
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
            'ById' {
                if ($PSCmdlet.ShouldProcess("Notification [ $Id ]", 'Delete')) {
                    Invoke-ModrinthRequest -Method DELETE -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
                }
            }
            'Multiple' {
                if ($PSCmdlet.ShouldProcess("Notifications [ $($Ids -join ', ') ]", 'Delete')) {
                    Invoke-ModrinthRequest -Method DELETE -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required
                }
            }
        }

    }

}
#EndRegion '.\Public\Notifications\Remove-ModrinthNotification.ps1' 69
#Region '.\Public\Notifications\Set-ModrinthNotification.ps1' -1

function Set-ModrinthNotification {
<#
    .SYNOPSIS
        Marks one or more Modrinth notifications as read

    .DESCRIPTION
        The Set-ModrinthNotification cmdlet marks a notification, or multiple
        notifications at once, as read

        Requires a token with the NOTIFICATION_WRITE scope

    .PARAMETER Id
        The ID of the notification

    .PARAMETER Ids
        The IDs of the notifications

    .EXAMPLE
        Set-ModrinthNotification -Id 'NNOOPPQQ'

        Marks the notification NNOOPPQQ as read after asking for confirmation

    .EXAMPLE
        Set-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false

        Marks both notifications as read with a single request without asking for confirmation

    .EXAMPLE
        Get-ModrinthNotification -UserId 'my_user' | Where-Object { -not $_.read } | ForEach-Object { $_.id } | Set-ModrinthNotification

        Marks every unread notification of the user my_user as read, one request is made for each notification

    .NOTES
        Endpoint : PATCH /v2/notification/{id}
        Endpoint : PATCH /v2/notifications
        Scope    : NOTIFICATION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Notifications/Set-ModrinthNotification.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById', SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthNotification')]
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
            'ById' {
                if ($PSCmdlet.ShouldProcess("Notification [ $Id ]", 'Mark as read')) {
                    Invoke-ModrinthRequest -Method PATCH -ResourceUri "/notification/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
                }
            }
            'Multiple' {
                if ($PSCmdlet.ShouldProcess("Notifications [ $($Ids -join ', ') ]", 'Mark as read')) {
                    Invoke-ModrinthRequest -Method PATCH -ResourceUri '/notifications' -QueryParameter @{ ids = $Ids } -Authentication Required
                }
            }
        }

    }

}
#EndRegion '.\Public\Notifications\Set-ModrinthNotification.ps1' 74
#Region '.\Public\OAuth\Get-ModrinthOAuthAuthorizationUri.ps1' -1

function Get-ModrinthOAuthAuthorizationUri {
<#
    .SYNOPSIS
        Builds the Modrinth OAuth authorization URL

    .DESCRIPTION
        The Get-ModrinthOAuthAuthorizationUri cmdlet builds the URL of the Modrinth OAuth
        authorization page that a user is redirected to, to authorize an OAuth application

        No request is made, only the URL is built. The OAuth flow is:
            1. Redirect the user (browser) to the returned Uri to authorize the application
            2. Modrinth redirects the user to the redirect URI with a code & the state. Verify
               that the returned state is the same as the State of this cmdlet's output
            3. Exchange the code for an access token with New-ModrinthOAuthToken

        A state is generated from 32 cryptographically random bytes when -State is not used.
        The state protects against cross-site request forgery (CSRF) & clickjacking

        The scope identifiers can be found in the backend source code of Modrinth:
        https://github.com/modrinth/code/blob/main/apps/labrinth/src/models/v3/pats.rs

        The OAuth guide (https://docs.modrinth.com/guide/oauth/) once calls
        https://api.modrinth.com/_internal/oauth/token the authorization URL in its text, but
        its URL table lists https://modrinth.com/auth/authorize as the authorization page,
        which is the URL that is used here. The token URL is only used to exchange the code

        A token is not required

    .PARAMETER ClientId
        The application identifier (client ID) found in the settings of the application

    .PARAMETER RedirectUri
        The URI that the user is redirected to after the authorization

        The redirect URI must be allowlisted in the settings of the application

    .PARAMETER Scope
        The scope identifiers (permissions) that the application needs, such as USER_READ & PROJECT_READ

        The scopes are joined with a plus sign (+), such as USER_READ+PROJECT_READ. An item can
        also contain multiple scopes that are separated by a plus sign, a comma, or whitespace

    .PARAMETER State
        A value that is unique to this authorization request, it is returned unchanged to the
        redirect URI. Optional but recommended

        A cryptographically random state is generated when this parameter is not used

    .PARAMETER AuthorizationUri
        The URL of the authorization page, must be an https URL

        The default is https://modrinth.com/auth/authorize

    .EXAMPLE
        $Authorization = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ', 'PROJECT_READ'

        Builds the authorization URL with a random state, redirect the user to $Authorization.Uri &
        verify that the state returned to the redirect URI equals $Authorization.State

    .EXAMPLE
        Start-Process -FilePath (Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'http://localhost:8080/' -Scope 'USER_READ' -State 'my_unique_state').Uri

        Opens the authorization page in the default browser with the state my_unique_state

    .NOTES
        Endpoint : GET https://modrinth.com/auth/authorize (browser page, the URL is only built, no request is made)

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/OAuth/Get-ModrinthOAuthAuthorizationUri.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthOAuthAuthorizationUri')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ClientId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$RedirectUri,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Scope,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$State,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$AuthorizationUri = 'https://modrinth.com/auth/authorize'
    )

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($AuthorizationUri, [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The authorization URI [ $AuthorizationUri ] must be an absolute https URL"
        }

        $Scopes = @($Scope | ForEach-Object { $_ -split '[\s,+]+' } | Where-Object { $_ })
        if ($Scopes.Count -eq 0) { throw 'No scopes were defined' }

        if (-not $PSBoundParameters.ContainsKey('State')) {

            $Bytes  = New-Object -TypeName byte[] -ArgumentList 32
            $Random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
            try { $Random.GetBytes($Bytes) }
            finally { $Random.Dispose() }

            $State = -join ($Bytes | ForEach-Object { $_.ToString('x2') })

        }

        $Query = @(
            'response_type=code'
            'client_id=' + [System.Uri]::EscapeDataString($ClientId)
            'scope=' + (@($Scopes | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join '+')
            'redirect_uri=' + [System.Uri]::EscapeDataString($RedirectUri)
            'state=' + [System.Uri]::EscapeDataString($State)
        ) -join '&'

        $Separator = if ($ParsedUri.Query) { '&' } else { '?' }

        [PSCustomObject]@{
            Uri     = $AuthorizationUri + $Separator + $Query
            State   = $State
        }

    }

}
#EndRegion '.\Public\OAuth\Get-ModrinthOAuthAuthorizationUri.ps1' 135
#Region '.\Public\OAuth\New-ModrinthOAuthToken.ps1' -1

function New-ModrinthOAuthToken {
<#
    .SYNOPSIS
        Exchanges a Modrinth OAuth authorization code for an access token

    .DESCRIPTION
        The New-ModrinthOAuthToken cmdlet exchanges the authorization code that was returned
        to the redirect URI of an OAuth application for an access token

        Use Get-ModrinthOAuthAuthorizationUri to build the authorization URL that returns the code

        The request is authenticated with the client secret of the application instead of a token,
        the token defined by Add-ModrinthAPIKey is never sent. The client secret is only converted
        to plain text immediately before the request, the code, client secret, & access token are
        never written to the verbose stream, errors, or the debug variable

        The access token is returned as a SecureString, it can be used with
        Add-ModrinthAPIKey -ApiKeySecureString

        The confirmation impact is Low because an access token is created but no Modrinth
        resource is changed

    .PARAMETER Code
        The authorization code that was returned to the redirect URI

    .PARAMETER ClientId
        The application identifier (client ID), the same as in the authorization request

    .PARAMETER RedirectUri
        The redirect URI that was redirected to after the authorization

    .PARAMETER ClientSecret
        The client secret of the application as a SecureString

    .EXAMPLE
        $Token = New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret (Read-Host -Prompt 'Client secret' -AsSecureString); Add-ModrinthAPIKey -ApiKeySecureString $Token.AccessToken

        Exchanges the code for an access token & uses the access token for the following requests

    .EXAMPLE
        (New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret $ClientSecret -Confirm:$false).ExpiresAt

        Exchanges the code for an access token without asking for confirmation & returns
        the date (UTC) that the access token expires

    .NOTES
        Endpoint : POST /_internal/oauth/token

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/OAuth/New-ModrinthOAuthToken.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Low')]
    [Alias('New-LabrinthOAuthToken')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Code,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ClientId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$RedirectUri,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [securestring]$ClientSecret
    )

    process {

        # The code is removed from the bound parameters so that it is not part of the invocation information of an error
        [void]$PSBoundParameters.Remove('Code')

        $FormBody = @{
            code            = $Code
            client_id       = $ClientId
            redirect_uri    = $RedirectUri
            grant_type      = 'authorization_code'
        }

        if ($PSCmdlet.ShouldProcess("OAuth application [ $ClientId ]", 'Exchange the authorization code for an access token')) {

            $Bstr           = [System.IntPtr]::Zero
            $PlainSecret    = $null
            $Headers        = $null
            $Response       = $null

            try {

                # The expiry is calculated from the time before the request so that it is never later than the real expiry
                $RequestTime    = (Get-Date).ToUniversalTime()

                $Bstr           = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($ClientSecret)
                $PlainSecret    = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($Bstr)
                $Headers        = @{ Authorization = $PlainSecret }

                $RequestParams = @{
                    Method          = 'POST'
                    ResourceUri     = '/_internal/oauth/token'
                    FormBody        = $FormBody
                    Headers         = $Headers
                    Authentication  = 'None'
                    Unversioned     = $true
                    SensitiveBody   = $true
                }

                $ErrorCount = $Global:Error.Count

                try {
                    $Response = Invoke-ModrinthRequest @RequestParams
                }
                catch {

                    # The original errors are removed & replaced because their inner exceptions can contain the request headers & body
                    $RequestError = $_

                    $Exceptions = @()
                    $Inner = $RequestError.Exception
                    while ($Inner) { $Exceptions += $Inner; $Inner = $Inner.InnerException }

                    $NewCount = $Global:Error.Count - $ErrorCount
                    if ($NewCount -gt 0) { $Global:Error.RemoveRange(0, $NewCount) }
                    foreach ($Item in @($Global:Error)) {
                        $ItemException = if ($Item -is [System.Management.Automation.ErrorRecord]) { $Item.Exception } else { $Item }
                        if ($Exceptions -contains $ItemException) { $Global:Error.Remove($Item) }
                    }

                    $Exception = New-Object -TypeName System.InvalidOperationException -ArgumentList $RequestError.Exception.Message
                    foreach ($Key in 'StatusCode', 'Method', 'ResourceUri') { $Exception.Data[$Key] = $RequestError.Exception.Data[$Key] }

                    $ErrorRecord = New-Object -TypeName System.Management.Automation.ErrorRecord -ArgumentList $Exception, "ModrinthApi.$($Exception.Data['StatusCode'])", $RequestError.CategoryInfo.Category, $ClientId
                    $RequestError = $null

                    $PSCmdlet.ThrowTerminatingError($ErrorRecord)

                }

                $PlainSecret    = $null

                if (-not $Response -or -not $Response.PSObject.Properties['access_token'] -or -not $Response.access_token) {
                    throw 'The response did not contain an access token'
                }

                $AccessToken = New-Object -TypeName System.Security.SecureString
                foreach ($Character in ([string]$Response.access_token).ToCharArray()) { $AccessToken.AppendChar($Character) }
                $AccessToken.MakeReadOnly()

                $ExpiresIn = $null
                $ExpiresAt = $null
                if ($null -ne $Response.expires_in) {
                    $ExpiresIn = [int64]$Response.expires_in
                    $ExpiresAt = $RequestTime.AddSeconds($ExpiresIn)
                }

                [PSCustomObject]@{
                    AccessToken = $AccessToken
                    TokenType   = $Response.token_type
                    ExpiresIn   = $ExpiresIn
                    ExpiresAt   = $ExpiresAt
                }

            }
            finally {

                if ($Bstr -ne [System.IntPtr]::Zero) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($Bstr) }

                # The hashtables are cleared because they are also referenced by the bound parameters of Invoke-ModrinthRequest
                if ($Headers) { $Headers.Clear() }
                $FormBody.Clear()

                $PlainSecret    = $null
                $Headers        = $null
                $RequestParams  = $null
                $Response       = $null

            }

        }

        $FormBody = $null

    }

}
#EndRegion '.\Public\OAuth\New-ModrinthOAuthToken.ps1' 189
#Region '.\Public\Projects\Get-ModrinthProject.ps1' -1

function Get-ModrinthProject {
<#
    .SYNOPSIS
        Gets one or more Modrinth projects

    .DESCRIPTION
        The Get-ModrinthProject cmdlet gets a project by its ID or slug, or
        gets multiple projects at once by their IDs and/or slugs

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Ids
        The IDs and/or slugs of the projects

        Projects that are not found are left out of the results

    .EXAMPLE
        Get-ModrinthProject -Id 'sodium'

        Returns the project with the slug sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthProject

        Returns the projects with the slugs sodium & lithium, one request is made for each project

    .EXAMPLE
        Get-ModrinthProject -Ids 'sodium', 'AANobbMI'

        Returns both projects with a single request

    .NOTES
        Endpoint : GET /v2/project/{id|slug}
        Endpoint : GET /v2/projects

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProject.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthProject')]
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
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/projects' -QueryParameter @{ ids = $Ids } }
        }

    }

}
#EndRegion '.\Public\Projects\Get-ModrinthProject.ps1' 68
#Region '.\Public\Projects\Get-ModrinthProjectDependency.ps1' -1

function Get-ModrinthProjectDependency {
<#
    .SYNOPSIS
        Gets all of the dependencies of a Modrinth project

    .DESCRIPTION
        The Get-ModrinthProjectDependency cmdlet gets the projects & versions that the
        versions of a project depend on

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Get-ModrinthProjectDependency -Id 'my_modpack'

        Returns the projects & versions that the project my_modpack depends on

    .EXAMPLE
        'my_modpack' | Get-ModrinthProjectDependency

        Returns the projects & versions that the project my_modpack depends on

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/dependencies

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectDependency.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthProjectDependency')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/dependencies"

    }

}
#EndRegion '.\Public\Projects\Get-ModrinthProjectDependency.ps1' 48
#Region '.\Public\Projects\Get-ModrinthProjectValidity.ps1' -1

function Get-ModrinthProjectValidity {
<#
    .SYNOPSIS
        Checks if a Modrinth project ID or slug is valid

    .DESCRIPTION
        The Get-ModrinthProjectValidity cmdlet checks if a project ID or slug exists &
        returns the ID of the project

        A "Not found" error is returned when the ID or slug does not exist

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are found

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Get-ModrinthProjectValidity -Id 'sodium'

        Returns the ID of the project with the slug sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthProjectValidity

        Returns the IDs of the projects with the slugs sodium & lithium

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/check

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthProjectValidity.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthProjectValidity')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/check"

    }

}
#EndRegion '.\Public\Projects\Get-ModrinthProjectValidity.ps1' 50
#Region '.\Public\Projects\Get-ModrinthRandomProject.ps1' -1

function Get-ModrinthRandomProject {
<#
    .SYNOPSIS
        Gets random Modrinth projects

    .DESCRIPTION
        The Get-ModrinthRandomProject cmdlet gets a list of random projects

        A token is not required

    .PARAMETER Count
        The number of random projects to return (0 - 100)

    .EXAMPLE
        Get-ModrinthRandomProject -Count 10

        Returns 10 random projects

    .NOTES
        Endpoint : GET /v2/projects_random

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthRandomProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthRandomProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateRange(0, 100)]
        [int]$Count
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Count'

        Invoke-ModrinthRequest -Method GET -ResourceUri '/projects_random' -QueryParameter $QueryParameter

    }

}
#EndRegion '.\Public\Projects\Get-ModrinthRandomProject.ps1' 43
#Region '.\Public\Projects\Get-ModrinthSearch.ps1' -1

function Get-ModrinthSearch {
<#
    .SYNOPSIS
        Searches for Modrinth projects

    .DESCRIPTION
        The Get-ModrinthSearch cmdlet searches for projects by a query and/or facets

        By default the search results (hits) of a single page are returned. Use -AllResults
        to return the results of every page, the results are written to the pipeline as each
        page is received so that Select-Object -First stops the paging early

        Use -Raw to return the full response (hits, offset, limit, & total_hits)

    .PARAMETER Query
        The query to search for

    .PARAMETER Facets
        The facets used to filter the results, such as categories:forge or versions:1.20.1

        Each item is ANDed with the other items. An item that is an array is a group of
        facets that are ORed with each other

        'categories:forge', 'versions:1.20.1'
            = categories:forge AND versions:1.20.1

        @('versions:1.16.5', 'versions:1.17.1'), 'project_type:modpack'
            = (versions:1.16.5 OR versions:1.17.1) AND project_type:modpack

        A string that starts with [ is sent as is, such as '[["categories:forge"],["versions:1.20.1"]]'

        The most commonly used facet types are project_type, categories, versions, open_source,
        & environment. The operations :, =, !=, >=, >, <=, & < are supported, such as downloads > 1000

    .PARAMETER Index
        The sorting method used for sorting search results

        Allowed values:
        'relevance', 'downloads', 'follows', 'newest', 'updated'

    .PARAMETER Offset
        The offset into the search. Skips this number of results

    .PARAMETER Limit
        The number of results returned by the search (0 - 100)

        With -AllResults this is the page size, the default page size is 100

    .PARAMETER AllResults
        Returns the results of every page

    .PARAMETER Raw
        Returns the full response (hits, offset, limit, & total_hits) instead of only the hits

        Cannot be used with -AllResults

    .EXAMPLE
        Get-ModrinthSearch -Query 'sodium'

        Returns the first 10 projects that match the query sodium

    .EXAMPLE
        Get-ModrinthSearch -Facets 'project_type:mod', @('categories:fabric', 'categories:quilt') -Index downloads -Limit 25

        Returns the 25 most downloaded mods that support Fabric or Quilt

    .EXAMPLE
        Get-ModrinthSearch -Query 'map' -AllResults | Select-Object -First 250

        Returns the first 250 results, only the pages needed for 250 results are requested

    .EXAMPLE
        (Get-ModrinthSearch -Query 'map' -Raw).total_hits

        Returns the total number of projects that match the query map

    .NOTES
        Endpoint : GET /v2/search

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthSearch.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Page')]
    [Alias('Get-LabrinthSearch')]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [string]$Query,

        [Parameter(Mandatory = $false)]
        [object[]]$Facets,

        [Parameter(Mandatory = $false)]
        [ValidateSet('relevance', 'downloads', 'follows', 'newest', 'updated')]
        [string]$Index,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Offset,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [int]$Limit,

        [Parameter(Mandatory = $true, ParameterSetName = 'AllResults')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false, ParameterSetName = 'Page')]
        [switch]$Raw
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Query', 'Index', 'Offset', 'Limit'

        if ($PSBoundParameters.ContainsKey('Facets') -and $Facets) {

            if ($Facets.Count -eq 1 -and $Facets[0] -is [string] -and $Facets[0].TrimStart().StartsWith('[')) {
                $QueryParameter['facets'] = $Facets[0]
            }
            else {
                # Every item is an AND group, the facets inside a group are ORed
                $Groups = New-Object -TypeName System.Collections.Generic.List[string[]]
                foreach ($Item in $Facets) { $Groups.Add([string[]]@($Item | ForEach-Object { [string]$_ })) }
                $QueryParameter['facets'] = ConvertTo-Json -InputObject $Groups.ToArray() -Compress -Depth 5
            }

        }

        if ($AllResults) {
            Invoke-ModrinthRequest -Method GET -ResourceUri '/search' -QueryParameter $QueryParameter -AllResults
            return
        }

        $Response = Invoke-ModrinthRequest -Method GET -ResourceUri '/search' -QueryParameter $QueryParameter

        if ($Raw) { $Response }
        else { $Response.hits }

    }

}
#EndRegion '.\Public\Projects\Get-ModrinthSearch.ps1' 145
#Region '.\Public\Projects\New-ModrinthGalleryImage.ps1' -1

function New-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Adds an image to the gallery of a Modrinth project

    .DESCRIPTION
        The New-ModrinthGalleryImage cmdlet uploads an image file to the gallery of a project

        Images of up to 5 MiB can be uploaded. The image extension is read from the file name
        & must be one of: png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Path
        The path of the image file to upload

    .PARAMETER Featured
        Whether the image is featured

    .PARAMETER Title
        The title of the image

    .PARAMETER Description
        The description of the image

    .PARAMETER Ordering
        The ordering of the image. Gallery images are sorted by this value & then alphabetically by title

    .EXAMPLE
        New-ModrinthGalleryImage -Id 'my_project' -Path .\screenshot.png -Featured $false

        Adds screenshot.png to the gallery of the project my_project after asking for confirmation

    .EXAMPLE
        New-ModrinthGalleryImage -Id 'my_project' -Path .\banner.webp -Featured $true -Title 'Banner' -Description 'The banner of my project' -Ordering 0 -Confirm:$false

        Adds banner.webp as a featured gallery image with a title, description, & ordering without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,

        [Parameter(Mandatory = $true)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [int]$Ordering
    )

    process {

        $Image = Get-ModrinthImageFile -Path $Path

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Featured', 'Title', 'Description', 'Ordering'
        $QueryParameter['ext'] = $Image.Extension

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Add the gallery image [ $Path ]")) {

            $RequestParams = @{
                Method          = 'POST'
                ResourceUri     = "/project/$([System.Uri]::EscapeDataString($Id))/gallery"
                QueryParameter  = $QueryParameter
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
#EndRegion '.\Public\Projects\New-ModrinthGalleryImage.ps1' 99
#Region '.\Public\Projects\New-ModrinthProject.ps1' -1

function New-ModrinthProject {
<#
    .SYNOPSIS
        Creates a new Modrinth project

    .DESCRIPTION
        The New-ModrinthProject cmdlet creates a project & optionally uploads its icon

        The request is a multipart request with a JSON data part & an optional icon part

        The project is always created as a draft (is_draft = true) without initial versions
        (initial_versions = an empty list), as the API documentation recommends. Upload versions with
        New-ModrinthVersion & gallery images with New-ModrinthGalleryImage after the project is created,
        then submit the project for review by changing its requested status

        Requires a token with the PROJECT_CREATE scope

    .PARAMETER Slug
        The slug of the project, used for vanity URLs

        3 to 64 characters: letters, numbers, & the characters !@$()`.+,"-'_

    .PARAMETER Title
        The title or name of the project

    .PARAMETER Description
        A short sentence summarizing the project, no more than a sentence or two

    .PARAMETER Body
        A long form description of the project (markdown)

    .PARAMETER Categories
        A list of the featured categories that the project has

    .PARAMETER AdditionalCategories
        A list of additional categories that the project also has. These are supplementary
        to the featured categories & do not include them again

    .PARAMETER ClientSide
        The client side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ServerSide
        The server side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ProjectType
        The project type of the project

        Allowed values:
        'mod', 'modpack'

    .PARAMETER LicenseId
        The SPDX license ID of the project, such as LGPL-3.0-or-later

    .PARAMETER LicenseUrl
        The URL to the license of the project

    .PARAMETER IssuesUrl
        An optional link to where to submit bugs or issues with the project

    .PARAMETER SourceUrl
        An optional link to the source code of the project

    .PARAMETER WikiUrl
        An optional link to the project's wiki page or other relevant information

    .PARAMETER DiscordUrl
        An optional invite link to the project's discord

    .PARAMETER DonationUrls
        A list of donation links for the project

        Each item is a hashtable with the id, platform, & url of the donation link, such as
        @{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

    .PARAMETER Status
        The status of the project

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER RequestedStatus
        The requested status when submitting for review or scheduling the project for release.
        The approved status refers to "Public" visibility

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

    .PARAMETER IconPath
        The path of an image file to upload as the icon of the project

        The image extension must be one of: png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

    .PARAMETER AdditionalProperty
        A hashtable of additional properties to send in the JSON data part, such as the deprecated
        is_draft, initial_versions, or gallery_items properties

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthProject -Slug 'my_project' -Title 'My Project' -Description 'A short description' -Body 'A long description' -Categories 'technology' -ClientSide required -ServerSide optional -ProjectType mod -LicenseId 'MIT'

        Creates the draft project my_project after asking for confirmation

    .EXAMPLE
        New-ModrinthProject -Slug 'my_pack' -Title 'My Pack' -Description 'A modpack' -Body 'A long description' -Categories 'adventure' -ClientSide required -ServerSide required -ProjectType modpack -LicenseId 'LGPL-3.0-or-later' -IconPath .\icon.png -Confirm:$false

        Creates the draft modpack my_pack with an icon without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project
        Scope    : PROJECT_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Slug,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Title,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Description,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Body,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $true)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ClientSide,

        [Parameter(Mandatory = $true)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ServerSide,

        [Parameter(Mandatory = $true)]
        [ValidateSet('mod', 'modpack')]
        [string]$ProjectType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$LicenseId,

        [Parameter(Mandatory = $false)]
        [string]$LicenseUrl,

        [Parameter(Mandatory = $false)]
        [string]$IssuesUrl,

        [Parameter(Mandatory = $false)]
        [string]$SourceUrl,

        [Parameter(Mandatory = $false)]
        [string]$WikiUrl,

        [Parameter(Mandatory = $false)]
        [string]$DiscordUrl,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$DonationUrls,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$IconPath,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        # Validates the icon file & extension before the request is confirmed
        if ($IconPath) { $null = Get-ModrinthImageFile -Path $IconPath }

        $DataParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Slug', 'Title', 'Description', 'Body', 'Categories', 'AdditionalCategories', 'ClientSide', 'ServerSide',
                              'ProjectType', 'LicenseId', 'LicenseUrl', 'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl', 'DonationUrls',
                              'Status', 'RequestedStatus'
            InputObject     = $AdditionalProperty
        }
        $Data = ConvertTo-ModrinthApiParameter @DataParams

        if (-not $Data.ContainsKey('is_draft'))         { $Data['is_draft']         = $true }
        if (-not $Data.ContainsKey('initial_versions')) { $Data['initial_versions'] = @() }

        if ($PSCmdlet.ShouldProcess("Project [ $Slug ]", 'Create')) {

            $Files = @()
            if ($IconPath) { $Files = @( @{ Name = 'icon'; Path = $IconPath } ) }

            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File $Files

            Invoke-ModrinthRequest -Method POST -ResourceUri '/project' -RawBody $Multipart.Body -ContentType $Multipart.ContentType -Authentication Required

        }

    }

}
#EndRegion '.\Public\Projects\New-ModrinthProject.ps1' 232
#Region '.\Public\Projects\New-ModrinthProjectFollow.ps1' -1

function New-ModrinthProjectFollow {
<#
    .SYNOPSIS
        Follows a Modrinth project

    .DESCRIPTION
        The New-ModrinthProjectFollow cmdlet follows a project as the user of the token

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        New-ModrinthProjectFollow -Id 'sodium'

        Follows the project sodium after asking for confirmation

    .EXAMPLE
        'sodium', 'lithium' | New-ModrinthProjectFollow -Confirm:$false

        Follows the projects sodium & lithium without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/follow
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectFollow.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProjectFollow')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Follow')) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/follow" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\New-ModrinthProjectFollow.ps1' 49
#Region '.\Public\Projects\New-ModrinthProjectSchedule.ps1' -1

function New-ModrinthProjectSchedule {
<#
    .SYNOPSIS
        Schedules the release of a Modrinth project

    .DESCRIPTION
        The New-ModrinthProjectSchedule cmdlet schedules a project to change to the
        requested status at a specific time

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Time
        The date & time when the requested status is applied

        The time is converted to UTC & sent in the ISO 8601 format

    .PARAMETER RequestedStatus
        The requested status when scheduling the project for release

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

    .EXAMPLE
        New-ModrinthProjectSchedule -Id 'my_project' -Time (Get-Date).AddDays(1) -RequestedStatus approved

        Schedules the project my_project to be approved (public) in one day after asking for confirmation

    .EXAMPLE
        New-ModrinthProjectSchedule -Id 'my_project' -Time '2030-01-01T12:00:00Z' -RequestedStatus unlisted -Confirm:$false

        Schedules the project my_project to be unlisted at the defined time without asking for confirmation

    .NOTES
        Endpoint : POST /v2/project/{id|slug}/schedule
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/New-ModrinthProjectSchedule.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthProjectSchedule')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [datetime]$Time,

        [Parameter(Mandatory = $true)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus
    )

    process {

        $RequestBody = @{
            time                = $Time.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            requested_status    = $RequestedStatus
        }

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Schedule the status [ $RequestedStatus ] at [ $($RequestBody.time) ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/schedule" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\New-ModrinthProjectSchedule.ps1' 73
#Region '.\Public\Projects\Remove-ModrinthGalleryImage.ps1' -1

function Remove-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Deletes a gallery image of a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthGalleryImage cmdlet deletes an image from the gallery of a project

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Url
        The URL of the gallery image to delete

    .EXAMPLE
        Remove-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png'

        Deletes the gallery image after asking for confirmation

    .EXAMPLE
        Remove-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Confirm:$false

        Deletes the gallery image without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Url
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ] gallery image [ $Url ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/gallery" -QueryParameter @{ url = $Url } -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Remove-ModrinthGalleryImage.ps1' 56
#Region '.\Public\Projects\Remove-ModrinthProject.ps1' -1

function Remove-ModrinthProject {
<#
    .SYNOPSIS
        Deletes a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProject cmdlet deletes a project & all of its versions

        Requires a token with the PROJECT_DELETE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProject -Id 'my_project'

        Deletes the project my_project after asking for confirmation

    .EXAMPLE
        'my_project' | Remove-ModrinthProject -Confirm:$false

        Deletes the project my_project without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}
        Scope    : PROJECT_DELETE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Remove-ModrinthProject.ps1' 49
#Region '.\Public\Projects\Remove-ModrinthProjectFollow.ps1' -1

function Remove-ModrinthProjectFollow {
<#
    .SYNOPSIS
        Unfollows a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProjectFollow cmdlet unfollows a project as the user of the token

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProjectFollow -Id 'sodium'

        Unfollows the project sodium after asking for confirmation

    .EXAMPLE
        'sodium', 'lithium' | Remove-ModrinthProjectFollow -Confirm:$false

        Unfollows the projects sodium & lithium without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/follow
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProjectFollow.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProjectFollow')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Unfollow')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/follow" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Remove-ModrinthProjectFollow.ps1' 49
#Region '.\Public\Projects\Remove-ModrinthProjectIcon.ps1' -1

function Remove-ModrinthProjectIcon {
<#
    .SYNOPSIS
        Deletes the icon of a Modrinth project

    .DESCRIPTION
        The Remove-ModrinthProjectIcon cmdlet deletes the icon of a project

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .EXAMPLE
        Remove-ModrinthProjectIcon -Id 'my_project'

        Deletes the icon of the project my_project after asking for confirmation

    .EXAMPLE
        'my_project' | Remove-ModrinthProjectIcon -Confirm:$false

        Deletes the icon of the project my_project without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/project/{id|slug}/icon
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Remove-ModrinthProjectIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthProjectIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", 'Delete the icon')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/icon" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Remove-ModrinthProjectIcon.ps1' 49
#Region '.\Public\Projects\Set-ModrinthGalleryImage.ps1' -1

function Set-ModrinthGalleryImage {
<#
    .SYNOPSIS
        Modifies a gallery image of a Modrinth project

    .DESCRIPTION
        The Set-ModrinthGalleryImage cmdlet modifies the featured state, title, description,
        and/or ordering of a gallery image of a project

        Only the parameters that are used are sent, all other properties of the image are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Url
        The URL of the gallery image to modify

    .PARAMETER Featured
        Whether the image is featured

    .PARAMETER Title
        The new title of the image

    .PARAMETER Description
        The new description of the image

    .PARAMETER Ordering
        The new ordering of the image

    .EXAMPLE
        Set-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Title 'New title'

        Changes the title of the gallery image after asking for confirmation

    .EXAMPLE
        Set-ModrinthGalleryImage -Id 'my_project' -Url 'https://cdn.modrinth.com/data/AABBCCDD/images/image.png' -Featured $true -Ordering 0 -Confirm:$false

        Features the gallery image & moves it to the first position without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}/gallery
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthGalleryImage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthGalleryImage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Url,

        [Parameter(Mandatory = $false)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [int]$Ordering
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Featured', 'Title', 'Description', 'Ordering'

        if ($QueryParameter.Count -eq 0) { throw 'No properties to modify were defined' }

        $ChangedProperties = ($QueryParameter.Keys | Sort-Object) -join ', '
        $QueryParameter['url'] = $Url

        if ($PSCmdlet.ShouldProcess("Project [ $Id ] gallery image [ $Url ]", "Modify [ $ChangedProperties ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))/gallery" -QueryParameter $QueryParameter -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Set-ModrinthGalleryImage.ps1' 90
#Region '.\Public\Projects\Set-ModrinthProject.ps1' -1

function Set-ModrinthProject {
<#
    .SYNOPSIS
        Modifies a Modrinth project

    .DESCRIPTION
        The Set-ModrinthProject cmdlet modifies the properties of a project

        Only the parameters that are used are sent, all other properties of the project are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Slug
        The slug of the project, used for vanity URLs

    .PARAMETER Title
        The title or name of the project

    .PARAMETER Description
        A short description of the project

    .PARAMETER Body
        A long form description of the project (markdown)

    .PARAMETER Categories
        A list of the categories that the project has

    .PARAMETER AdditionalCategories
        A list of categories which are searchable but non-primary

    .PARAMETER Status
        The status of the project

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER RequestedStatus
        The requested status when submitting for review or scheduling the project for release

        Allowed values:
        'approved', 'archived', 'unlisted', 'private', 'draft'

    .PARAMETER IssuesUrl
        An optional link to where to submit bugs or issues with the project

    .PARAMETER SourceUrl
        An optional link to the source code of the project

    .PARAMETER WikiUrl
        An optional link to the project's wiki page or other relevant information

    .PARAMETER DiscordUrl
        An optional invite link to the project's discord

    .PARAMETER DonationUrls
        A list of donation links for the project

        Each item is a hashtable with the id, platform, & url of the donation link, such as
        @{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

    .PARAMETER ClientSide
        The client side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ServerSide
        The server side support of the project

        Allowed values:
        'required', 'optional', 'unsupported'

    .PARAMETER ModerationMessage
        The title of the moderators' message for the project

    .PARAMETER ModerationMessageBody
        The body of the moderators' message for the project

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ issues_url = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthProject -Id 'my_project' -Title 'My Project' -Description 'A short description'

        Changes the title & description of the project my_project after asking for confirmation

    .EXAMPLE
        Set-ModrinthProject -Id 'my_project' -AdditionalProperty @{ wiki_url = $null } -Confirm:$false

        Removes the wiki link of the project my_project without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProject.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Slug,

        [Parameter(Mandatory = $false)]
        [string]$Title,

        [Parameter(Mandatory = $false)]
        [string]$Description,

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [string]$IssuesUrl,

        [Parameter(Mandatory = $false)]
        [string]$SourceUrl,

        [Parameter(Mandatory = $false)]
        [string]$WikiUrl,

        [Parameter(Mandatory = $false)]
        [string]$DiscordUrl,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$DonationUrls,

        [Parameter(Mandatory = $false)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ClientSide,

        [Parameter(Mandatory = $false)]
        [ValidateSet('required', 'optional', 'unsupported')]
        [string]$ServerSide,

        [Parameter(Mandatory = $false)]
        [string]$ModerationMessage,

        [Parameter(Mandatory = $false)]
        [string]$ModerationMessageBody,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Slug', 'Title', 'Description', 'Body', 'Categories', 'AdditionalCategories', 'Status', 'RequestedStatus',
                              'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl', 'DonationUrls', 'ClientSide', 'ServerSide',
                              'ModerationMessage', 'ModerationMessageBody'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/project/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Set-ModrinthProject.ps1' 195
#Region '.\Public\Projects\Set-ModrinthProjectBulk.ps1' -1

function Set-ModrinthProjectBulk {
<#
    .SYNOPSIS
        Modifies multiple Modrinth projects at once

    .DESCRIPTION
        The Set-ModrinthProjectBulk cmdlet bulk-edits the categories, donation links, & external
        links of multiple projects with a single request

        Only the parameters that are used are sent, all other properties of the projects are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Ids
        The IDs and/or slugs of the projects

    .PARAMETER Categories
        Set all of the categories to the categories specified here

    .PARAMETER AddCategories
        Add all of the categories specified here

    .PARAMETER RemoveCategories
        Remove all of the categories specified here

    .PARAMETER AdditionalCategories
        Set all of the additional categories to the categories specified here

    .PARAMETER AddAdditionalCategories
        Add all of the additional categories specified here

    .PARAMETER RemoveAdditionalCategories
        Remove all of the additional categories specified here

    .PARAMETER DonationUrls
        Set all of the donation links to the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link, such as
        @{ id = 'patreon'; platform = 'Patreon'; url = 'https://www.patreon.com/my_user' }

    .PARAMETER AddDonationUrls
        Add all of the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link

    .PARAMETER RemoveDonationUrls
        Remove all of the donation links specified here

        Each item is a hashtable with the id, platform, & url of the donation link

    .PARAMETER IssuesUrl
        An optional link to where to submit bugs or issues with the projects

    .PARAMETER SourceUrl
        An optional link to the source code of the projects

    .PARAMETER WikiUrl
        An optional link to the projects' wiki page or other relevant information

    .PARAMETER DiscordUrl
        An optional invite link to the projects' discord

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ issues_url = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthProjectBulk -Ids 'AABBCCDD', 'EEFFGGHH' -AddCategories 'technology'

        Adds the technology category to both projects after asking for confirmation

    .EXAMPLE
        Set-ModrinthProjectBulk -Ids 'my_project', 'my_other_project' -AdditionalProperty @{ discord_url = $null } -Confirm:$false

        Removes the discord link of both projects without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/projects
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectBulk.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProjectBulk')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Categories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AddCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$RemoveCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$AddAdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$RemoveAdditionalCategories,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$DonationUrls,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$AddDonationUrls,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$RemoveDonationUrls,

        [Parameter(Mandatory = $false)]
        [string]$IssuesUrl,

        [Parameter(Mandatory = $false)]
        [string]$SourceUrl,

        [Parameter(Mandatory = $false)]
        [string]$WikiUrl,

        [Parameter(Mandatory = $false)]
        [string]$DiscordUrl,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Categories', 'AddCategories', 'RemoveCategories', 'AdditionalCategories', 'AddAdditionalCategories',
                              'RemoveAdditionalCategories', 'DonationUrls', 'AddDonationUrls', 'RemoveDonationUrls',
                              'IssuesUrl', 'SourceUrl', 'WikiUrl', 'DiscordUrl'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Projects [ $($Ids -join ', ') ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/projects' -QueryParameter @{ ids = $Ids } -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Projects\Set-ModrinthProjectBulk.ps1' 166
#Region '.\Public\Projects\Set-ModrinthProjectIcon.ps1' -1

function Set-ModrinthProjectIcon {
<#
    .SYNOPSIS
        Changes the icon of a Modrinth project

    .DESCRIPTION
        The Set-ModrinthProjectIcon cmdlet uploads an image file as the icon of a project

        The image extension is read from the file name & must be one of:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER Id
        The ID or slug of the project

    .PARAMETER Path
        The path of the image file to upload

    .EXAMPLE
        Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.png

        Uploads icon.png as the icon of the project my_project after asking for confirmation

    .EXAMPLE
        Set-ModrinthProjectIcon -Id 'my_project' -Path .\icon.webp -Confirm:$false

        Uploads icon.webp as the icon of the project my_project without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/project/{id|slug}/icon
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Set-ModrinthProjectIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthProjectIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    process {

        $Image = Get-ModrinthImageFile -Path $Path

        if ($PSCmdlet.ShouldProcess("Project [ $Id ]", "Change the icon to [ $Path ]")) {

            $RequestParams = @{
                Method          = 'PATCH'
                ResourceUri     = "/project/$([System.Uri]::EscapeDataString($Id))/icon"
                QueryParameter  = @{ ext = $Image.Extension }
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
#EndRegion '.\Public\Projects\Set-ModrinthProjectIcon.ps1' 72
#Region '.\Public\Tags\Get-ModrinthTagCategory.ps1' -1

function Get-ModrinthTagCategory {
<#
    .SYNOPSIS
        Gets the Modrinth categories

    .DESCRIPTION
        The Get-ModrinthTagCategory cmdlet gets an array of categories, their icons,
        & the project types that they are applicable to

        A token is not required

    .EXAMPLE
        Get-ModrinthTagCategory

        Returns all categories

    .EXAMPLE
        Get-ModrinthTagCategory | Where-Object { $_.project_type -eq 'mod' }

        Returns the categories that are applicable to mods

    .NOTES
        Endpoint : GET /v2/tag/category

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagCategory.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagCategory')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/category'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagCategory.ps1' 40
#Region '.\Public\Tags\Get-ModrinthTagDonationPlatform.ps1' -1

function Get-ModrinthTagDonationPlatform {
<#
    .SYNOPSIS
        Gets the Modrinth donation platforms

    .DESCRIPTION
        The Get-ModrinthTagDonationPlatform cmdlet gets an array of donation platforms,
        the short identifier & the name of each platform

        A token is not required

    .EXAMPLE
        Get-ModrinthTagDonationPlatform

        Returns all donation platforms

    .NOTES
        Endpoint : GET /v2/tag/donation_platform

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagDonationPlatform.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagDonationPlatform')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/donation_platform'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagDonationPlatform.ps1' 35
#Region '.\Public\Tags\Get-ModrinthTagGameVersion.ps1' -1

function Get-ModrinthTagGameVersion {
<#
    .SYNOPSIS
        Gets the Modrinth game versions

    .DESCRIPTION
        The Get-ModrinthTagGameVersion cmdlet gets an array of game versions & information about them,
        the version type, the release date, & whether it is a major version

        A token is not required

    .EXAMPLE
        Get-ModrinthTagGameVersion

        Returns all game versions

    .EXAMPLE
        Get-ModrinthTagGameVersion | Where-Object { $_.version_type -eq 'release' -and $_.major }

        Returns the major release game versions

    .NOTES
        Endpoint : GET /v2/tag/game_version

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagGameVersion.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagGameVersion')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/game_version'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagGameVersion.ps1' 40
#Region '.\Public\Tags\Get-ModrinthTagLicense.ps1' -1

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
#EndRegion '.\Public\Tags\Get-ModrinthTagLicense.ps1' 60
#Region '.\Public\Tags\Get-ModrinthTagLoader.ps1' -1

function Get-ModrinthTagLoader {
<#
    .SYNOPSIS
        Gets the Modrinth loaders

    .DESCRIPTION
        The Get-ModrinthTagLoader cmdlet gets an array of loaders, their icons,
        & the project types that they support

        A token is not required

    .EXAMPLE
        Get-ModrinthTagLoader

        Returns all loaders

    .EXAMPLE
        Get-ModrinthTagLoader | Where-Object { $_.supported_project_types -contains 'modpack' }

        Returns the loaders that support modpacks

    .NOTES
        Endpoint : GET /v2/tag/loader

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLoader.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagLoader')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/loader'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagLoader.ps1' 40
#Region '.\Public\Tags\Get-ModrinthTagProjectType.ps1' -1

function Get-ModrinthTagProjectType {
<#
    .SYNOPSIS
        Gets the Modrinth project types

    .DESCRIPTION
        The Get-ModrinthTagProjectType cmdlet gets an array of valid project types,
        such as mod, modpack, resourcepack, & shader

        A token is not required

    .EXAMPLE
        Get-ModrinthTagProjectType

        Returns all project types

    .NOTES
        Endpoint : GET /v2/tag/project_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagProjectType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagProjectType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/project_type'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagProjectType.ps1' 35
#Region '.\Public\Tags\Get-ModrinthTagReportType.ps1' -1

function Get-ModrinthTagReportType {
<#
    .SYNOPSIS
        Gets the Modrinth report types

    .DESCRIPTION
        The Get-ModrinthTagReportType cmdlet gets an array of valid report types,
        such as spam, copyright, inappropriate, malicious, name-squatting, & other

        A token is not required

    .EXAMPLE
        Get-ModrinthTagReportType

        Returns all report types

    .NOTES
        Endpoint : GET /v2/tag/report_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagReportType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagReportType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/report_type'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagReportType.ps1' 35
#Region '.\Public\Tags\Get-ModrinthTagSideType.ps1' -1

function Get-ModrinthTagSideType {
<#
    .SYNOPSIS
        Gets the Modrinth side types

    .DESCRIPTION
        The Get-ModrinthTagSideType cmdlet gets an array of valid side types,
        such as required, optional, unsupported, & unknown

        A token is not required

    .EXAMPLE
        Get-ModrinthTagSideType

        Returns all side types

    .NOTES
        Endpoint : GET /v2/tag/side_type

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagSideType.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthTagSideType')]
    param ()

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri '/tag/side_type'

    }

}
#EndRegion '.\Public\Tags\Get-ModrinthTagSideType.ps1' 35
#Region '.\Public\Teams\Get-ModrinthTeamMember.ps1' -1

function Get-ModrinthTeamMember {
<#
    .SYNOPSIS
        Gets the members of one or more Modrinth teams

    .DESCRIPTION
        The Get-ModrinthTeamMember cmdlet gets the team members of a project, the members
        of a team by the team ID, or the members of multiple teams at once

        The ByProject & Multiple parameter sets do not require a token, but it is sent when it is set
        so that the members that the token can access are returned

        The ByTeam parameter set requires a token with the PROJECT_READ scope

    .PARAMETER ProjectId
        The ID or slug of the project

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER TeamIds
        The IDs of the teams

        An array of team members is returned for each team

    .EXAMPLE
        Get-ModrinthTeamMember -ProjectId 'sodium'

        Returns the team members of the project sodium

    .EXAMPLE
        'sodium', 'lithium' | Get-ModrinthTeamMember

        Returns the team members of both projects, one request is made for each project

    .EXAMPLE
        Get-ModrinthTeamMember -TeamId 'MMNNOOPP'

        Returns the members of the team MMNNOOPP

    .EXAMPLE
        Get-ModrinthTeamMember -TeamIds 'MMNNOOPP', 'QQRRSSTT'

        Returns the members of both teams with a single request

    .NOTES
        Endpoint : GET /v2/project/{id|slug}/members
        Endpoint : GET /v2/team/{id}/members
        Endpoint : GET /v2/teams
        Scope    : PROJECT_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Get-ModrinthTeamMember.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ByProject')]
    [Alias('Get-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ByProject')]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByTeam')]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$TeamIds
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ByProject' { Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/members" }
            'ByTeam'    { Invoke-ModrinthRequest -Method GET -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/members" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/teams' -QueryParameter @{ ids = $TeamIds } }
        }

    }

}
#EndRegion '.\Public\Teams\Get-ModrinthTeamMember.ps1' 85
#Region '.\Public\Teams\New-ModrinthTeamJoin.ps1' -1

function New-ModrinthTeamJoin {
<#
    .SYNOPSIS
        Joins a Modrinth team

    .DESCRIPTION
        The New-ModrinthTeamJoin cmdlet accepts the pending invite of the user of the token to a team

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .EXAMPLE
        New-ModrinthTeamJoin -TeamId 'MMNNOOPP'

        Accepts the invite to the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        (Get-ModrinthProject -Id 'my_project').team | New-ModrinthTeamJoin -Confirm:$false

        Accepts the invite to the team of the project my_project without asking for confirmation

    .NOTES
        Endpoint : POST /v2/team/{id}/join
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamJoin.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthTeamJoin')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId
    )

    process {

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", 'Accept the invite & join the team')) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/join" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Teams\New-ModrinthTeamJoin.ps1' 49
#Region '.\Public\Teams\New-ModrinthTeamMember.ps1' -1

function New-ModrinthTeamMember {
<#
    .SYNOPSIS
        Adds a user to a Modrinth team

    .DESCRIPTION
        The New-ModrinthTeamMember cmdlet invites a user to a team. The user must accept the
        invite (see New-ModrinthTeamJoin) to become a member of the team

        The user must be identified by its ID, usernames cannot be used

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID of the user to add, usernames cannot be used

    .EXAMPLE
        New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH'

        Adds the user EEFFGGHH to the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        New-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId (Get-ModrinthUser -Id 'my_user').id -Confirm:$false

        Adds the user my_user to the team MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : POST /v2/team/{id}/members
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/New-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'UserId'

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Add the user [ $UserId ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/members" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Teams\New-ModrinthTeamMember.ps1' 61
#Region '.\Public\Teams\Remove-ModrinthTeamMember.ps1' -1

function Remove-ModrinthTeamMember {
<#
    .SYNOPSIS
        Removes a member from a Modrinth team

    .DESCRIPTION
        The Remove-ModrinthTeamMember cmdlet removes a member from a team

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID or username of the user

    .EXAMPLE
        Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user'

        Removes the user my_user from the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        Remove-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH' -Confirm:$false

        Removes the user EEFFGGHH from the team MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/team/{id}/members/{id|username}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Remove-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Remove the member [ $UserId ]")) {
            $ResourceUri = "/team/$([System.Uri]::EscapeDataString($TeamId))/members/$([System.Uri]::EscapeDataString($UserId))"
            Invoke-ModrinthRequest -Method DELETE -ResourceUri $ResourceUri -Authentication Required
        }

    }

}
#EndRegion '.\Public\Teams\Remove-ModrinthTeamMember.ps1' 57
#Region '.\Public\Teams\Set-ModrinthTeamMember.ps1' -1

function Set-ModrinthTeamMember {
<#
    .SYNOPSIS
        Modifies a member of a Modrinth team

    .DESCRIPTION
        The Set-ModrinthTeamMember cmdlet modifies the role, permissions, payouts split,
        or ordering of a member of a team

        Only the parameters that are used are sent, all other properties of the member are not changed

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID or username of the user

    .PARAMETER Role
        The role of the member, such as Contributor

    .PARAMETER Permissions
        The permissions of the member in bitfield format

        In order from the first to the tenth bit, the bits are:
        UPLOAD_VERSION (1), DELETE_VERSION (2), EDIT_DETAILS (4), EDIT_BODY (8), MANAGE_INVITES (16),
        REMOVE_MEMBER (32), EDIT_MEMBER (64), DELETE_PROJECT (128), VIEW_ANALYTICS (256), VIEW_PAYOUTS (512)

    .PARAMETER PayoutsSplit
        The split of the payouts that goes to the member. The proportion of the payouts that
        the member gets is its split divided by the sum of the splits of all members

    .PARAMETER Ordering
        The order of the member

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a parameter

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -Role 'Contributor' -Permissions 127

        Changes the role & permissions of the user my_user in the team MMNNOOPP after asking for confirmation

    .EXAMPLE
        Set-ModrinthTeamMember -TeamId 'MMNNOOPP' -UserId 'my_user' -PayoutsSplit 50 -Confirm:$false

        Changes the payouts split of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/team/{id}/members/{id|username}
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamMember.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthTeamMember')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId,

        [Parameter(Mandatory = $false)]
        [string]$Role,

        [Parameter(Mandatory = $false)]
        [int64]$Permissions,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$PayoutsSplit,

        [Parameter(Mandatory = $false)]
        [int]$Ordering,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Role', 'Permissions', 'PayoutsSplit', 'Ordering'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ] member [ $UserId ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            $ResourceUri = "/team/$([System.Uri]::EscapeDataString($TeamId))/members/$([System.Uri]::EscapeDataString($UserId))"
            Invoke-ModrinthRequest -Method PATCH -ResourceUri $ResourceUri -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Teams\Set-ModrinthTeamMember.ps1' 107
#Region '.\Public\Teams\Set-ModrinthTeamOwner.ps1' -1

function Set-ModrinthTeamOwner {
<#
    .SYNOPSIS
        Transfers the ownership of a Modrinth team to another user

    .DESCRIPTION
        The Set-ModrinthTeamOwner cmdlet transfers the ownership of a team to another
        user, the new owner must be identified by its ID

        Requires a token with the PROJECT_WRITE scope

    .PARAMETER TeamId
        The ID of the team

    .PARAMETER UserId
        The ID of the new owner

    .EXAMPLE
        Set-ModrinthTeamOwner -TeamId 'MMNNOOPP' -UserId 'EEFFGGHH'

        Transfers the ownership of the team MMNNOOPP to the user EEFFGGHH after asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/team/{id}/owner
        Scope    : PROJECT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Teams/Set-ModrinthTeamOwner.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthTeamOwner')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$TeamId,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$UserId
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'UserId'

        if ($PSCmdlet.ShouldProcess("Team [ $TeamId ]", "Transfer the ownership to the user [ $UserId ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/team/$([System.Uri]::EscapeDataString($TeamId))/owner" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Teams\Set-ModrinthTeamOwner.ps1' 54
#Region '.\Public\Threads\Get-ModrinthReport.ps1' -1

function Get-ModrinthReport {
<#
    .SYNOPSIS
        Gets one or more Modrinth reports

    .DESCRIPTION
        The Get-ModrinthReport cmdlet gets the open reports of the user of the token,
        gets a report by its ID, or gets multiple reports at once by their IDs

        Requires a token with the REPORT_READ scope

    .PARAMETER Count
        The maximum number of open reports to return

    .PARAMETER Id
        The ID of the report

    .PARAMETER Ids
        The IDs of the reports

    .EXAMPLE
        Get-ModrinthReport

        Returns the open reports of the user of the token

    .EXAMPLE
        Get-ModrinthReport -Count 100

        Returns up to 100 open reports of the user of the token

    .EXAMPLE
        Get-ModrinthReport -Id 'RRSSTTUU'

        Returns the report with the ID RRSSTTUU

    .EXAMPLE
        Get-ModrinthReport -Ids 'RRSSTTUU', 'VVWWXXYY'

        Returns both reports with a single request

    .NOTES
        Endpoint : GET /v2/report
        Endpoint : GET /v2/report/{id}
        Endpoint : GET /v2/reports
        Scope    : REPORT_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthReport.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Open')]
    [Alias('Get-LabrinthReport')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Open')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Count,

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
            'Open' {
                $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Count'
                Invoke-ModrinthRequest -Method GET -ResourceUri '/report' -QueryParameter $QueryParameter -Authentication Required
            }
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/report/$([System.Uri]::EscapeDataString($Id))" -Authentication Required }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/reports' -QueryParameter @{ ids = $Ids } -Authentication Required }
        }

    }

}
#EndRegion '.\Public\Threads\Get-ModrinthReport.ps1' 83
#Region '.\Public\Threads\Get-ModrinthThread.ps1' -1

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
#EndRegion '.\Public\Threads\Get-ModrinthThread.ps1' 66
#Region '.\Public\Threads\New-ModrinthReport.ps1' -1

function New-ModrinthReport {
<#
    .SYNOPSIS
        Reports a Modrinth project, user, or version

    .DESCRIPTION
        The New-ModrinthReport cmdlet brings a project, user, or version to the
        attention of the moderators by reporting it

        The valid report types are returned by the GET /v2/tag/report_type endpoint

        Requires a token with the REPORT_CREATE scope

    .PARAMETER ReportType
        The type of the report being sent, such as copyright

    .PARAMETER ItemId
        The ID of the item (project, version, or user) being reported

    .PARAMETER ItemType
        The type of the item being reported

        Allowed values:
        'project', 'user', 'version'

    .PARAMETER Body
        The extended explanation of the report (markdown)

    .EXAMPLE
        New-ModrinthReport -ReportType 'copyright' -ItemId 'EEFFGGHH' -ItemType project -Body 'This is a reupload of my mod, AABBCCDD!'

        Reports the project EEFFGGHH for copyright after asking for confirmation & returns the report

    .NOTES
        Endpoint : POST /v2/report
        Scope    : REPORT_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthReport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthReport')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ReportType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ItemId,

        [Parameter(Mandatory = $true)]
        [ValidateSet('project', 'user', 'version')]
        [string]$ItemType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Body
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'ReportType', 'ItemId', 'ItemType', 'Body'

        if ($PSCmdlet.ShouldProcess("$ItemType [ $ItemId ]", "Report as [ $ReportType ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri '/report' -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Threads\New-ModrinthReport.ps1' 73
#Region '.\Public\Threads\New-ModrinthThreadMessage.ps1' -1

function New-ModrinthThreadMessage {
<#
    .SYNOPSIS
        Sends a message to a Modrinth thread

    .DESCRIPTION
        The New-ModrinthThreadMessage cmdlet sends a message to a thread, such as the
        moderation thread of a project or a report

        The fields of the message vary by message type, only the fields that apply to the
        text type (Body, Private, & ReplyingTo) are needed to send a text message. The type
        is always sent & defaults to text

        Requires a token with the THREAD_WRITE scope

    .PARAMETER Id
        The ID of the thread

    .PARAMETER Type
        The type of the message

        Allowed values:
        'status_change', 'text', 'thread_closure', 'deleted'

    .PARAMETER Body
        The text of the message (markdown), only used by the text type

    .PARAMETER Private
        Whether the message is only visible to moderators, only used by the text type

    .PARAMETER ReplyingTo
        The ID of the message that this message replies to, only used by the text type

    .PARAMETER OldStatus
        The old status of the project, only used by the status_change type

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER NewStatus
        The new status of the project, only used by the status_change type

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ replying_to = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'This is the text of the message.'

        Sends a text message to the thread QQRRSSTT after asking for confirmation & returns the thread

    .EXAMPLE
        New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'Thanks!' -ReplyingTo 'SSTTUUVV' -Confirm:$false

        Sends a text message that replies to the message SSTTUUVV without asking for confirmation

    .NOTES
        Endpoint : POST /v2/thread/{id}
        Scope    : THREAD_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthThreadMessage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthThreadMessage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateSet('status_change', 'text', 'thread_closure', 'deleted')]
        [string]$Type = 'text',

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [bool]$Private,

        [Parameter(Mandatory = $false)]
        [string]$ReplyingTo,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$OldStatus,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$NewStatus,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Body', 'Private', 'ReplyingTo', 'OldStatus', 'NewStatus'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        # The type is required by the API, so its default value is always sent
        $RequestBody['type'] = $Type

        if ($PSCmdlet.ShouldProcess("Thread [ $Id ]", "Send a [ $Type ] message")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/thread/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Threads\New-ModrinthThreadMessage.ps1' 121
#Region '.\Public\Threads\Remove-ModrinthThreadMessage.ps1' -1

function Remove-ModrinthThreadMessage {
<#
    .SYNOPSIS
        Deletes a Modrinth thread message

    .DESCRIPTION
        The Remove-ModrinthThreadMessage cmdlet deletes a message of a thread

        Requires a token with the THREAD_WRITE scope

    .PARAMETER Id
        The ID of the message

    .EXAMPLE
        Remove-ModrinthThreadMessage -Id 'IIJJKKLL'

        Deletes the message IIJJKKLL after asking for confirmation

    .EXAMPLE
        Remove-ModrinthThreadMessage -Id 'IIJJKKLL' -Confirm:$false

        Deletes the message IIJJKKLL without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/message/{id}
        Scope    : THREAD_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Remove-ModrinthThreadMessage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthThreadMessage')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Message [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/message/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Threads\Remove-ModrinthThreadMessage.ps1' 49
#Region '.\Public\Threads\Set-ModrinthReport.ps1' -1

function Set-ModrinthReport {
<#
    .SYNOPSIS
        Modifies a Modrinth report

    .DESCRIPTION
        The Set-ModrinthReport cmdlet modifies the contents of a report or closes/reopens it

        Only the parameters that are used are sent, all other properties of the report are not changed

        Requires a token with the REPORT_WRITE scope

    .PARAMETER Id
        The ID of the report

    .PARAMETER Body
        The contents of the report (markdown)

    .PARAMETER Closed
        Whether the report (& its thread) should be closed

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a parameter

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthReport -Id 'RRSSTTUU' -Body 'This is the updated explanation of the report'

        Changes the contents of the report RRSSTTUU after asking for confirmation

    .EXAMPLE
        Set-ModrinthReport -Id 'RRSSTTUU' -Closed $true -Confirm:$false

        Closes the report RRSSTTUU without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/report/{id}
        Scope    : REPORT_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Set-ModrinthReport.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthReport')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [bool]$Closed,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $RequestBody = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Body', 'Closed' -InputObject $AdditionalProperty

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Report [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/report/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Threads\Set-ModrinthReport.ps1' 75
#Region '.\Public\Users\Get-ModrinthUser.ps1' -1

function Get-ModrinthUser {
<#
    .SYNOPSIS
        Gets one or more Modrinth users

    .DESCRIPTION
        The Get-ModrinthUser cmdlet gets the user of the token, gets a user by
        its ID or username, or gets multiple users at once by their IDs

        The Authenticated parameter set (the default) returns the user that owns the token &
        requires a token with the USER_READ scope

        The ById & Multiple parameter sets do not require a token, but it is sent when it is set

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Ids
        The IDs of the users

    .EXAMPLE
        Get-ModrinthUser

        Returns the user that owns the token

    .EXAMPLE
        Get-ModrinthUser -Id 'my_user'

        Returns the user with the username my_user

    .EXAMPLE
        'my_user', 'EEFFGGHH' | Get-ModrinthUser

        Returns both users, one request is made for each user

    .EXAMPLE
        Get-ModrinthUser -Ids 'AABBCCDD', 'EEFFGGHH'

        Returns both users with a single request

    .NOTES
        Endpoint : GET /v2/user
        Endpoint : GET /v2/user/{id|username}
        Endpoint : GET /v2/users
        Scope    : USER_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUser.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Authenticated')]
    [Alias('Get-LabrinthUser')]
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
            'Authenticated' { Invoke-ModrinthRequest -Method GET -ResourceUri '/user' -Authentication Required }
            'ById'          { Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'      { Invoke-ModrinthRequest -Method GET -ResourceUri '/users' -QueryParameter @{ ids = $Ids } }
        }

    }

}
#EndRegion '.\Public\Users\Get-ModrinthUser.ps1' 76
#Region '.\Public\Users\Get-ModrinthUserFollowedProject.ps1' -1

function Get-ModrinthUserFollowedProject {
<#
    .SYNOPSIS
        Gets the projects that a Modrinth user follows

    .DESCRIPTION
        The Get-ModrinthUserFollowedProject cmdlet gets the projects that a user follows

        Requires a token with the USER_READ scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserFollowedProject -Id 'my_user'

        Returns the projects that the user my_user follows

    .EXAMPLE
        (Get-ModrinthUser).id | Get-ModrinthUserFollowedProject

        Returns the projects that the user of the token follows

    .NOTES
        Endpoint : GET /v2/user/{id|username}/follows
        Scope    : USER_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserFollowedProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserFollowedProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/follows" -Authentication Required

    }

}
#EndRegion '.\Public\Users\Get-ModrinthUserFollowedProject.ps1' 47
#Region '.\Public\Users\Get-ModrinthUserPayout.ps1' -1

function Get-ModrinthUserPayout {
<#
    .SYNOPSIS
        Gets the payout history of a Modrinth user

    .DESCRIPTION
        The Get-ModrinthUserPayout cmdlet gets the payout history of a user

        Requires a token with the PAYOUTS_READ scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserPayout -Id 'my_user'

        Returns the payout history of the user my_user

    .EXAMPLE
        (Get-ModrinthUser).id | Get-ModrinthUserPayout

        Returns the payout history of the user of the token

    .NOTES
        Endpoint : GET /v2/user/{id|username}/payouts
        Scope    : PAYOUTS_READ

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserPayout.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserPayout')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/payouts" -Authentication Required

    }

}
#EndRegion '.\Public\Users\Get-ModrinthUserPayout.ps1' 47
#Region '.\Public\Users\Get-ModrinthUserProject.ps1' -1

function Get-ModrinthUserProject {
<#
    .SYNOPSIS
        Gets the projects of a Modrinth user

    .DESCRIPTION
        The Get-ModrinthUserProject cmdlet gets the projects of a user

        A token is not required, but it is sent when it is set so that
        private & draft projects that the token can access are returned

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Get-ModrinthUserProject -Id 'my_user'

        Returns the projects of the user my_user

    .EXAMPLE
        'my_user', 'EEFFGGHH' | Get-ModrinthUserProject

        Returns the projects of both users, one request is made for each user

    .NOTES
        Endpoint : GET /v2/user/{id|username}/projects

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUserProject.html
#>

    [CmdletBinding()]
    [Alias('Get-LabrinthUserProject')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        Invoke-ModrinthRequest -Method GET -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/projects"

    }

}
#EndRegion '.\Public\Users\Get-ModrinthUserProject.ps1' 47
#Region '.\Public\Users\New-ModrinthUserPayout.ps1' -1

function New-ModrinthUserPayout {
<#
    .SYNOPSIS
        Withdraws the payout balance of a Modrinth user to PayPal or Venmo

    .DESCRIPTION
        The New-ModrinthUserPayout cmdlet withdraws an amount of the payout balance of a user
        to the payout wallet (PayPal or Venmo) of the user

        WARNING: This is a financial operation that moves real money. Certain amounts get
        withheld for fees. Do not use this cmdlet without first acknowledging the warnings on
        the corresponding withdrawal page of the Modrinth website

        Confirmation is always asked unless -Confirm:$false is used

        Requires a token with the PAYOUTS_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Amount
        The amount to withdraw

    .EXAMPLE
        New-ModrinthUserPayout -Id 'my_user' -Amount 10

        Withdraws 10 from the payout balance of the user my_user to the payout wallet after asking for confirmation

    .EXAMPLE
        New-ModrinthUserPayout -Id 'my_user' -Amount 10 -WhatIf

        Shows what would happen without withdrawing anything

    .NOTES
        Endpoint : POST /v2/user/{id|username}/payouts
        Scope    : PAYOUTS_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/New-ModrinthUserPayout.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthUserPayout')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$Amount
    )

    process {

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Amount'

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Withdraw [ $Amount ] from the payout balance to the payout wallet (fees may apply, see the Modrinth website)")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/payouts" -QueryParameter $QueryParameter -Authentication Required
        }

    }

}
#EndRegion '.\Public\Users\New-ModrinthUserPayout.ps1' 65
#Region '.\Public\Users\Remove-ModrinthUserIcon.ps1' -1

function Remove-ModrinthUserIcon {
<#
    .SYNOPSIS
        Removes the avatar of a Modrinth user

    .DESCRIPTION
        The Remove-ModrinthUserIcon cmdlet removes the avatar (icon) of a user

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .EXAMPLE
        Remove-ModrinthUserIcon -Id 'my_user'

        Removes the avatar of the user my_user after asking for confirmation

    .EXAMPLE
        Remove-ModrinthUserIcon -Id 'my_user' -Confirm:$false

        Removes the avatar of the user my_user without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/user/{id|username}/icon
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Remove-ModrinthUserIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthUserIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", 'Remove the avatar')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))/icon" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Users\Remove-ModrinthUserIcon.ps1' 49
#Region '.\Public\Users\Set-ModrinthUser.ps1' -1

function Set-ModrinthUser {
<#
    .SYNOPSIS
        Modifies a Modrinth user

    .DESCRIPTION
        The Set-ModrinthUser cmdlet modifies the properties of a user

        Only the parameters that are used are sent, all other properties of the user are not changed

        The OpenAPI spec lists username as a required property of the request body, but this is a
        partial update so -Username is optional & is only sent when it is used. If the API rejects
        a request without a username, use -Username with the current username of the user

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Username
        The username of the user

    .PARAMETER Name
        The display name of the user

        Use -AdditionalProperty @{ name = $null } to remove the display name

    .PARAMETER Email
        The email of the user

        Use -AdditionalProperty @{ email = $null } to remove the email

    .PARAMETER Bio
        A description of the user

    .PARAMETER PayoutData
        The payout data of the user, a hashtable with any of the keys payout_wallet,
        payout_wallet_type, & payout_address, such as
        @{ payout_wallet = 'paypal'; payout_wallet_type = 'email'; payout_address = 'support@modrinth.com' }

        payout_wallet allowed values: 'paypal', 'venmo'
        payout_wallet_type allowed values: 'email', 'phone', 'user_handle'

        The payout balance cannot be modified

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ name = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthUser -Id 'my_user' -Bio 'My short biography'

        Changes the bio of the user my_user after asking for confirmation

    .EXAMPLE
        Set-ModrinthUser -Id 'my_user' -Name 'My User' -Confirm:$false

        Changes the display name of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/user/{id|username}
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUser.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthUser')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Username,

        [Parameter(Mandatory = $false)]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [string]$Email,

        [Parameter(Mandatory = $false)]
        [string]$Bio,

        [Parameter(Mandatory = $false)]
        [hashtable]$PayoutData,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Username', 'Name', 'Email', 'Bio', 'PayoutData'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/user/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Users\Set-ModrinthUser.ps1' 115
#Region '.\Public\Users\Set-ModrinthUserIcon.ps1' -1

function Set-ModrinthUserIcon {
<#
    .SYNOPSIS
        Changes the avatar of a Modrinth user

    .DESCRIPTION
        The Set-ModrinthUserIcon cmdlet uploads an image file as the avatar (icon) of a user

        The image extension is read from the file name & must be one of:
        png, jpg, jpeg, bmp, gif, webp, svg, svgz, or rgb

        The new avatar may be up to 2MiB in size

        Requires a token with the USER_WRITE scope

    .PARAMETER Id
        The ID or username of the user

    .PARAMETER Path
        The path of the image file to upload

    .EXAMPLE
        Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.png

        Uploads avatar.png as the avatar of the user my_user after asking for confirmation

    .EXAMPLE
        Set-ModrinthUserIcon -Id 'my_user' -Path .\avatar.webp -Confirm:$false

        Uploads avatar.webp as the avatar of the user my_user without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/user/{id|username}/icon
        Scope    : USER_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Users/Set-ModrinthUserIcon.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthUserIcon')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    process {

        $Image = Get-ModrinthImageFile -Path $Path

        if ($PSCmdlet.ShouldProcess("User [ $Id ]", "Change the avatar to [ $Path ]")) {

            $RequestParams = @{
                Method          = 'PATCH'
                ResourceUri     = "/user/$([System.Uri]::EscapeDataString($Id))/icon"
                RawBody         = $Image.Bytes
                ContentType     = $Image.ContentType
                Authentication  = 'Required'
            }

            Invoke-ModrinthRequest @RequestParams

        }

    }

}
#EndRegion '.\Public\Users\Set-ModrinthUserIcon.ps1' 73
#Region '.\Public\VersionFiles\Get-ModrinthVersionFile.ps1' -1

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
#EndRegion '.\Public\VersionFiles\Get-ModrinthVersionFile.ps1' 69
#Region '.\Public\VersionFiles\New-ModrinthVersionFileLookup.ps1' -1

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
#EndRegion '.\Public\VersionFiles\New-ModrinthVersionFileLookup.ps1' 72
#Region '.\Public\VersionFiles\New-ModrinthVersionFileUpdate.ps1' -1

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
#EndRegion '.\Public\VersionFiles\New-ModrinthVersionFileUpdate.ps1' 114
#Region '.\Public\VersionFiles\Remove-ModrinthVersionFile.ps1' -1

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
#EndRegion '.\Public\VersionFiles\Remove-ModrinthVersionFile.ps1' 71
#Region '.\Public\Versions\Get-ModrinthVersion.ps1' -1

function Get-ModrinthVersion {
<#
    .SYNOPSIS
        Gets one or more Modrinth versions

    .DESCRIPTION
        The Get-ModrinthVersion cmdlet gets a version by its ID, gets multiple versions at once
        by their IDs, lists the versions of a project, or gets a version of a project by its
        ID or version number

        When a version number matches multiple versions of a project, only the oldest
        matching version is returned

        A token is not required, but it is sent when it is set so that
        private & draft versions that the token can access are returned

    .PARAMETER Id
        The ID of the version

    .PARAMETER Ids
        The IDs of the versions

    .PARAMETER ProjectId
        The ID or slug of the project

    .PARAMETER Loaders
        The types of loaders to filter for, such as fabric

    .PARAMETER GameVersions
        The game versions to filter for, such as 1.20.1

    .PARAMETER Featured
        Filters for featured ($true) or non-featured ($false) versions only

    .PARAMETER IncludeChangelog
        Includes the changelog of each version in the response

        The API includes the changelog by default, $false is highly recommended
        unless the changelog of every version is needed

    .PARAMETER VersionNumber
        The version ID or version number

    .EXAMPLE
        Get-ModrinthVersion -Id 'IIJJKKLL'

        Returns the version with the ID IIJJKKLL

    .EXAMPLE
        Get-ModrinthVersion -Ids 'IIJJKKLL', 'MMNNOOPP'

        Returns both versions with a single request

    .EXAMPLE
        Get-ModrinthVersion -ProjectId 'sodium' -Loaders 'fabric' -GameVersions '1.20.1' -IncludeChangelog $false

        Returns the Fabric versions of the project sodium for Minecraft 1.20.1 without their changelogs

    .EXAMPLE
        Get-ModrinthVersion -ProjectId 'sodium' -VersionNumber 'mc1.20.1-0.5.3'

        Returns the version of the project sodium with the version number mc1.20.1-0.5.3

    .NOTES
        Endpoint : GET /v2/version/{id}
        Endpoint : GET /v2/versions
        Endpoint : GET /v2/project/{id|slug}/version
        Endpoint : GET /v2/project/{id|slug}/version/{id|number}

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Get-ModrinthVersion.html
#>

    [CmdletBinding(DefaultParameterSetName = 'ById')]
    [Alias('Get-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true, ParameterSetName = 'Multiple')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByProject')]
        [Parameter(Mandatory = $true, ParameterSetName = 'ByProjectVersion')]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [bool]$Featured,

        [Parameter(Mandatory = $false, ParameterSetName = 'ByProject')]
        [bool]$IncludeChangelog,

        [Parameter(Mandatory = $true, ParameterSetName = 'ByProjectVersion')]
        [ValidateNotNullOrEmpty()]
        [string]$VersionNumber
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        switch ($PSCmdlet.ParameterSetName) {
            'ById'      { Invoke-ModrinthRequest -Method GET -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" }
            'Multiple'  { Invoke-ModrinthRequest -Method GET -ResourceUri '/versions' -QueryParameter @{ ids = $Ids } }
            'ByProject' {
                $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Loaders', 'GameVersions', 'Featured', 'IncludeChangelog'
                Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/version" -QueryParameter $QueryParameter
            }
            'ByProjectVersion' {
                Invoke-ModrinthRequest -Method GET -ResourceUri "/project/$([System.Uri]::EscapeDataString($ProjectId))/version/$([System.Uri]::EscapeDataString($VersionNumber))"
            }
        }

    }

}
#EndRegion '.\Public\Versions\Get-ModrinthVersion.ps1' 126
#Region '.\Public\Versions\New-ModrinthVersion.ps1' -1

function New-ModrinthVersion {
<#
    .SYNOPSIS
        Creates a new version of a Modrinth project

    .DESCRIPTION
        The New-ModrinthVersion cmdlet creates a version on an existing project & uploads its files

        The request is a multipart request with a JSON data part & one part for each file.
        The part names (file0, file1, ...) are created automatically & listed in file_parts

        There must be at least one file, unless the status of the new version is draft.
        The API accepts .mrpack, .jar, .zip, & .litemod files

        Requires a token with the VERSION_CREATE scope

    .PARAMETER ProjectId
        The ID of the project this version is for

    .PARAMETER Name
        The name of this version

    .PARAMETER VersionNumber
        The version number. Ideally will follow semantic versioning

    .PARAMETER Changelog
        The changelog for this version (markdown)

    .PARAMETER Dependencies
        A list of specific versions of projects that this version depends on

        Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
        & a version_id, project_id, and/or file_name, such as
        @{ project_id = 'AANobbMI'; dependency_type = 'required' }

        By default an empty list is sent

    .PARAMETER GameVersions
        A list of versions of Minecraft that this version supports, such as 1.20.1

    .PARAMETER VersionType
        The release channel for this version

        Allowed values:
        'release', 'beta', 'alpha'

    .PARAMETER Loaders
        The mod loaders that this version supports, such as fabric or forge

    .PARAMETER Featured
        Marks the version as featured

    .PARAMETER Status
        The status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown'

    .PARAMETER RequestedStatus
        The requested status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted'

    .PARAMETER Environment
        The environment the version supports

        Allowed values:
        'client_and_server', 'client_only', 'client_only_server_optional', 'singleplayer_only', 'server_only',
        'server_only_client_optional', 'dedicated_server_only', 'client_or_server', 'client_or_server_prefers_both'

    .PARAMETER FilePath
        The paths of the files to upload

    .PARAMETER PrimaryFile
        The file name or path of the primary file, which must be one of the -FilePath files

        By default the first file is the primary file

    .PARAMETER FileTypes
        A hashtable that maps the file name of an additional file to its file type, such as
        @{ 'MyMod-1.0.0-sources.jar' = 'sources-jar' }

        Allowed file types:
        'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature'

    .PARAMETER AdditionalProperty
        A hashtable of additional properties to send in the JSON data part

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthVersion -ProjectId 'AABBCCDD' -Name 'Version 1.0.0' -VersionNumber '1.0.0' -GameVersions '1.20.1' -VersionType release -Loaders 'fabric' -FilePath .\MyMod-1.0.0.jar

        Creates version 1.0.0 of the project AABBCCDD & uploads MyMod-1.0.0.jar after asking for confirmation

    .EXAMPLE
        New-ModrinthVersion -ProjectId 'AABBCCDD' -Name '1.1.0' -VersionNumber '1.1.0' -GameVersions '1.20.1', '1.20.4' -VersionType beta -Loaders 'fabric', 'quilt' -Dependencies @{ project_id = 'P7dR8mSH'; dependency_type = 'required' } -FilePath .\MyMod-1.1.0.jar, .\MyMod-1.1.0-sources.jar -FileTypes @{ 'MyMod-1.1.0-sources.jar' = 'sources-jar' }

        Creates a beta version with a required dependency, a primary file, & a sources jar

    .NOTES
        Endpoint : POST /v2/version
        Scope    : VERSION_CREATE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ProjectId,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$VersionNumber,

        [Parameter(Mandatory = $false)]
        [string]$Changelog,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$Dependencies = @(),

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $true)]
        [ValidateSet('release', 'beta', 'alpha')]
        [string]$VersionType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false)]
        [switch]$Featured,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateSet('client_and_server', 'client_only', 'client_only_server_optional', 'singleplayer_only', 'server_only', 'server_only_client_optional', 'dedicated_server_only', 'client_or_server', 'client_or_server_prefers_both')]
        [string]$Environment,

        [Parameter(Mandatory = $false)]
        [string[]]$FilePath = @(),

        [Parameter(Mandatory = $false)]
        [string]$PrimaryFile,

        [Parameter(Mandatory = $false)]
        [hashtable]$FileTypes,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        if ($FilePath.Count -eq 0 -and $Status -ne 'draft') { throw 'At least one file is required, unless the status of the new version is draft' }

        $Files = for ($Index = 0; $Index -lt $FilePath.Count; $Index++) {
            @{ Name = "file$Index"; Path = $FilePath[$Index]; FileName = [System.IO.Path]::GetFileName($FilePath[$Index]) }
        }
        $Files = @($Files)

        $DataParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Name', 'VersionNumber', 'Changelog', 'GameVersions', 'VersionType', 'Loaders', 'Status', 'RequestedStatus', 'Environment'
            InputObject     = $AdditionalProperty
        }
        $Data = ConvertTo-ModrinthApiParameter @DataParams

        $Data['project_id']     = $ProjectId
        $Data['dependencies']   = @($Dependencies)
        $Data['featured']       = $Featured.IsPresent
        $Data['file_parts']     = [string[]]@($Files | ForEach-Object { $_.Name })

        if ($Files.Count -gt 0) {

            $Primary = $Files[0]
            if ($PrimaryFile) {
                $PrimaryName    = [System.IO.Path]::GetFileName($PrimaryFile)
                $Primary        = $Files | Where-Object { $_.FileName -eq $PrimaryName } | Select-Object -First 1
                if (-not $Primary) { throw "The primary file [ $PrimaryFile ] is not one of the -FilePath files" }
            }
            $Data['primary_file'] = $Primary.Name

        }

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

        if ($PSCmdlet.ShouldProcess("Project [ $ProjectId ]", "Create version [ $VersionNumber ] with [ $($Files.Count) ] file(s)")) {

            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File @($Files | ForEach-Object { @{ Name = $_.Name; Path = $_.Path } })

            Invoke-ModrinthRequest -Method POST -ResourceUri '/version' -RawBody $Multipart.Body -ContentType $Multipart.ContentType -Authentication Required

        }

    }

}
#EndRegion '.\Public\Versions\New-ModrinthVersion.ps1' 227
#Region '.\Public\Versions\New-ModrinthVersionFile.ps1' -1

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
#EndRegion '.\Public\Versions\New-ModrinthVersionFile.ps1' 93
#Region '.\Public\Versions\New-ModrinthVersionSchedule.ps1' -1

function New-ModrinthVersionSchedule {
<#
    .SYNOPSIS
        Schedules the release of a Modrinth version

    .DESCRIPTION
        The New-ModrinthVersionSchedule cmdlet schedules a version to change to the
        requested status at a specific time

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Id
        The ID of the version

    .PARAMETER Time
        The date & time when the requested status is applied

        The time is converted to UTC & sent in the ISO 8601 format

    .PARAMETER RequestedStatus
        The requested status when scheduling the version for release

        The API documentation shares this list with the project schedule (approved, archived,
        unlisted, private, & draft), the version status listed is also allowed because the
        API validates this value as a version status

        Allowed values:
        'listed', 'approved', 'archived', 'unlisted', 'private', 'draft'

    .EXAMPLE
        New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time (Get-Date).AddDays(1) -RequestedStatus listed

        Schedules the version IIJJKKLL to be listed in one day after asking for confirmation

    .EXAMPLE
        New-ModrinthVersionSchedule -Id 'IIJJKKLL' -Time '2030-01-01T12:00:00Z' -RequestedStatus unlisted -Confirm:$false

        Schedules the version IIJJKKLL to be unlisted at the defined time without asking for confirmation

    .NOTES
        Endpoint : POST /v2/version/{id}/schedule
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/New-ModrinthVersionSchedule.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthVersionSchedule')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $true)]
        [datetime]$Time,

        [Parameter(Mandatory = $true)]
        [ValidateSet('listed', 'approved', 'archived', 'unlisted', 'private', 'draft')]
        [string]$RequestedStatus
    )

    process {

        $RequestBody = @{
            time                = $Time.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ', [System.Globalization.CultureInfo]::InvariantCulture)
            requested_status    = $RequestedStatus
        }

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", "Schedule the status [ $RequestedStatus ] at [ $($RequestBody.time) ]")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))/schedule" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Versions\New-ModrinthVersionSchedule.ps1' 77
#Region '.\Public\Versions\Remove-ModrinthVersion.ps1' -1

function Remove-ModrinthVersion {
<#
    .SYNOPSIS
        Deletes a Modrinth version

    .DESCRIPTION
        The Remove-ModrinthVersion cmdlet deletes a version & its files

        Requires a token with the VERSION_DELETE scope

    .PARAMETER Id
        The ID of the version

    .EXAMPLE
        Remove-ModrinthVersion -Id 'IIJJKKLL'

        Deletes the version IIJJKKLL after asking for confirmation

    .EXAMPLE
        'IIJJKKLL', 'MMNNOOPP' | Remove-ModrinthVersion -Confirm:$false

        Deletes the versions IIJJKKLL & MMNNOOPP without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/version/{id}
        Scope    : VERSION_DELETE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Remove-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
#EndRegion '.\Public\Versions\Remove-ModrinthVersion.ps1' 49
#Region '.\Public\Versions\Set-ModrinthVersion.ps1' -1

function Set-ModrinthVersion {
<#
    .SYNOPSIS
        Modifies a Modrinth version

    .DESCRIPTION
        The Set-ModrinthVersion cmdlet modifies the properties of a version

        Only the parameters that are used are sent, all other properties of the version are not changed

        Requires a token with the VERSION_WRITE scope

    .PARAMETER Id
        The ID of the version

    .PARAMETER Name
        The name of this version

    .PARAMETER VersionNumber
        The version number. Ideally will follow semantic versioning

    .PARAMETER Changelog
        The changelog for this version (markdown)

    .PARAMETER Dependencies
        A list of specific versions of projects that this version depends on, this replaces all
        of the existing dependencies

        Each item is a hashtable with a dependency_type (required, optional, incompatible, or embedded)
        & a version_id, project_id, and/or file_name, such as
        @{ project_id = 'AANobbMI'; dependency_type = 'required' }

    .PARAMETER GameVersions
        A list of versions of Minecraft that this version supports, such as 1.20.1

    .PARAMETER VersionType
        The release channel for this version

        Allowed values:
        'release', 'beta', 'alpha'

    .PARAMETER Loaders
        The mod loaders that this version supports, such as fabric or forge.
        In case of resource packs, use minecraft

    .PARAMETER Featured
        Whether the version is featured or not

    .PARAMETER Status
        The status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown'

    .PARAMETER RequestedStatus
        The requested status of the version

        Allowed values:
        'listed', 'archived', 'draft', 'unlisted'

    .PARAMETER PrimaryFile
        The hash algorithm & the hash of the new primary file, such as
        'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'

    .PARAMETER FileTypes
        A list of file types to edit

        Each item is a hashtable with the algorithm & hash of the file and its file_type, such as
        @{ algorithm = 'sha1'; hash = 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'; file_type = 'sources-jar' }

        Allowed file types:
        'required-resource-pack', 'optional-resource-pack', 'sources-jar', 'dev-jar', 'javadoc-jar', 'unknown', 'signature', or $null

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ changelog = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        Set-ModrinthVersion -Id 'IIJJKKLL' -Name 'Version 1.0.1' -Changelog 'Fixed a crash'

        Changes the name & changelog of the version IIJJKKLL after asking for confirmation

    .EXAMPLE
        Set-ModrinthVersion -Id 'IIJJKKLL' -PrimaryFile 'sha1', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj' -Featured $true -Confirm:$false

        Changes the primary file of the version IIJJKKLL & features it without asking for confirmation

    .NOTES
        Endpoint : PATCH /v2/version/{id}
        Scope    : VERSION_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Versions/Set-ModrinthVersion.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Set-LabrinthVersion')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [string]$Name,

        [Parameter(Mandatory = $false)]
        [string]$VersionNumber,

        [Parameter(Mandatory = $false)]
        [string]$Changelog,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$Dependencies,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$GameVersions,

        [Parameter(Mandatory = $false)]
        [ValidateSet('release', 'beta', 'alpha')]
        [string]$VersionType,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [string[]]$Loaders,

        [Parameter(Mandatory = $false)]
        [bool]$Featured,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted', 'scheduled', 'unknown')]
        [string]$Status,

        [Parameter(Mandatory = $false)]
        [ValidateSet('listed', 'archived', 'draft', 'unlisted')]
        [string]$RequestedStatus,

        [Parameter(Mandatory = $false)]
        [ValidateCount(2, 2)]
        [string[]]$PrimaryFile,

        [Parameter(Mandatory = $false)]
        [AllowEmptyCollection()]
        [hashtable[]]$FileTypes,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Name', 'VersionNumber', 'Changelog', 'Dependencies', 'GameVersions', 'VersionType', 'Loaders', 'Featured',
                              'Status', 'RequestedStatus', 'PrimaryFile', 'FileTypes'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        if ($RequestBody.Count -eq 0) { throw 'No properties to modify were defined' }

        if ($PSCmdlet.ShouldProcess("Version [ $Id ]", "Modify [ $(($RequestBody.Keys | Sort-Object) -join ', ') ]")) {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri "/version/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
#EndRegion '.\Public\Versions\Set-ModrinthVersion.ps1' 172

