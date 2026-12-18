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
