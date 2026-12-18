---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthBaseURI.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-ModrinthBaseURI
---

# Add-ModrinthBaseURI

## SYNOPSIS

Sets the base URI for the Modrinth API connection

## SYNTAX

### CustomUri (Default)

```
Add-ModrinthBaseURI [[-BaseUri] <string>] [<CommonParameters>]
```

### Environment

```
Add-ModrinthBaseURI -Environment <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Add-LabrinthBaseURI
  - Set-LabrinthBaseURI
  - Set-ModrinthBaseURI

## DESCRIPTION

The Add-ModrinthBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

Only the scheme, host, & path of the URL are kept, a trailing slash is removed

## EXAMPLES

### EXAMPLE 1

```powershell
Add-ModrinthBaseURI
```

The base URI will use https://api.modrinth.com/v2

### EXAMPLE 2

```powershell
Add-ModrinthBaseURI -Environment Staging
```

The base URI will use https://staging-api.modrinth.com/v2, which is recommended while testing

### EXAMPLE 3

```powershell
'https://myapi.gateway.celerium.org/v2' | Add-ModrinthBaseURI
```

The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org/v2

## PARAMETERS

### -BaseUri

Sets the base URI for the Modrinth API connection

The URL must use https

Default value: https://api.modrinth.com/v2

```yaml
Type: System.String
DefaultValue: https://api.modrinth.com/v2
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: CustomUri
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Environment

Defines the Modrinth environment to use, which sets a predefined base URI

Allowed values:
'Production', 'Staging'

Production  = https://api.modrinth.com/v2
Staging     = https://staging-api.modrinth.com/v2

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Environment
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

Endpoint : N/A (stores the base URI in memory, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Add-ModrinthBaseURI.html)
