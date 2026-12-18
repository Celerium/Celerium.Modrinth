---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthAPIKey.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthAPIKey
---

# Get-ModrinthAPIKey

## SYNOPSIS

Gets the Modrinth token

## SYNTAX

### __AllParameterSets

```
Get-ModrinthAPIKey [-AsPlainText] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthAPIKey

## DESCRIPTION

The Get-ModrinthAPIKey cmdlet gets the Modrinth token that was defined
by Add-ModrinthAPIKey

By default the token is returned as a SecureString

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthAPIKey
```

Gets the token and returns it as a SecureString

### EXAMPLE 2

```powershell
$Token = Get-ModrinthAPIKey -AsPlainText
```

Gets the token as plain text & stores it in a variable

## PARAMETERS

### -AsPlainText

Decrypt and return the token in plain text

Avoid writing the plain text token to the console, logs, or transcripts

```yaml
Type: System.Management.Automation.SwitchParameter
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : N/A (reads the token from memory, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Get-ModrinthAPIKey.html)
