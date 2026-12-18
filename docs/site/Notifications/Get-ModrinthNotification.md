---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Notifications
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Notifications/Get-ModrinthNotification.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthNotification
---

# Get-ModrinthNotification

## SYNOPSIS

Gets one or more Modrinth notifications

## SYNTAX

### ById (Default)

```
Get-ModrinthNotification [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthNotification -Ids <string[]> [<CommonParameters>]
```

### ByUser

```
Get-ModrinthNotification -UserId <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthNotification

## DESCRIPTION

The Get-ModrinthNotification cmdlet gets a notification by its ID, gets multiple
notifications at once by their IDs, or gets all notifications of a user

Requires a token with the NOTIFICATION_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthNotification -Id 'NNOOPPQQ'
```

Returns the notification with the ID NNOOPPQQ

### EXAMPLE 2

```powershell
Get-ModrinthNotification -Ids 'NNOOPPQQ', 'RRSSTTUU'
```

Returns both notifications with a single request

### EXAMPLE 3

```powershell
Get-ModrinthNotification -UserId 'my_user'
```

Returns all notifications of the user my_user

## PARAMETERS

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

### -UserId

The ID or username of the user whose notifications are returned

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ByUser
  Position: Named
  IsRequired: true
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

Endpoint : GET /v2/notification/{id}
Endpoint : GET /v2/notifications
Endpoint : GET /v2/user/{id|username}/notifications
Scope    : NOTIFICATION_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Notifications/Get-ModrinthNotification.html)
