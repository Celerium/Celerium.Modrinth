#Requires -Version 5.1
[CmdletBinding()]
param (
    [string]$ModuleName = 'Celerium.Modrinth',
    [string]$Version,
    [ValidateSet('built','notBuilt')][string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')
}

BeforeAll {
    $TestsPath = $PSScriptRoot; while ($TestsPath -and -not (Test-Path (Join-Path $TestsPath 'TestHelper.ps1'))) { $TestsPath = Split-Path $TestsPath -Parent }
    . (Join-Path $TestsPath 'TestHelper.ps1')
    if (-not $Version) { $Version = Get-TestModuleVersion }
    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

    $FakeToken  = 'fake-token-for-tests'
    $Requests   = New-Object -TypeName System.Collections.ArrayList

    # Records the parameters that Invoke-ModrinthRequest sends to the mocked Invoke-WebRequest
    function Add-TestRequest {
        param ($Method, $Uri, $Headers, $UserAgent, $Body, $ContentType)

        $HeaderCopy = @{}
        if ($Headers) { foreach ($Key in $Headers.Keys) { $HeaderCopy[[string]$Key] = $Headers[$Key] } }

        [void]$Requests.Add([PSCustomObject]@{
            Method      = [string]$Method
            Uri         = $(if ($Uri -is [uri]) { $Uri.OriginalString } else { [string]$Uri })
            Headers     = $HeaderCopy
            UserAgent   = $UserAgent
            Body        = $Body
            ContentType = $ContentType
        })
    }

    function Get-TestDebugVariable {
        Get-Variable -Name 'Invoke_ModrinthRequest_Parameters' -Scope Global -ValueOnly -ErrorAction SilentlyContinue
    }

    function Get-TestCaughtError {
        param ([scriptblock]$ScriptBlock)
        try { & $ScriptBlock; return $null }
        catch { return $_ }
    }
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ Invoke-ModrinthRequest ]" {

    BeforeEach {
        $Requests.Clear()
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
        Mock -ModuleName $ModuleName Start-Sleep {}
        Mock -ModuleName $ModuleName Invoke-WebRequest {
            Add-TestRequest -Method $Method -Uri $Uri -Headers $Headers -UserAgent $UserAgent -Body $Body -ContentType $ContentType
            ConvertTo-TestWebResponse -Content '{"ok":true}'
        }
    }

    AfterAll {
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
    }

    Context 'Request URI' {

        It 'Composes the base URI & the resource URI' {
            Invoke-ModrinthRequest -ResourceUri '/project/abc' | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/project/abc'
        }

        It 'Adds the leading slash to a resource URI without one' {
            Invoke-ModrinthRequest -ResourceUri 'project/abc' | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/project/abc'
        }

        It 'Uses the base URI defined by Add-ModrinthBaseURI' {
            Add-ModrinthBaseURI -Environment Staging
            Invoke-ModrinthRequest -ResourceUri '/statistics' | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://staging-api.modrinth.com/v2/statistics'
        }

        It 'Removes the /v2 version from the base URI with -Unversioned' {
            Invoke-ModrinthRequest -ResourceUri '/updates/sodium/forge_updates.json' -Unversioned | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/updates/sodium/forge_updates.json'
        }

        It 'Sends a GET request by default & the defined method otherwise' {
            Invoke-ModrinthRequest -ResourceUri '/a' | Out-Null
            Invoke-ModrinthRequest -Method DELETE -ResourceUri '/b' | Out-Null
            $Requests[0].Method | Should -Be 'GET'
            $Requests[1].Method | Should -Be 'DELETE'
        }

        It 'Throws when no base URI is set' {
            Remove-ModrinthBaseURI -Confirm:$false
            { Invoke-ModrinthRequest -ResourceUri '/a' } | Should -Throw '*No base URI found*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context 'Headers & authentication' {

        It 'Always sends the module User-Agent' {
            $ModuleVersion = (Get-Module -Name $ModuleName).Version.ToString()
            Invoke-ModrinthRequest -ResourceUri '/a' | Out-Null
            $Requests[0].UserAgent | Should -Match ('^Celerium\.Modrinth/' + [regex]::Escape($ModuleVersion) + ' \(\+https://github\.com/Celerium/Celerium\.Modrinth\)')
        }

        It 'Does not allow the User-Agent to be replaced with -Headers' {
            Invoke-ModrinthRequest -ResourceUri '/a' -Headers @{ 'User-Agent' = 'other-agent' } | Out-Null
            $Requests[0].Headers.ContainsKey('User-Agent') | Should -BeFalse
            $Requests[0].UserAgent | Should -Match '^Celerium\.Modrinth/'
        }

        It 'Does not send an Authorization header when no token is set (Optional)' {
            Invoke-ModrinthRequest -ResourceUri '/a' | Out-Null
            $Requests[0].Headers.ContainsKey('Authorization') | Should -BeFalse
        }

        It 'Sends the token in the Authorization header when it is set (Optional)' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/a' | Out-Null
            $Requests[0].Headers['Authorization'] | Should -BeExactly $FakeToken
        }

        It 'Sends the token when it is required & set' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/user' -Authentication Required | Out-Null
            $Requests[0].Headers['Authorization'] | Should -BeExactly $FakeToken
        }

        It 'Throws before any request when the token is required & not set' {
            { Invoke-ModrinthRequest -ResourceUri '/user' -Authentication Required } | Should -Throw '*requires a token*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It 'Never sends the token with -Authentication None' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/a' -Authentication None | Out-Null
            $Requests[0].Headers.ContainsKey('Authorization') | Should -BeFalse
        }

        It 'Sends the Authorization header of -Headers only with -Authentication None' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/a' -Authentication None -Headers @{ Authorization = 'fake-client-secret-for-tests'; 'X-Test' = '1' } | Out-Null
            $Requests[0].Headers['Authorization'] | Should -BeExactly 'fake-client-secret-for-tests'
            $Requests[0].Headers['X-Test'] | Should -Be '1'
        }

        It 'Ignores the Authorization header of -Headers with -Authentication <Authentication>' -ForEach @(
            @{ Authentication = 'Optional' }
            @{ Authentication = 'Required' }
        ) {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/a' -Authentication $Authentication -Headers @{ Authorization = 'fake-client-secret-for-tests'; 'X-Test' = '1' } | Out-Null
            $Requests[0].Headers['Authorization'] | Should -BeExactly $FakeToken
            $Requests[0].Headers['X-Test'] | Should -Be '1'
        }

        It 'Does not send the Authorization header of -Headers with -Authentication Optional & no token' {
            Invoke-ModrinthRequest -ResourceUri '/a' -Headers @{ Authorization = 'fake-client-secret-for-tests' } | Out-Null
            $Requests[0].Headers.ContainsKey('Authorization') | Should -BeFalse
        }

    }

    Context 'Query string' {

        It 'Sends arrays as JSON arrays & booleans in lowercase' {
            Invoke-ModrinthRequest -ResourceUri '/projects' -QueryParameter @{ ids = @('AABBCCDD', 'EEFFGGHH'); featured = $true; archived = $false; limit = 10 } | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/projects?archived=false&featured=true&ids=%5B%22AABBCCDD%22%2C%22EEFFGGHH%22%5D&limit=10'
        }

        It 'Sends a single item array as a JSON array' {
            Invoke-ModrinthRequest -ResourceUri '/projects' -QueryParameter @{ ids = @('AABBCCDD') } | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/projects?ids=%5B%22AABBCCDD%22%5D'
        }

        It 'Does not add a query string when there are no query parameters' {
            Invoke-ModrinthRequest -ResourceUri '/a' -QueryParameter @{} | Out-Null
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/a'
        }

    }

    Context 'Request body' {

        It 'Sends -Body as UTF-8 JSON' {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/project/abc' -Body @{ title = 'Caf' + [char]0x00E9 } | Out-Null
            $Requests[0].ContentType | Should -BeExactly 'application/json; charset=utf-8'
            $Requests[0].Body | Should -BeOfType [byte]
            $Text = [System.Text.Encoding]::UTF8.GetString([byte[]]$Requests[0].Body)
            $Text | Should -BeExactly ('{"title":"Caf' + [char]0x00E9 + '"}')
        }

        It 'Sends a string -Body as is' {
            Invoke-ModrinthRequest -Method POST -ResourceUri '/a' -Body '{"raw":1}' | Out-Null
            [System.Text.Encoding]::UTF8.GetString([byte[]]$Requests[0].Body) | Should -BeExactly '{"raw":1}'
        }

        It 'Sends -FormBody as an url encoded form' {
            Invoke-ModrinthRequest -Method POST -ResourceUri '/a' -FormBody @{ code = 'a b&c'; client_id = 'AABBCCDD' } | Out-Null
            $Requests[0].ContentType | Should -BeExactly 'application/x-www-form-urlencoded'
            [System.Text.Encoding]::UTF8.GetString([byte[]]$Requests[0].Body) | Should -BeExactly 'client_id=AABBCCDD&code=a%20b%26c'
        }

        It 'Sends -RawBody as is with -ContentType' {
            $Bytes = [byte[]](0, 1, 2, 254, 255)
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/a' -RawBody $Bytes -ContentType 'image/png' | Out-Null
            $Requests[0].ContentType | Should -BeExactly 'image/png'
            [System.Convert]::ToBase64String([byte[]]$Requests[0].Body) | Should -BeExactly ([System.Convert]::ToBase64String($Bytes))
        }

        It 'Does not send a body or content type without a body parameter' {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri '/a' | Out-Null
            $Requests[0].Body | Should -BeNullOrEmpty
            $Requests[0].ContentType | Should -BeNullOrEmpty
        }

    }

    Context 'Response' {

        It 'Returns nothing for a 204 response without a body' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content $null -StatusCode 204 }
            $Result = @(Invoke-ModrinthRequest -Method DELETE -ResourceUri '/a')
            $Result.Count | Should -Be 0
        }

        It 'Enumerates the items of a JSON array response' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '[{"id":"a"},{"id":"b"},{"id":"c"}]' }
            $Result = @(Invoke-ModrinthRequest -ResourceUri '/projects')
            $Result.Count | Should -Be 3
            $Result[1].id | Should -Be 'b'
        }

        It 'Returns a JSON object response as an object' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{"id":"abc","title":"Test"}' }
            $Result = Invoke-ModrinthRequest -ResourceUri '/project/abc'
            $Result.id | Should -Be 'abc'
            $Result.title | Should -Be 'Test'
        }

        It 'Returns a response that is not JSON as a string' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content 'plain text' -Headers @{ 'Content-Type' = 'text/plain' } }
            Invoke-ModrinthRequest -ResourceUri '/a' | Should -BeExactly 'plain text'
        }

        It 'Waits for the rate limit reset when X-Ratelimit-Remaining is 0' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{}' -Headers @{ 'X-Ratelimit-Remaining' = '0'; 'X-Ratelimit-Reset' = '12' } }
            Invoke-ModrinthRequest -ResourceUri '/a' -WarningAction SilentlyContinue | Out-Null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 12 }
        }

        It 'Does not wait when requests remain in the rate limit window' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{}' -Headers @{ 'X-Ratelimit-Remaining' = '250'; 'X-Ratelimit-Reset' = '12' } }
            Invoke-ModrinthRequest -ResourceUri '/a' | Out-Null
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context 'Retries' {

        It 'Retries a rate limited (429) <Method> request after X-Ratelimit-Reset seconds' -ForEach @(
            @{ Method = 'GET' }
            @{ Method = 'POST' }
        ) {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri
                if ($Requests.Count -lt 2) { throw (New-TestHttpError -StatusCode 429 -Headers @{ 'X-Ratelimit-Reset' = '7' }) }
                ConvertTo-TestWebResponse -Content '{"ok":true}'
            }
            $Result = Invoke-ModrinthRequest -Method $Method -ResourceUri '/a' -WarningAction SilentlyContinue
            $Result.ok | Should -BeTrue
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 7 }
        }

        It 'Retries a GET request after a <StatusCode> response' -ForEach @(
            @{ StatusCode = 500 }
            @{ StatusCode = 502 }
            @{ StatusCode = 503 }
            @{ StatusCode = 504 }
        ) {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri
                if ($Requests.Count -lt 2) { throw (New-TestHttpError -StatusCode $StatusCode) }
                ConvertTo-TestWebResponse -Content '{"ok":true}'
            }
            $Result = Invoke-ModrinthRequest -ResourceUri '/a' -WarningAction SilentlyContinue
            $Result.ok | Should -BeTrue
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly
        }

        It 'Does not retry a <Method> request after a <StatusCode> response' -ForEach @(
            @{ Method = 'POST';   StatusCode = 500 }
            @{ Method = 'POST';   StatusCode = 503 }
            @{ Method = 'PATCH';  StatusCode = 502 }
            @{ Method = 'DELETE'; StatusCode = 504 }
            @{ Method = 'GET';    StatusCode = 400 }
            @{ Method = 'GET';    StatusCode = 404 }
        ) {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode $StatusCode) }
            { Invoke-ModrinthRequest -Method $Method -ResourceUri '/a' -WarningAction SilentlyContinue } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It 'Retries a GET request after a network error' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri
                if ($Requests.Count -lt 2) { throw (New-Object -TypeName System.Net.WebException -ArgumentList 'The remote name could not be resolved') }
                ConvertTo-TestWebResponse -Content '{"ok":true}'
            }
            (Invoke-ModrinthRequest -ResourceUri '/a' -WarningAction SilentlyContinue).ok | Should -BeTrue
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It 'Does not retry an exception that is not a network error' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-Object -TypeName System.ArgumentException -ArgumentList 'Invalid argument for tests') }
            { Invoke-ModrinthRequest -ResourceUri '/a' -WarningAction SilentlyContinue } | Should -Throw '*Invalid argument for tests*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It 'Throws after the maximum number of retries' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode 503) }
            $Caught = Get-TestCaughtError { Invoke-ModrinthRequest -ResourceUri '/a' -WarningAction SilentlyContinue }
            $Caught | Should -Not -BeNullOrEmpty
            $Caught.Exception.Message | Should -BeLike '*Maximum retry attempts reached `[ 3 `]*'
            $Caught.FullyQualifiedErrorId | Should -BeLike 'ModrinthApi.503*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 4 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 3 -Exactly
        }

        It 'Throws after the maximum number of rate limit retries' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode 429 -Headers @{ 'X-Ratelimit-Reset' = '2' }) }
            $Caught = Get-TestCaughtError { Invoke-ModrinthRequest -Method POST -ResourceUri '/a' -WarningAction SilentlyContinue }
            $Caught.Exception.Message | Should -BeLike '*Maximum retry attempts reached*'
            $Caught.CategoryInfo.Category | Should -Be 'LimitsExceeded'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 4 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 3 -Exactly -ParameterFilter { $Seconds -eq 2 }
        }

    }

    Context 'API errors' {

        It 'Returns the error & description of a <StatusCode> response as a <Category> error' -ForEach @(
            @{ StatusCode = 400; Category = 'InvalidArgument' }
            @{ StatusCode = 401; Category = 'AuthenticationError' }
            @{ StatusCode = 403; Category = 'PermissionDenied' }
            @{ StatusCode = 404; Category = 'ObjectNotFound' }
        ) {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                throw (New-TestHttpError -StatusCode $StatusCode -Body '{"error":"test_error","description":"The test description"}')
            }
            $Caught = Get-TestCaughtError { Invoke-ModrinthRequest -ResourceUri '/project/abc' }
            $Caught | Should -Not -BeNullOrEmpty
            $Caught.Exception.Message | Should -BeLike "*$StatusCode*test_error - The test description*"
            $Caught.Exception.Message | Should -BeLike '*GET /project/abc*'
            $Caught.FullyQualifiedErrorId | Should -BeLike "ModrinthApi.$StatusCode*"
            $Caught.CategoryInfo.Category | Should -Be $Category
            $Caught.Exception.Data['StatusCode'] | Should -Be $StatusCode
        }

        It 'Removes the original error from $Error & does not keep it as an inner exception' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            $HttpError = New-TestHttpError -StatusCode 401 -Body '{"error":"unauthorized","description":"Authentication Error"}'
            $Original = $HttpError.Exception
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw $HttpError }

            $Caught = Get-TestCaughtError { Invoke-ModrinthRequest -ResourceUri '/user' -Authentication Required }

            $Caught | Should -Not -BeNullOrEmpty
            $Caught.FullyQualifiedErrorId | Should -BeLike 'ModrinthApi.401*'
            $Caught.Exception.InnerException | Should -BeNullOrEmpty

            $Leaked = foreach ($Item in @(Get-Variable -Name 'Error' -Scope Global -ValueOnly)) {
                $Inner = if ($Item -is [System.Management.Automation.ErrorRecord]) { $Item.Exception } else { $Item }
                while ($Inner) {
                    if ([object]::ReferenceEquals($Inner, $Original)) { $Item; break }
                    $Inner = $Inner.InnerException
                }
            }
            @($Leaked).Count | Should -Be 0 -Because 'the original Invoke-WebRequest error must not stay in $Error'
        }

        It 'Returns the error body as is when it is not JSON' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode 404 -Body 'Not JSON body') }
            $Caught = Get-TestCaughtError { Invoke-ModrinthRequest -ResourceUri '/a' }
            $Caught.Exception.Message | Should -BeLike '*Not JSON body*'
        }

    }

    Context 'Paging with -AllResults' {

        BeforeEach {
            # A paged endpoint with 5 results
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri
                $UriText    = if ($Uri -is [uri]) { $Uri.OriginalString } else { [string]$Uri }
                $Offset     = [int]([regex]::Match($UriText, 'offset=(\d+)').Groups[1].Value)
                $Limit      = [int]([regex]::Match($UriText, 'limit=(\d+)').Groups[1].Value)
                $Hits       = @($Offset..([Math]::Min($Offset + $Limit, 5) - 1) | Where-Object { $_ -lt 5 } | ForEach-Object { @{ project_id = "p$_" } })
                ConvertTo-TestWebResponse -Content @{ hits = $Hits; offset = $Offset; limit = $Limit; total_hits = 5 }
            }
        }

        It 'Returns the results of every page & stops at total_hits' {
            $Result = @(Invoke-ModrinthRequest -ResourceUri '/search' -QueryParameter @{ query = 'sodium'; limit = 2 } -AllResults)
            $Result.Count | Should -Be 5
            ($Result | ForEach-Object { $_.project_id }) -join ',' | Should -Be 'p0,p1,p2,p3,p4'
            $Requests.Count | Should -Be 3
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/search?limit=2&offset=0&query=sodium'
            $Requests[1].Uri | Should -BeExactly 'https://api.modrinth.com/v2/search?limit=2&offset=2&query=sodium'
            $Requests[2].Uri | Should -BeExactly 'https://api.modrinth.com/v2/search?limit=2&offset=4&query=sodium'
        }

        It 'Uses a limit of 100 by default' {
            $Result = @(Invoke-ModrinthRequest -ResourceUri '/search' -AllResults)
            $Result.Count | Should -Be 5
            $Requests.Count | Should -Be 1
            $Requests[0].Uri | Should -BeExactly 'https://api.modrinth.com/v2/search?limit=100&offset=0'
        }

        It 'Stops on an empty page even when total_hits is wrong' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                Add-TestRequest -Method $Method -Uri $Uri
                if ($Requests.Count -eq 1) { ConvertTo-TestWebResponse -Content '{"hits":[{"project_id":"a"},{"project_id":"b"}],"offset":0,"limit":2,"total_hits":1000}' }
                else { ConvertTo-TestWebResponse -Content '{"hits":[],"offset":2,"limit":2,"total_hits":1000}' }
            }
            $Result = @(Invoke-ModrinthRequest -ResourceUri '/search' -QueryParameter @{ limit = 2 } -AllResults)
            $Result.Count | Should -Be 2
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

        It 'Stops requesting pages when Select-Object -First stops the pipeline' {
            Mock -ModuleName $ModuleName Invoke-WebRequest {
                $UriText    = if ($Uri -is [uri]) { $Uri.OriginalString } else { [string]$Uri }
                $Offset     = [int]([regex]::Match($UriText, 'offset=(\d+)').Groups[1].Value)
                ConvertTo-TestWebResponse -Content @{ hits = @(@{ project_id = "p$Offset" }, @{ project_id = "p$($Offset + 1)" }); offset = $Offset; limit = 2; total_hits = 1000 }
            }
            $Result = @(Invoke-ModrinthRequest -ResourceUri '/search' -QueryParameter @{ limit = 2 } -AllResults | Select-Object -First 3)
            $Result.Count | Should -Be 3
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 2 -Exactly
        }

    }

    Context 'Debug variable' {

        It 'Masks the Authorization header' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -ResourceUri '/user' -Authentication Required | Out-Null
            $DebugParams = Get-TestDebugVariable
            $DebugParams.Headers['Authorization'] | Should -BeExactly '*******'
            $DebugParams.Uri | Should -BeExactly 'https://api.modrinth.com/v2/user'
            $DebugParams.Method | Should -Be 'GET'
            (ConvertTo-Json -InputObject $DebugParams -Depth 10) | Should -Not -BeLike "*$FakeToken*"
        }

        It 'Contains the JSON body text without -SensitiveBody' {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/a' -Body @{ title = 'Visible' } | Out-Null
            (Get-TestDebugVariable).Body | Should -BeExactly '{"title":"Visible"}'
        }

        It 'Masks the body with -SensitiveBody & never contains the token' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Invoke-ModrinthRequest -Method POST -ResourceUri '/a' -FormBody @{ code = 'fake-code-for-tests' } -SensitiveBody | Out-Null
            $DebugParams = Get-TestDebugVariable
            $DebugParams.Body | Should -BeExactly '*******'
            $DebugParams.Headers['Authorization'] | Should -BeExactly '*******'
            $Json = ConvertTo-Json -InputObject $DebugParams -Depth 10
            $Json | Should -Not -BeLike "*$FakeToken*"
            $Json | Should -Not -BeLike '*fake-code-for-tests*'
        }

        It 'Describes a raw body by its size' {
            Invoke-ModrinthRequest -Method PATCH -ResourceUri '/a' -RawBody ([byte[]](1, 2, 3)) -ContentType 'image/png' | Out-Null
            (Get-TestDebugVariable).Body | Should -BeExactly '<3 bytes>'
        }

    }

}
