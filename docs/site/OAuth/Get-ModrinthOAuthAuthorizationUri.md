---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: OAuth
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/OAuth/Get-ModrinthOAuthAuthorizationUri.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthOAuthAuthorizationUri
---

# Get-ModrinthOAuthAuthorizationUri

## SYNOPSIS

Builds the Modrinth OAuth authorization URL

## SYNTAX

### __AllParameterSets

```
Get-ModrinthOAuthAuthorizationUri [-ClientId] <string> [-RedirectUri] <string> [-Scope] <string[]>
 [[-State] <string>] [[-AuthorizationUri] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthOAuthAuthorizationUri

## DESCRIPTION

The Get-ModrinthOAuthAuthorizationUri cmdlet builds the URL of the Modrinth OAuth
authorization page that a user is redirected to, to authorize an OAuth application

No request is made, only the URL is built.
The OAuth flow is:
    1.
Redirect the user (browser) to the returned Uri to authorize the application
    2.
Modrinth redirects the user to the redirect URI with a code & the state.
Verify
       that the returned state is the same as the State of this cmdlet's output
    3.
Exchange the code for an access token with New-ModrinthOAuthToken

A state is generated from 32 cryptographically random bytes when -State is not used.
The state protects against cross-site request forgery (CSRF) & clickjacking

The scope identifiers can be found in the backend source code of Modrinth:
https://github.com/modrinth/code/blob/main/apps/labrinth/src/models/v3/pats.rs

The OAuth guide (https://docs.modrinth.com/guide/oauth/) once calls
https://api.modrinth.com/_internal/oauth/token the authorization URL in its text, but
its URL table lists https://modrinth.com/auth/authorize as the authorization page,
which is the URL that is used here.
The token URL is only used to exchange the code

A token is not required

## EXAMPLES

### EXAMPLE 1

```powershell
$Authorization = Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'https://localhost:8080/callback' -Scope 'USER_READ', 'PROJECT_READ'
```

Builds the authorization URL with a random state, redirect the user to $Authorization.Uri &
verify that the state returned to the redirect URI equals $Authorization.State

### EXAMPLE 2

```powershell
Start-Process -FilePath (Get-ModrinthOAuthAuthorizationUri -ClientId 'AABBCCDD' -RedirectUri 'http://localhost:8080/' -Scope 'USER_READ' -State 'my_unique_state').Uri
```

Opens the authorization page in the default browser with the state my_unique_state

## PARAMETERS

### -AuthorizationUri

The URL of the authorization page, must be an https URL

The default is https://modrinth.com/auth/authorize

```yaml
Type: System.String
DefaultValue: https://modrinth.com/auth/authorize
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ClientId

The application identifier (client ID) found in the settings of the application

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

### -RedirectUri

The URI that the user is redirected to after the authorization

The redirect URI must be allowlisted in the settings of the application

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

### -Scope

The scope identifiers (permissions) that the application needs, such as USER_READ & PROJECT_READ

The scopes are joined with a plus sign (+), such as USER_READ+PROJECT_READ.
An item can
also contain multiple scopes that are separated by a plus sign, a comma, or whitespace

```yaml
Type: System.String[]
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

### -State

A value that is unique to this authorization request, it is returned unchanged to the
redirect URI.
Optional but recommended

A cryptographically random state is generated when this parameter is not used

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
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

Endpoint : GET https://modrinth.com/auth/authorize (browser page, the URL is only built, no request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/OAuth/Get-ModrinthOAuthAuthorizationUri.html)
