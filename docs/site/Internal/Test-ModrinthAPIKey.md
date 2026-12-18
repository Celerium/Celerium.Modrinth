---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Test-ModrinthAPIKey.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-ModrinthAPIKey
---

# Test-ModrinthAPIKey

## SYNOPSIS

Tests the Modrinth token

## SYNTAX

### __AllParameterSets

```
Test-ModrinthAPIKey [[-BaseUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Test-LabrinthAPIKey

## DESCRIPTION

The Test-ModrinthAPIKey cmdlet tests the base URI & token that are defined
by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

The test makes a single GET request to the /user endpoint, which returns the
user that the token belongs to & requires the USER_READ scope

A 200 status code means the token is valid.
A 401 status code means the token
was not accepted or does not have the USER_READ scope

The token is never part of the output

## EXAMPLES

### EXAMPLE 1

```powershell
Test-ModrinthAPIKey
```

Tests the base URI & token that are defined by the Add-ModrinthBaseURI & Add-ModrinthAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-ModrinthAPIKey -BaseUri 'https://staging-api.modrinth.com/v2'
```

Tests the token against the staging API

## PARAMETERS

### -BaseUri

Define the base URI for the Modrinth API connection

By default the value used is the one defined by the Add-ModrinthBaseURI function

```yaml
Type: System.String
DefaultValue: $ModrinthModuleBaseURI
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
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

Endpoint : GET /v2/user


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Test-ModrinthAPIKey.html)
