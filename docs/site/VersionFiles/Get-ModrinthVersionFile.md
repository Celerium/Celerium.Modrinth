---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: VersionFiles
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Get-ModrinthVersionFile.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthVersionFile
---

# Get-ModrinthVersionFile

## SYNOPSIS

Gets a Modrinth version from the hash of one of its files

## SYNTAX

### __AllParameterSets

```
Get-ModrinthVersionFile [-Hash] <string> [-Algorithm <string>] [-Multiple <bool>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthVersionFile

## DESCRIPTION

The Get-ModrinthVersionFile cmdlet gets the version that contains a file with the
defined hash

A token is not required, but it is sent when it is set so that
private & draft versions that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8'
```

Returns the version that contains the file with the sha1 hash 619e250c133106bacc3e3b560839bd4b324dfda8

### EXAMPLE 2

```powershell
(Get-FileHash -Path .\MyMod.jar -Algorithm SHA512).Hash.ToLower() | Get-ModrinthVersionFile -Algorithm sha512 -Multiple $true
```

Returns all of the versions that contain the file MyMod.jar

## PARAMETERS

### -Algorithm

The algorithm of the hash

The algorithm is always sent, the default is sha1

Allowed values:
'sha1', 'sha512'

```yaml
Type: System.String
DefaultValue: sha1
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Hash

The hash of the file, considering its byte content, & encoded in hexadecimal

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Multiple

Whether to return multiple results when looking for this hash

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v2/version_file/{hash}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Get-ModrinthVersionFile.html)
