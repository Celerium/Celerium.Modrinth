---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Tags
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLicense.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthTagLicense
---

# Get-ModrinthTagLicense

## SYNOPSIS

Gets the Modrinth licenses or the text of a license

## SYNTAX

### List (Default)

```
Get-ModrinthTagLicense [<CommonParameters>]
```

### ById

```
Get-ModrinthTagLicense [-Id] <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthTagLicense

## DESCRIPTION

The Get-ModrinthTagLicense cmdlet gets an array of licenses, or gets
the title & body text of a license by its ID

The list of licenses is deprecated by Modrinth, use SPDX IDs instead

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthTagLicense
```

Returns the short identifier & the name of every license

### EXAMPLE 2

```powershell
Get-ModrinthTagLicense -Id 'LGPL-3.0-or-later'
```

Returns the title & body text of the LGPL-3.0-or-later license

### EXAMPLE 3

```powershell
'MIT', 'Apache-2.0' | Get-ModrinthTagLicense
```

Returns the title & body text of the MIT & Apache-2.0 licenses, one request is made for each license

## PARAMETERS

### -Id

The ID of the license to get the text of, such as LGPL-3.0-or-later

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v2/tag/license
Endpoint : GET /v2/tag/license/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Tags/Get-ModrinthTagLicense.html)
