---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Notifications
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Notifications/Set-ModrinthNotification.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-ModrinthNotification
---

# Set-ModrinthNotification

## SYNOPSIS

Marks one or more Modrinth notifications as read

## SYNTAX

### ById (Default)

```
Set-ModrinthNotification [-Id] <string> [-WhatIf] [-Confirm] [<CommonParameters>]
```

### Multiple

```
Set-ModrinthNotification -Ids <string[]> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-LabrinthNotification

## DESCRIPTION

The Set-ModrinthNotification cmdlet marks a notification, or multiple
notifications at once, as read

Requires a token with the NOTIFICATION_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
Set-ModrinthNotification -Id 'NNOOPPQQ'
```

Marks the notification NNOOPPQQ as read after asking for confirmation

### EXAMPLE 2

```powershell
Set-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU' -Confirm:$false
```

Marks both notifications as read with a single request without asking for confirmation

### EXAMPLE 3

```powershell
Get-ModrinthNotification -UserId 'my_user' | Where-Object { -not $_.read } | ForEach-Object { $_.id } | Set-ModrinthNotification
```

Marks every unread notification of the user my_user as read, one request is made for each notification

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

Endpoint : PATCH /v2/notification/{id}
Endpoint : PATCH /v2/notifications
Scope    : NOTIFICATION_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Notifications/Set-ModrinthNotification.html)
