---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: VersionFiles
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileUpdate.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthVersionFileUpdate
---

# New-ModrinthVersionFileUpdate

## SYNOPSIS

Gets the latest Modrinth version of one or more projects from file hashes

## SYNTAX

### ByHash (Default)

```
New-ModrinthVersionFileUpdate [-Hash] <string> -Loaders <string[]> -GameVersions <string[]>
 [-Algorithm <string>] [-VersionTypes <string[]>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Multiple

```
New-ModrinthVersionFileUpdate -Hashes <string[]> -Loaders <string[]> -GameVersions <string[]>
 [-Algorithm <string>] [-VersionTypes <string[]>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthVersionFileUpdate

## DESCRIPTION

The New-ModrinthVersionFileUpdate cmdlet gets the latest version of the project of a file,
or of the projects of multiple files, that matches the defined loaders & game versions

This is a read-only lookup that is sent as a POST request, nothing is created or modified

A token is not required, but it is sent when it is set so that
private & draft versions that the token can access are returned

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthVersionFileUpdate -Hash '619e250c133106bacc3e3b560839bd4b324dfda8' -Loaders 'fabric' -GameVersions '1.20.1'
```

Returns the latest Fabric version for Minecraft 1.20.1 of the project of the file

### EXAMPLE 2

```powershell
$Hashes = (Get-ChildItem -Path .\mods -Filter *.jar | Get-FileHash -Algorithm SHA512).Hash.ToLower()
```
New-ModrinthVersionFileUpdate -Hashes $Hashes -Algorithm sha512 -Loaders 'fabric', 'quilt' -GameVersions '1.20.1' -VersionTypes release

Returns the latest Fabric or Quilt release for Minecraft 1.20.1 of the projects of all of the jar files in the mods folder

## PARAMETERS

### -Algorithm

The algorithm of the hash(es)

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

### -GameVersions

The game versions that the latest version must support, such as 1.20.1

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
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
- Name: ByHash
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Hashes

The hashes of the files

The results are returned as an object with a property for each hash that was found

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Multiple
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Loaders

The loaders that the latest version must support, such as fabric

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -VersionTypes

The release channels that the latest version can have

Allowed values:
'release', 'beta', 'alpha'

```yaml
Type: System.String[]
DefaultValue: ''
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : POST /v2/version_file/{hash}/update
Endpoint : POST /v2/version_files/update


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/New-ModrinthVersionFileUpdate.html)
