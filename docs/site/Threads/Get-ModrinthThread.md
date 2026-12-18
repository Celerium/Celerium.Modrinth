---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Threads
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthThread.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthThread
---

# Get-ModrinthThread

## SYNOPSIS

Gets one or more Modrinth threads

## SYNTAX

### ById (Default)

```
Get-ModrinthThread [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthThread -Ids <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthThread

## DESCRIPTION

The Get-ModrinthThread cmdlet gets a thread (such as the moderation thread of a
project or a report) by its ID, or gets multiple threads at once by their IDs

Requires a token with the THREAD_READ scope

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthThread -Id 'QQRRSSTT'
```

Returns the thread with the ID QQRRSSTT & its messages

### EXAMPLE 2

```powershell
(Get-ModrinthReport -Id 'RRSSTTUU').thread_id | Get-ModrinthThread
```

Returns the thread of the report RRSSTTUU

### EXAMPLE 3

```powershell
Get-ModrinthThread -Ids 'QQRRSSTT', 'TTUUVVWW'
```

Returns both threads with a single request

## PARAMETERS

### -Id

The ID of the thread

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

The IDs of the threads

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

Endpoint : GET /v2/thread/{id}
Endpoint : GET /v2/threads
Scope    : THREAD_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Threads/Get-ModrinthThread.html)
