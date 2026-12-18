---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/Remove-ModrinthThreadMessage.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthThreadMessage
---

# Remove-ModrinthThreadMessage

## SYNOPSIS

Deletes a Modrinth thread message

## SYNTAX

### __AllParameterSets

```
Remove-ModrinthThreadMessage [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthThreadMessage

## DESCRIPTION

The Remove-ModrinthThreadMessage cmdlet deletes a message of a thread

Requires a token with the THREAD_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthThreadMessage -Id 'IIJJKKLL'
```

Deletes the message IIJJKKLL after asking for confirmation

### EXAMPLE 2

```powershell
Remove-ModrinthThreadMessage -Id 'IIJJKKLL' -Confirm:$false
```

Deletes the message IIJJKKLL without asking for confirmation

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

The ID of the message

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

Endpoint : DELETE /v2/message/{id}
Scope    : THREAD_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/Remove-ModrinthThreadMessage.html)
