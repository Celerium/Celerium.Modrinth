---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthMultipartBody.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-ModrinthMultipartBody
---

# ConvertTo-ModrinthMultipartBody

## SYNOPSIS

Creates a multipart/form-data request body

## SYNTAX

### __AllParameterSets

```
ConvertTo-ModrinthMultipartBody [-Data] <Object> [[-File] <hashtable[]>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - ConvertTo-LabrinthMultipartBody

## DESCRIPTION

The ConvertTo-ModrinthMultipartBody cmdlet creates a multipart/form-data request body
that contains a JSON "data" part & one binary part for each file

The Modrinth API uses multipart requests to create projects & versions and to add files
to a version.
The name of each file part must match the names that are listed in the
JSON data, such as the file_parts property of a new version

The body is created in memory as a byte array so that the same code works on
Windows PowerShell 5.1 & PowerShell 7+.
Files are read when the body is created,
so the size of a request is limited by the available memory

This is an internal helper function that is used by the public functions.
No API request is made

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-ModrinthMultipartBody -Data @{ file_parts = @('file0') } -File @{ Name = 'file0'; Path = '.\MyMod.jar' }
```

Returns an object with the Body (byte array) & ContentType (multipart/form-data with the boundary)

## PARAMETERS

### -Data

The object that is sent as the JSON "data" part

```yaml
Type: System.Object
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

### -File

One or more hashtables that describe a file part

Each hashtable must have a Name (the part name) & a Path (the path of the file)
and can have a ContentType.
When no ContentType is defined, it is based on the file extension

```yaml
Type: System.Collections.Hashtable[]
DefaultValue: '@()'
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

Endpoint : N/A (internal helper, no API request is made)


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Internal/ConvertTo-ModrinthMultipartBody.html)
