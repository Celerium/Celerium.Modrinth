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

    $ImageBytes = [byte[]](0x89, 0x50, 0x4E, 0x47, 0x00, 0x0D, 0x0A, 0xFF)
}

AfterAll { Remove-TestModule -ModuleName $ModuleName }

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ Get-ModrinthImageFile ]" {

    It 'Returns the bytes, extension <Extension>, & content type <ContentType> of a .<FileExtension> file' -ForEach @(
        @{ FileExtension = 'png';  Extension = 'png';  ContentType = 'image/png' }
        @{ FileExtension = 'jpg';  Extension = 'jpg';  ContentType = 'image/jpeg' }
        @{ FileExtension = 'jpeg'; Extension = 'jpeg'; ContentType = 'image/jpeg' }
        @{ FileExtension = 'bmp';  Extension = 'bmp';  ContentType = 'image/bmp' }
        @{ FileExtension = 'gif';  Extension = 'gif';  ContentType = 'image/gif' }
        @{ FileExtension = 'webp'; Extension = 'webp'; ContentType = 'image/webp' }
        @{ FileExtension = 'svg';  Extension = 'svg';  ContentType = 'image/svg' }
        @{ FileExtension = 'svgz'; Extension = 'svgz'; ContentType = 'image/svgz' }
        @{ FileExtension = 'rgb';  Extension = 'rgb';  ContentType = 'image/rgb' }
        @{ FileExtension = 'PNG';  Extension = 'png';  ContentType = 'image/png' }
        @{ FileExtension = 'JpG';  Extension = 'jpg';  ContentType = 'image/jpeg' }
    ) {
        $Path = Join-Path -Path $TestDrive -ChildPath "image-$FileExtension.$FileExtension"
        [System.IO.File]::WriteAllBytes($Path, $ImageBytes)

        $Image = Get-ModrinthImageFile -Path $Path

        $Image.Extension | Should -BeExactly $Extension
        $Image.ContentType | Should -BeExactly $ContentType
        [System.Convert]::ToBase64String($Image.Bytes) | Should -BeExactly ([System.Convert]::ToBase64String($ImageBytes))
    }

    It 'Throws for the unsupported extension .<FileExtension>' -ForEach @(
        @{ FileExtension = 'tiff' }
        @{ FileExtension = 'txt' }
        @{ FileExtension = 'jar' }
    ) {
        $Path = Join-Path -Path $TestDrive -ChildPath "unsupported.$FileExtension"
        [System.IO.File]::WriteAllBytes($Path, $ImageBytes)
        { Get-ModrinthImageFile -Path $Path } | Should -Throw '*unsupported extension*'
    }

    It 'Throws for a file without an extension' {
        $Path = Join-Path -Path $TestDrive -ChildPath 'no-extension'
        [System.IO.File]::WriteAllBytes($Path, $ImageBytes)
        { Get-ModrinthImageFile -Path $Path } | Should -Throw '*unsupported extension*'
    }

    It 'Throws when the file does not exist' {
        { Get-ModrinthImageFile -Path (Join-Path -Path $TestDrive -ChildPath 'missing.png') } | Should -Throw
    }

    It 'Throws when the path is a folder' {
        $Folder = Join-Path -Path $TestDrive -ChildPath 'folder.png'
        $null = New-Item -Path $Folder -ItemType Directory -Force
        { Get-ModrinthImageFile -Path $Folder } | Should -Throw '*was not found*'
    }

}
