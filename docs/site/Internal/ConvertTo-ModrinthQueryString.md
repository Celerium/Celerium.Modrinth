---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthQueryString.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-ModrinthQueryString
---

# ConvertTo-ModrinthQueryString

## SYNOPSIS

Converts query parameters into a url encoded query string

## SYNTAX

### __AllParameterSets

```
ConvertTo-ModrinthQueryString [[-QueryParameter] <hashtable>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - ConvertTo-LabrinthQueryString

## DESCRIPTION

The ConvertTo-ModrinthQueryString cmdlet converts & formats a hashtable
of query parameters into a url encoded query string that is appended to
the resource uri of an API call

This is an internal helper function that is used by Invoke-ModrinthRequest

Conversion rules:
    - $null values are skipped
    - Arrays are sent as JSON arrays, such as ids=["AABBCCDD","EEFFGGHH"],
      because the Modrinth API expects JSON encoded arrays in the query string
    - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ssZ
    - Booleans are sent as lowercase true\false
    - Keys are sorted so that the same parameters always create the same query string

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-ModrinthQueryString -QueryParameter @{ ids = 'AABBCCDD','EEFFGGHH' }
```

Returns 'ids=%5B%22AABBCCDD%22%2C%22EEFFGGHH%22%5D'

### EXAMPLE 2

```powershell
ConvertTo-ModrinthQueryString -QueryParameter @{ featured = $true; limit = 10 }
```

Returns 'featured=true&limit=10'

## PARAMETERS

### -QueryParameter

Hashtable of query string parameters, the keys must be the API parameter names

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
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

### System.Collections.Hashtable

{{ Fill in the Description }}

## OUTPUTS

### System.String

{{ Fill in the Description }}

## NOTES

Endpoint : N/A (internal helper, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthQueryString.html)
