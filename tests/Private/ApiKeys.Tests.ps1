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

    $FakeToken = 'fake-token-for-tests'

    function ConvertTo-TestSecureString {
        param ([string]$Text)
        $SecureString = New-Object -TypeName System.Security.SecureString
        foreach ($Character in $Text.ToCharArray()) { $SecureString.AppendChar($Character) }
        $SecureString.MakeReadOnly()
        return $SecureString
    }
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ ApiKeys ]" {

    BeforeEach {
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
    }

    AfterAll {
        Remove-ModrinthAPIKey -Confirm:$false -WarningAction SilentlyContinue
        Add-ModrinthBaseURI
    }

    Context 'Add-ModrinthAPIKey & Get-ModrinthAPIKey' {

        It 'Stores a plain text token as a SecureString' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Get-ModrinthAPIKey | Should -BeOfType [securestring]
            Get-Variable -Name 'ModrinthModuleApiKey' -Scope Global -ValueOnly | Should -BeOfType [securestring]
        }

        It 'Returns the token as plain text with -AsPlainText' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Removes the whitespace around a plain text token' {
            Add-ModrinthAPIKey -ApiKey "  $FakeToken  "
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Stores a SecureString token' {
            Add-ModrinthAPIKey -ApiKeySecureString (ConvertTo-TestSecureString -Text $FakeToken)
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Accepts the token from the pipeline' {
            $FakeToken | Add-ModrinthAPIKey
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Prompts for the token when no token is given' {
            Mock -ModuleName $ModuleName Read-Host { ConvertTo-TestSecureString -Text 'fake-prompted-token-for-tests' }
            Add-ModrinthAPIKey
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly 'fake-prompted-token-for-tests'
            Should -Invoke Read-Host -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $AsSecureString }
        }

        It 'Replaces an existing token' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Add-ModrinthAPIKey -ApiKey 'fake-other-token-for-tests'
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly 'fake-other-token-for-tests'
        }

        It 'Stores the token in a read only variable' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            (Get-Variable -Name 'ModrinthModuleApiKey' -Scope Global).Options.HasFlag([System.Management.Automation.ScopedItemOptions]::ReadOnly) | Should -BeTrue
        }

        It 'Warns & returns nothing when no token is set' {
            $Result = Get-ModrinthAPIKey -WarningVariable TokenWarning -WarningAction SilentlyContinue
            $Result | Should -BeNullOrEmpty
            $TokenWarning | Should -Not -BeNullOrEmpty
        }

    }

    Context 'Remove-ModrinthAPIKey' {

        It 'Removes the token' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Remove-ModrinthAPIKey -Confirm:$false
            Get-Variable -Name 'ModrinthModuleApiKey' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-ModrinthAPIKey -AsPlainText -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It 'Keeps the token with -WhatIf' {
            Add-ModrinthAPIKey -ApiKey $FakeToken
            Remove-ModrinthAPIKey -WhatIf
            Get-ModrinthAPIKey -AsPlainText | Should -BeExactly $FakeToken
        }

        It 'Warns when no token is set' {
            Remove-ModrinthAPIKey -Confirm:$false -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

    Context 'Test-ModrinthAPIKey' {

        It 'Returns Valid true for a 200 response' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{"id":"EEFFGGHH","username":"my_user"}' }
            Add-ModrinthAPIKey -ApiKey $FakeToken

            $Result = Test-ModrinthAPIKey

            $Result.Valid | Should -BeTrue
            $Result.StatusCode | Should -Be 200
            $Result.Method | Should -Be 'GET'
            $Result.URI | Should -BeExactly 'https://api.modrinth.com/v2/user'
            (ConvertTo-Json -InputObject $Result -Depth 5) | Should -Not -BeLike "*$FakeToken*"
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and [string]$Uri -eq 'https://api.modrinth.com/v2/user' -and $Headers['Authorization'] -eq 'fake-token-for-tests' -and $UserAgent -like 'Celerium.Modrinth/*'
            }
        }

        It 'Returns Valid false for a 401 response' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw (New-TestHttpError -StatusCode 401 -Body '{"error":"unauthorized","description":"Authentication Error"}') }
            Add-ModrinthAPIKey -ApiKey $FakeToken

            $Result = Test-ModrinthAPIKey

            $Result.Valid | Should -BeFalse
            $Result.StatusCode | Should -Be 401
            (ConvertTo-Json -InputObject $Result -Depth 5) | Should -Not -BeLike "*$FakeToken*"
            ($Result | Out-String) | Should -Not -BeLike "*$FakeToken*"
        }

        It 'Removes the original 401 error from $Error' {
            $HttpError = New-TestHttpError -StatusCode 401 -Body '{"error":"unauthorized","description":"Authentication Error"}'
            $Original = $HttpError.Exception
            Mock -ModuleName $ModuleName Invoke-WebRequest { throw $HttpError }
            Add-ModrinthAPIKey -ApiKey $FakeToken

            (Test-ModrinthAPIKey).Valid | Should -BeFalse

            $Leaked = foreach ($Item in @(Get-Variable -Name 'Error' -Scope Global -ValueOnly)) {
                $Inner = if ($Item -is [System.Management.Automation.ErrorRecord]) { $Item.Exception } else { $Item }
                while ($Inner) {
                    if ([object]::ReferenceEquals($Inner, $Original)) { $Item; break }
                    $Inner = $Inner.InnerException
                }
            }
            @($Leaked).Count | Should -Be 0
        }

        It 'Tests the token against the -BaseUri' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{}' }
            Add-ModrinthAPIKey -ApiKey $FakeToken

            (Test-ModrinthAPIKey -BaseUri 'https://staging-api.modrinth.com/v2/').URI | Should -BeExactly 'https://staging-api.modrinth.com/v2/user'
        }

        It 'Writes an error without a request when no token is set' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{}' }
            { Test-ModrinthAPIKey -ErrorAction Stop } | Should -Throw '*token*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It 'Writes an error without a request for an http base URI' {
            Mock -ModuleName $ModuleName Invoke-WebRequest { ConvertTo-TestWebResponse -Content '{}' }
            Add-ModrinthAPIKey -ApiKey $FakeToken
            { Test-ModrinthAPIKey -BaseUri 'http://api.modrinth.com/v2' -ErrorAction Stop } | Should -Throw '*https*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

}
