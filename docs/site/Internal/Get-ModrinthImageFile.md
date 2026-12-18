---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthImageFile.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthImageFile
---

# Get-ModrinthImageFile

## SYNOPSIS

Reads an image file that is uploaded to the Modrinth API

## SYNTAX

### __AllParameterSets

```
Get-ModrinthImageFile [-Path] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthImageFile

## DESCRIPTION

The Get-ModrinthImageFile cmdlet reads an image file & returns its bytes, its
extension (the ext query parameter of the image endpoints), & its content type

The extension must be one of the image extensions that the Modrinth API supports:
png, jpg, jpeg, bmp, gif, webp, svg, svgz, & rgb

This is an internal helper function that is used by the icon & gallery functions.
No API request is made

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthImageFile -Path .\icon.png
```

Returns the bytes of icon.png with the extension png & the content type image/png

## PARAMETERS

### -Path

The path of the image file

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

Endpoint : N/A (internal helper, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthImageFile.html)
