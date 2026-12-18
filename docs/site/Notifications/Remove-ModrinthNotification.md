---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Notifications
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Notifications/Remove-ModrinthNotification.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-ModrinthNotification
---

# Remove-ModrinthNotification

## SYNOPSIS

Deletes one or more Modrinth notifications

## SYNTAX

### ById (Default)

```
Remove-ModrinthNotification [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Multiple

```
Remove-ModrinthNotification -Ids <string[]> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Remove-LabrinthNotification

## DESCRIPTION

The Remove-ModrinthNotification cmdlet deletes a notification, or multiple
notifications at once

Requires a token with the NOTIFICATION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-ModrinthNotification -Id 'NNOOPPQQ'
```

Deletes the notification NNOOPPQQ after asking for confirmation

### EXAMPLE 2

```powershell
Remove-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false
```

Deletes both notifications with a single request without asking for confirmation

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

The ID of the notification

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

### -Ids

The IDs of the notifications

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

Endpoint : DELETE /v2/notification/{id}
Endpoint : DELETE /v2/notifications
Scope    : NOTIFICATION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Notifications/Remove-ModrinthNotification.html)
