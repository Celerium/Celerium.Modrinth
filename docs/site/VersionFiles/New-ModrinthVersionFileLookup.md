---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: VersionFiles
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileLookup.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthVersionFileLookup
---

# New-ModrinthVersionFileLookup

## SYNOPSIS

Gets Modrinth versions from the hashes of their files

## SYNTAX

### __AllParameterSets

```
New-ModrinthVersionFileLookup [-Hashes] <string[]> [-Algorithm <string>] [-WhatIf] [-Confirm]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthVersionFileLookup

## DESCRIPTION

The New-ModrinthVersionFileLookup cmdlet gets the versions that contain the files with
the defined hashes with a single request

The results are returned as an object with a property for each hash that was found

This is a read-only lookup that is sent as a POST request, nothing is created or modified

A token is not required, but it is sent when it is set so that
private & draft versions that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthVersionFileLookup -Hashes '619e250c133106bacc3e3b560839bd4b324dfda8', 'aaaabbbbccccddddeeeeffffgggghhhhiiiijjjj'
```

Returns the versions that contain the files with the sha1 hashes

### EXAMPLE 2

```powershell
$Hashes = (Get-ChildItem -Path .\mods -Filter *.jar | Get-FileHash -Algorithm SHA512).Hash.ToLower()
```
New-ModrinthVersionFileLookup -Hashes $Hashes -Algorithm sha512

Returns the versions of all of the jar files in the mods folder

## PARAMETERS

### -Algorithm

The algorithm of the hashes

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

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -Hashes

The hashes of the files, considering their byte content, & encoded in hexadecimal

```yaml
Type: System.String[]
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

## OUTPUTS

## NOTES

Endpoint : POST /v2/version_files


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileLookup.html)
