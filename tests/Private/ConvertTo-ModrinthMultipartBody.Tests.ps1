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

    # Splits a multipart/form-data body into its parts, ISO-8859-1 maps every byte to one character so binary content is kept
    function ConvertFrom-TestMultipartBody {
        param ([byte[]]$Body, [string]$ContentType)

        $Boundary   = [regex]::Match($ContentType, '^multipart/form-data; boundary=(.+)$').Groups[1].Value
        $Latin1     = [System.Text.Encoding]::GetEncoding(28591)
        $Text       = $Latin1.GetString($Body)
        $Sections   = [regex]::Split($Text, [regex]::Escape("--$Boundary"))

        if ($Sections[0] -ne '') { throw 'The body does not start with the boundary' }
        if ($Sections[-1] -ne "--`r`n") { throw 'The body does not end with the closing boundary' }

        foreach ($Section in $Sections[1..($Sections.Count - 2)]) {
            if (-not $Section.StartsWith("`r`n") -or -not $Section.EndsWith("`r`n")) { throw 'A part is not delimited by CRLF' }
            $Section    = $Section.Substring(2, $Section.Length - 4)
            $HeaderEnd  = $Section.IndexOf("`r`n`r`n")
            $HeaderText = $Section.Substring(0, $HeaderEnd)
            $Bytes      = $Latin1.GetBytes($Section.Substring($HeaderEnd + 4))

            [PSCustomObject]@{
                Name        = [regex]::Match($HeaderText, '(?<![a-z])name="([^"]*)"').Groups[1].Value
                FileName    = $(if ($HeaderText -match 'filename="([^"]*)"') { $Matches[1] } else { $null })
                ContentType = [regex]::Match($HeaderText, '(?m)^Content-Type: (.+)$').Groups[1].Value
                Bytes       = $Bytes
                Text        = [System.Text.Encoding]::UTF8.GetString($Bytes)
            }
        }
    }

    $JarBytes   = [byte[]](@(0x50, 0x4B, 0x03, 0x04) + (0..255) + @(13, 10, 45, 45, 13, 10))
    $PngBytes   = [byte[]](0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0xFF)
    $JarPath    = Join-Path -Path $TestDrive -ChildPath 'MyMod-1.0.0.jar'
    $PngPath    = Join-Path -Path $TestDrive -ChildPath 'icon.png'
    $OtherPath  = Join-Path -Path $TestDrive -ChildPath 'notes.custom'
    [System.IO.File]::WriteAllBytes($JarPath, $JarBytes)
    [System.IO.File]::WriteAllBytes($PngPath, $PngBytes)
    [System.IO.File]::WriteAllBytes($OtherPath, [byte[]](1, 2, 3))
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ ConvertTo-ModrinthMultipartBody ]" {

    Context 'Body with files' {

        BeforeAll {
            $Data = @{ file_parts = @('file0', 'icon'); name = 'Version 1.0.0' }
            $Multipart = ConvertTo-ModrinthMultipartBody -Data $Data -File @{ Name = 'file0'; Path = $JarPath }, @{ Name = 'icon'; Path = $PngPath }
            $Parts = @(ConvertFrom-TestMultipartBody -Body $Multipart.Body -ContentType $Multipart.ContentType)
        }

        It 'Returns a byte array body & a multipart content type with the boundary' {
            ($Multipart.Body -is [byte[]]) | Should -BeTrue
            $Multipart.ContentType | Should -Match '^multipart/form-data; boundary=\S+$'
            $Boundary = $Multipart.ContentType -replace '^multipart/form-data; boundary=', ''
            [System.Text.Encoding]::ASCII.GetString($Multipart.Body, 0, $Boundary.Length + 2) | Should -BeExactly "--$Boundary"
        }

        It 'Creates the data part & one part per file' {
            $Parts.Count | Should -Be 3
            ($Parts | ForEach-Object { $_.Name }) -join ',' | Should -Be 'data,file0,icon'
        }

        It 'Sends the data as a JSON part' {
            $Parts[0].ContentType | Should -BeExactly 'application/json'
            $Parts[0].FileName | Should -BeNullOrEmpty
            $Json = $Parts[0].Text | ConvertFrom-Json
            @($Json.file_parts) -join ',' | Should -Be 'file0,icon'
            $Json.name | Should -BeExactly 'Version 1.0.0'
        }

        It 'Sends the <PartName> part with its file name, content type, & exact bytes' -ForEach @(
            @{ Index = 1; PartName = 'file0'; FileName = 'MyMod-1.0.0.jar'; PartType = 'application/java-archive'; BytesName = 'JarBytes' }
            @{ Index = 2; PartName = 'icon';  FileName = 'icon.png';        PartType = 'image/png';                BytesName = 'PngBytes' }
        ) {
            $Expected = Get-Variable -Name $BytesName -ValueOnly
            $Parts[$Index].Name | Should -BeExactly $PartName
            $Parts[$Index].FileName | Should -BeExactly $FileName
            $Parts[$Index].ContentType | Should -BeExactly $PartType
            [System.Convert]::ToBase64String($Parts[$Index].Bytes) | Should -BeExactly ([System.Convert]::ToBase64String($Expected))
        }

        It 'Uses a new boundary for every body' {
            $Other = ConvertTo-ModrinthMultipartBody -Data $Data
            $Other.ContentType | Should -Not -Be $Multipart.ContentType
        }

    }

    Context 'Data & content types' {

        It 'Sends a string data part as is' {
            $Multipart = ConvertTo-ModrinthMultipartBody -Data '{"already":"json"}'
            $Parts = @(ConvertFrom-TestMultipartBody -Body $Multipart.Body -ContentType $Multipart.ContentType)
            $Parts.Count | Should -Be 1
            $Parts[0].Text | Should -BeExactly '{"already":"json"}'
        }

        It 'Uses the ContentType of a file part when it is defined' {
            $Multipart = ConvertTo-ModrinthMultipartBody -Data @{} -File @{ Name = 'file0'; Path = $JarPath; ContentType = 'application/x-test' }
            $Parts = @(ConvertFrom-TestMultipartBody -Body $Multipart.Body -ContentType $Multipart.ContentType)
            $Parts[1].ContentType | Should -BeExactly 'application/x-test'
        }

        It 'Uses application/octet-stream for an unknown extension' {
            $Multipart = ConvertTo-ModrinthMultipartBody -Data @{} -File @{ Name = 'file0'; Path = $OtherPath }
            $Parts = @(ConvertFrom-TestMultipartBody -Body $Multipart.Body -ContentType $Multipart.ContentType)
            $Parts[1].ContentType | Should -BeExactly 'application/octet-stream'
            $Parts[1].FileName | Should -BeExactly 'notes.custom'
        }

    }

    Context 'Errors' {

        It 'Throws when a file does not exist' {
            $MissingPath = Join-Path -Path $TestDrive -ChildPath 'missing.jar'
            { ConvertTo-ModrinthMultipartBody -Data @{} -File @{ Name = 'file0'; Path = $MissingPath } } | Should -Throw
        }

        It 'Throws when a file part has no Name' {
            { ConvertTo-ModrinthMultipartBody -Data @{} -File @{ Path = $JarPath } } | Should -Throw '*requires a Name*'
        }

    }

}
