---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/Invoke-ModrinthRequest.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-ModrinthRequest
---

# Invoke-ModrinthRequest

## SYNOPSIS

Makes an API request to the Modrinth API

## SYNTAX

### NoBody (Default)

```
Invoke-ModrinthRequest -ResourceUri <string> [-Method <string>] [-QueryParameter <hashtable>]
 [-Headers <hashtable>] [-Authentication <string>] [-Unversioned] [-AllResults] [-SensitiveBody]
 [<CommonParameters>]
```

### JsonBody

```
Invoke-ModrinthRequest -ResourceUri <string> -Body <Object> [-Method <string>]
 [-QueryParameter <hashtable>] [-Headers <hashtable>] [-Authentication <string>] [-Unversioned]
 [-AllResults] [-SensitiveBody] [<CommonParameters>]
```

### RawBody

```
Invoke-ModrinthRequest -ResourceUri <string> -RawBody <byte[]> -ContentType <string>
 [-Method <string>] [-QueryParameter <hashtable>] [-Headers <hashtable>] [-Authentication <string>]
 [-Unversioned] [-AllResults] [-SensitiveBody] [<CommonParameters>]
```

### FormBody

```
Invoke-ModrinthRequest -ResourceUri <string> -FormBody <hashtable> [-Method <string>]
 [-QueryParameter <hashtable>] [-Headers <hashtable>] [-Authentication <string>] [-Unversioned]
 [-AllResults] [-SensitiveBody] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Invoke-LabrinthRequest

## DESCRIPTION

The Invoke-ModrinthRequest cmdlet invokes an API request to the Modrinth (Labrinth) API

This is an internal function that is used by all public functions, it can also be used
to call an endpoint directly

- The base URI is defined by Add-ModrinthBaseURI (default: https://api.modrinth.com/v2)
- The token defined by Add-ModrinthAPIKey is sent in the Authorization header.
Most read
  requests do not require a token, it is only sent when it is set or when it is required
- The uniquely identifying User-Agent header that the Modrinth API requires is always sent
- Query parameter arrays are sent as JSON arrays, such as ids=["AABBCCDD","EEFFGGHH"]
- Rate limits (HTTP 429) are retried after the number of seconds in the X-Ratelimit-Reset header
- GET requests are also retried after network errors & HTTP 502, 503, & 504 responses.
  Other requests are never sent twice because they could be applied twice
- API errors ({ "error": "...", "description": "..." }) are returned as terminating errors

The token & any request body marked as sensitive are masked in the
Invoke_ModrinthRequest_Parameters debug variable

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-ModrinthRequest -ResourceUri '/project/sodium'
```

Returns the project with the slug sodium

### EXAMPLE 2

```powershell
Invoke-ModrinthRequest -ResourceUri '/search' -QueryParameter @{ query = 'sodium'; limit = 100 } -AllResults
```

Returns every search result by requesting every page of the results

### EXAMPLE 3

```powershell
Invoke-ModrinthRequest -Method PATCH -ResourceUri '/project/AABBCCDD' -Body @{ title = 'My project' } -Authentication Required
```

Sends a write request with a JSON body

## PARAMETERS

### -AllResults

Returns all results of an offset based paged endpoint (offset, limit, & total_hits), such as /search

The results (hits) of each page are written to the pipeline as soon as the page is received
so the paging stops when a downstream command, such as Select-Object -First, stops the pipeline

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

### -Authentication

Defines when the token defined by Add-ModrinthAPIKey is sent

Allowed values:
'Optional', 'Required', 'None'

Optional    - The token is sent when it is set (default)
Required    - The token is sent & an error is thrown when it is not set
None        - The token is never sent

```yaml
Type: System.String
DefaultValue: Optional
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

Object that is sent as the JSON request body

A string is sent as is & must already be JSON

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: JsonBody
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ContentType

The content type of -RawBody

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: RawBody
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FormBody

Hashtable that is sent as an application/x-www-form-urlencoded request body

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: FormBody
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Headers

Hashtable of additional request headers

The Authorization header can only be defined here when -Authentication is None,
the User-Agent header cannot be changed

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

### -Method

Defines the type of API method to use

Allowed values:
'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

```yaml
Type: System.String
DefaultValue: GET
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

### -QueryParameter

Hashtable of query string parameters that are appended to the resource uri

The keys must be the API parameter names, see ConvertTo-ModrinthQueryString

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

### -RawBody

Byte array that is sent as the request body as is, such as an image file or a multipart body

Requires -ContentType

```yaml
Type: System.Byte[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: RawBody
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResourceUri

Defines the resource uri (url) path to use when creating the API call, such as /project/AABBCCDD

The path is appended to the base URI defined by Add-ModrinthBaseURI

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -SensitiveBody

Masks the request body in the Invoke_ModrinthRequest_Parameters debug variable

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

### -Unversioned

Sends the request to the root of the API host instead of the versioned base URI,
for example https://api.modrinth.com instead of https://api.modrinth.com/v2

Used by endpoints that are not part of a versioned API, such as /updates & /_internal/oauth/token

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

Endpoint : N/A (sends a request to any endpoint)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/Invoke-ModrinthRequest.html)
