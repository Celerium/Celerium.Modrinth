---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: OAuth
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/OAuth/New-ModrinthOAuthToken.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: POST
PlatyPS schema version: 2024-05-01
title: New-ModrinthOAuthToken
---

# New-ModrinthOAuthToken

## SYNOPSIS

Exchanges a Modrinth OAuth authorization code for an access token

## SYNTAX

### __AllParameterSets

```
New-ModrinthOAuthToken [-Code] <string> [-ClientId] <string> [-RedirectUri] <string>
 [-ClientSecret] <securestring> [-WhatIf] [-Confirm] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - New-LabrinthOAuthToken

## DESCRIPTION

The New-ModrinthOAuthToken cmdlet exchanges the authorization code that was returned
to the redirect URI of an OAuth application for an access token

Use Get-ModrinthOAuthAuthorizationUri to build the authorization URL that returns the code

The request is authenticated with the client secret of the application instead of a token,
the token defined by Add-ModrinthAPIKey is never sent.
The client secret is only converted
to plain text immediately before the request, the code, client secret, & access token are
never written to the verbose stream, errors, or the debug variable

The access token is returned as a SecureString, it can be used with
Add-ModrinthAPIKey -ApiKeySecureString

The confirmation impact is Low because an access token is created but no Modrinth
resource is changed

## EXAMPLES

### EXAMPLE 1

```powershell
$Token = New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret (Read-Host -Prompt 'Client secret' -AsSecureString); Add-ModrinthAPIKey -ApiKeySecureString $Token.AccessToken
```

Exchanges the code for an access token & uses the access token for the following requests

### EXAMPLE 2

```powershell
(New-ModrinthOAuthToken -Code $Code -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -ClientSecret $ClientSecret -Confirm:$false).ExpiresAt
```

Exchanges the code for an access token without asking for confirmation & returns
the date (UTC) that the access token expires

## PARAMETERS

### -ClientId

The application identifier (client ID), the same as in the authorization request

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ClientSecret

The client secret of the application as a SecureString

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Code

The authorization code that was returned to the redirect URI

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

### -RedirectUri

The redirect URI that was redirected to after the authorization

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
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

## OUTPUTS

## NOTES

Endpoint : POST /_internal/oauth/token


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/OAuth/New-ModrinthOAuthToken.html)
