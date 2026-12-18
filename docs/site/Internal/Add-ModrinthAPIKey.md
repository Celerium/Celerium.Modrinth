---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthAPIKey.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-ModrinthAPIKey
---

# Add-ModrinthAPIKey

## SYNOPSIS

Sets the token used to authenticate API calls

## SYNTAX

### AsPlainText (Default)

```
Add-ModrinthAPIKey [[-ApiKey] <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-ModrinthAPIKey -ApiKeySecureString <securestring> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Add-LabrinthAPIKey
  - Set-LabrinthAPIKey
  - Set-ModrinthAPIKey

## DESCRIPTION

The Add-ModrinthAPIKey cmdlet sets the token which is used to authenticate
API calls made to the Modrinth API

The token can be a personal access token (PAT) or an OAuth access token.
It is
stored in memory as a SecureString & sent in the Authorization header of a request

Personal access tokens are created in Modrinth
    Settings > Personal access tokens (https://modrinth.com/settings/pats)

Most read requests do not require a token.
Give the token only the scopes you need

## EXAMPLES

### EXAMPLE 1

```powershell
Add-ModrinthAPIKey
```

Prompts to enter in the token which will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-ModrinthAPIKey -ApiKeySecureString (Read-Host -Prompt 'Modrinth token' -AsSecureString)
```

Stores a SecureString object as the token

### EXAMPLE 3

```powershell
$env:MODRINTH_API_KEY | Add-ModrinthAPIKey
```

The token is passed in from the pipeline, here from an environment variable

## PARAMETERS

### -ApiKey

Defines your token as plain text

If neither ApiKey nor ApiKeySecureString is defined the cmdlet will prompt
you to enter the token which will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecureString

Input a SecureString object containing the token

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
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

Endpoint : N/A (stores the token in memory, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthAPIKey.html)
