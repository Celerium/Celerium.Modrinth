---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/Set-ModrinthReport.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthReport
---

# Set-ModrinthReport

## SYNOPSIS

Modifies a Modrinth report

## SYNTAX

### __AllParameterSets

```
Set-ModrinthReport [-Id] <string> [-Body <string>] [-Closed <bool>]
 [-AdditionalProperty <hashtable>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthReport

## DESCRIPTION

The Set-ModrinthReport cmdlet modifies the contents of a report or closes/reopens it

Only the parameters that are used are sent, all other properties of the report are not changed

Requires a token with the REPORT_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthReport -Id 'RRSSTTUU' -Body 'This is the updated explanation of the report'
```

Changes the contents of the report RRSSTTUU after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthReport -Id 'RRSSTTUU' -Closed $true -Confirm:$false
```

Closes the report RRSSTTUU without asking for confirmation

## PARAMETERS

### -AdditionalProperty

A hashtable of additional API properties to send, such as properties that do not have a parameter

The parameters of this function replace properties with the same name

```yaml
Type: System.Collections.Hashtable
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

### -Body

The contents of the report (markdown)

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

### -Closed

Whether the report (& its thread) should be closed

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

The ID of the report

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

Endpoint : PATCH /v2/report/{id}
Scope    : REPORT_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/Set-ModrinthReport.html)
