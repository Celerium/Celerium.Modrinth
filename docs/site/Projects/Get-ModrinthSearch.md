---
document type: cmdlet
external help file: Celerium.Modrinth-Help.xml
grand_parent: Projects
HelpUri: https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthSearch.html
Locale: en-US
Module Name: Celerium.Modrinth
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-ModrinthSearch
---

# Get-ModrinthSearch

## SYNOPSIS

Searches for Modrinth projects

## SYNTAX

### Page (Default)

```
Get-ModrinthSearch [[-Query] <string>] [-Facets <Object[]>] [-Index <string>] [-Offset <int>]
 [-Limit <int>] [-Raw] [<CommonParameters>]
```

### AllResults

```
Get-ModrinthSearch [[-Query] <string>] -AllResults [-Facets <Object[]>] [-Index <string>]
 [-Offset <int>] [-Limit <int>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-LabrinthSearch

## DESCRIPTION

The Get-ModrinthSearch cmdlet searches for projects by a query and/or facets

By default the search results (hits) of a single page are returned.
Use -AllResults
to return the results of every page, the results are written to the pipeline as each
page is received so that Select-Object -First stops the paging early

Use -Raw to return the full response (hits, offset, limit, & total_hits)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-ModrinthSearch -Query 'sodium'
```

Returns the first 10 projects that match the query sodium

### EXAMPLE 2

```powershell
Get-ModrinthSearch -Facets 'project_type:mod', @('categories:fabric', 'categories:quilt') -Index downloads -Limit 25
```

Returns the 25 most downloaded mods that support Fabric or Quilt

### EXAMPLE 3

```powershell
Get-ModrinthSearch -Query 'map' -AllResults | Select-Object -First 250
```

Returns the first 250 results, only the pages needed for 250 results are requested

### EXAMPLE 4

```powershell
(Get-ModrinthSearch -Query 'map' -Raw).total_hits
```

Returns the total number of projects that match the query map

## PARAMETERS

### -AllResults

Returns the results of every page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AllResults
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Facets

The facets used to filter the results, such as categories:forge or versions:1.20.1

Each item is ANDed with the other items.
An item that is an array is a group of
facets that are ORed with each other

'categories:forge', 'versions:1.20.1'
    = categories:forge AND versions:1.20.1

@('versions:1.16.5', 'versions:1.17.1'), 'project_type:modpack'
    = (versions:1.16.5 OR versions:1.17.1) AND project_type:modpack

A string that starts with [ is sent as is, such as '[["categories:forge"],["versions:1.20.1"]]'

The most commonly used facet types are project_type, categories, versions, open_source,
& environment.
The operations :, =, !=, >=, >, <=, & < are supported, such as downloads > 1000

```yaml
Type: System.Object[]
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

### -Index

The sorting method used for sorting search results

Allowed values:
'relevance', 'downloads', 'follows', 'newest', 'updated'

```yaml
Type: System.String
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

### -Limit

The number of results returned by the search (0 - 100)

With -AllResults this is the page size, the default page size is 100

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Offset

The offset into the search.
Skips this number of results

```yaml
Type: System.Int32
DefaultValue: 0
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

### -Query

The query to search for

```yaml
Type: System.String
DefaultValue: ''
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

### -Raw

Returns the full response (hits, offset, limit, & total_hits) instead of only the hits

Cannot be used with -AllResults

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Page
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

Endpoint : GET /v2/search


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthSearch.html)
