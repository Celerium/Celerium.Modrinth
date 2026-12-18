---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthThreadMessage.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthThreadMessage
---

# New-ModrinthThreadMessage

## SYNOPSIS

Sends a message to a Modrinth thread

## SYNTAX

### __AllParameterSets

```
New-ModrinthThreadMessage [-Id] <string> [-Type <string>] [-Body <string>] [-Private <bool>]
 [-ReplyingTo <string>] [-OldStatus <string>] [-NewStatus <string>]
 [-AdditionalProperty <hashtable>] [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthThreadMessage

## DESCRIPTION

The New-ModrinthThreadMessage cmdlet sends a message to a thread, such as the
moderation thread of a project or a report

The fields of the message vary by message type, only the fields that apply to the
text type (Body, Private, & ReplyingTo) are needed to send a text message.
The type
is always sent & defaults to text

Requires a token with the THREAD_WRITE scope

## EXAMPLES

### EXAMPLE 1

```powershell
New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'This is the text of the message.'
```

Sends a text message to the thread QQRRSSTT after asking for confirmation & returns the thread

### EXAMPLE 2

```powershell
New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'Thanks!' -ReplyingTo 'SSTTUUVV' -Confirm:$false
```

Sends a text message that replies to the message SSTTUUVV without asking for confirmation

## PARAMETERS

### -AdditionalProperty

A hashtable of additional API properties to send, such as properties that do not have a
parameter or properties that must be sent as $null, such as @{ replying_to = $null }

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

The text of the message (markdown), only used by the text type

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

The ID of the thread

```yaml
Type: System.String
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

### -NewStatus

The new status of the project, only used by the status_change type

Allowed values:
'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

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

### -OldStatus

The old status of the project, only used by the status_change type

Allowed values:
'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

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

### -Private

Whether the message is only visible to moderators, only used by the text type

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

### -ReplyingTo

The ID of the message that this message replies to, only used by the text type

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

### -Type

The type of the message

Allowed values:
'status_change', 'text', 'thread_closure', 'deleted'

```yaml
Type: System.String
DefaultValue: text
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

## OUTPUTS

## NOTES

Endpoint : POST /v2/thread/{id}
Scope    : THREAD_WRITE


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthThreadMessage.html)
