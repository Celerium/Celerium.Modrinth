---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: VersionFiles
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Remove-ModrinthVersionFile.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthVersionFile
---

# Remove-ModrinthVersionFile

## SYNOPSIS

Deletes a file of a Modrinth version by its hash

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthVersionFile [-Hash] <string> [-Algorithm <string>] [-VersionId <string>] [-WhatIf]
 [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthVersionFile

## DESCRIPTION

The Remove-ModrinthVersionFile cmdlet deletes the file with the defined hash from its version

Requires a token with the VERSION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8'
```

Deletes the file with the sha1 hash 619e250c133106bacc3e3b560839bd4b324dfda8 after asking for confirmation

### EXAMPLE 2

```powershell
Remove-ModrinthVersionFile -Hash '619e250c133106bacc3e3b560839bd4b324dfda8' -VersionId 'IIJJKKLL' -Confirm:$false
```

Deletes the file from the version IIJJKKLL without asking for confirmation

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

### -VersionId

The ID of the version to delete the file from, if multiple files with the same hash exist

```yaml
Type: System.String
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

Endpoint : DELETE /v2/version_file/{hash}
Scope    : VERSION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/VersionFiles/Remove-ModrinthVersionFile.html)
