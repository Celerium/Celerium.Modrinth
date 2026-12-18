---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Users
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUser.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthUser
---

# Get-ModrinthUser

## SYNOPSIS

Gets one or more Modrinth users

## SYNTAX

### Authenticated (Default)

```
Get-ModrinthUser [<CommonParameters>]
```

### ById

```
Get-ModrinthUser [-Id] <string> [<CommonParameters>]
```

### Multiple

```
Get-ModrinthUser -Ids <string[]> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthUser

## DESCRIPTION

The Get-ModrinthUser cmdlet gets the user of the token, gets a user by
its ID or username, or gets multiple users at once by their IDs

The Authenticated parameter set (the default) returns the user that owns the token &
requires a token with the USER_READ scope

The ById & Multiple parameter sets do not require a token, but it is sent when it is set

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthUser
```

Returns the user that owns the token

### EXAMPLE 2

```powershell
Get-ModrinthUser -Id 'my_user'
```

Returns the user with the username my_user

### EXAMPLE 3

```powershell
'my_user', 'EEFFGGHH' | Get-ModrinthUser
```

Returns both users, one request is made for each user

### EXAMPLE 4

```powershell
Get-ModrinthUser -Ids 'AABBCCDD', 'EEFFGGHH'
```

Returns both users with a single request

## PARAMETERS

### -Id

The ID or username of the user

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

The IDs of the users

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

Endpoint : GET /v2/user
Endpoint : GET /v2/user/{id|username}
Endpoint : GET /v2/users
Scope    : USER_READ


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Users/Get-ModrinthUser.html)
