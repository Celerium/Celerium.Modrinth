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
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ ConvertTo-ModrinthQueryString ]" {

    It 'Returns an empty string for <Name>' -ForEach @(
        @{ Name = 'no query parameters';    QueryParameter = $null }
        @{ Name = 'an empty hashtable';     QueryParameter = @{} }
    ) {
        ConvertTo-ModrinthQueryString -QueryParameter $QueryParameter | Should -BeExactly ''
    }

    It 'Url encodes the keys & values' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ query = 'a b&c=d/e'; 'odd key' = 'x' } | Should -BeExactly 'odd%20key=x&query=a%20b%26c%3Dd%2Fe'
    }

    It 'Sorts the keys so that the same parameters create the same query string' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ offset = 0; index = 'downloads'; limit = 10 } | Should -BeExactly 'index=downloads&limit=10&offset=0'
    }

    It 'Sends an array as a JSON array' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ ids = @('AABBCCDD', 'EEFFGGHH') } | Should -BeExactly 'ids=%5B%22AABBCCDD%22%2C%22EEFFGGHH%22%5D'
    }

    It 'Sends a single item array as a JSON array' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ ids = [string[]]@('AABBCCDD') } | Should -BeExactly 'ids=%5B%22AABBCCDD%22%5D'
    }

    It 'Skips the $null items of an array' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ loaders = @('fabric', $null, 'quilt') } | Should -BeExactly 'loaders=%5B%22fabric%22%2C%22quilt%22%5D'
    }

    It 'Sends booleans in lowercase' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ featured = $true; multiple = $false } | Should -BeExactly 'featured=true&multiple=false'
    }

    It 'Sends a switch as a lowercase boolean' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ featured = [switch]$true } | Should -BeExactly 'featured=true'
    }

    It 'Sends the booleans of an array in lowercase' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ flags = @($true, $false) } | Should -BeExactly 'flags=%5B%22true%22%2C%22false%22%5D'
    }

    It 'Skips $null values' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ query = $null; limit = 5 } | Should -BeExactly 'limit=5'
    }

    It 'Sends dates in UTC as yyyy-MM-ddTHH:mm:ssZ' {
        $Date = [datetime]::SpecifyKind((New-Object -TypeName System.DateTime -ArgumentList 2030, 1, 2, 3, 4, 5), [System.DateTimeKind]::Utc)
        ConvertTo-ModrinthQueryString -QueryParameter @{ time = $Date } | Should -BeExactly 'time=2030-01-02T03%3A04%3A05Z'
    }

    It 'Formats numbers with the invariant culture' {
        $Culture = [System.Threading.Thread]::CurrentThread.CurrentCulture
        try {
            [System.Threading.Thread]::CurrentThread.CurrentCulture = New-Object -TypeName System.Globalization.CultureInfo -ArgumentList 'de-DE'
            ConvertTo-ModrinthQueryString -QueryParameter @{ value = 1.5 } | Should -BeExactly 'value=1.5'
        }
        finally {
            [System.Threading.Thread]::CurrentThread.CurrentCulture = $Culture
        }
    }

    It 'Sends a JSON string as is' {
        ConvertTo-ModrinthQueryString -QueryParameter @{ facets = '[["categories:forge"]]' } | Should -BeExactly 'facets=%5B%5B%22categories%3Aforge%22%5D%5D'
    }

    It 'Accepts the query parameters from the pipeline' {
        @{ count = 10 } | ConvertTo-ModrinthQueryString | Should -BeExactly 'count=10'
    }

}
