---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Versions
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Versions/Remove-ModrinthVersion.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthVersion
---

# Remove-ModrinthVersion

## SYNOPSIS

Deletes a Modrinth version

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthVersion [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthVersion

## DESCRIPTION

The Remove-ModrinthVersion cmdlet deletes a version & its files

Requires a token with the VERSION_DELETE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthVersion -Id 'IIJJKKLL'
```

Deletes the version IIJJKKLL after asking for confirmation

### EXAMPLE 2

```powershell
'IIJJKKLL', 'MMNNOOPP' | Remove-ModrinthVersion -Confirm:$false
```

Deletes the versions IIJJKKLL & MMNNOOPP without asking for confirmation

## PARAMETERS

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

### -Id

The ID of the version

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

Endpoint : DELETE /v2/version/{id}
Scope    : VERSION_DELETE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Versions/Remove-ModrinthVersion.html)
