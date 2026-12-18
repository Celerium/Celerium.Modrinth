function Get-ModrinthSearch {
<#
    .SYNOPSIS
        Searches for Modrinth projects

    .DESCRIPTION
        The Get-ModrinthSearch cmdlet searches for projects by a query and/or facets

        By default the search results (hits) of a single page are returned. Use -AllResults
        to return the results of every page, the results are written to the pipeline as each
        page is received so that Select-Object -First stops the paging early

        Use -Raw to return the full response (hits, offset, limit, & total_hits)

    .PARAMETER Query
        The query to search for

    .PARAMETER Facets
        The facets used to filter the results, such as categories:forge or versions:1.20.1

        Each item is ANDed with the other items. An item that is an array is a group of
        facets that are ORed with each other

        'categories:forge', 'versions:1.20.1'
            = categories:forge AND versions:1.20.1

        @('versions:1.16.5', 'versions:1.17.1'), 'project_type:modpack'
            = (versions:1.16.5 OR versions:1.17.1) AND project_type:modpack

        A string that starts with [ is sent as is, such as '[["categories:forge"],["versions:1.20.1"]]'

        The most commonly used facet types are project_type, categories, versions, open_source,
        & environment. The operations :, =, !=, >=, >, <=, & < are supported, such as downloads > 1000

    .PARAMETER Index
        The sorting method used for sorting search results

        Allowed values:
        'relevance', 'downloads', 'follows', 'newest', 'updated'

    .PARAMETER Offset
        The offset into the search. Skips this number of results

    .PARAMETER Limit
        The number of results returned by the search (0 - 100)

        With -AllResults this is the page size, the default page size is 100

    .PARAMETER AllResults
        Returns the results of every page

    .PARAMETER Raw
        Returns the full response (hits, offset, limit, & total_hits) instead of only the hits

        Cannot be used with -AllResults

    .EXAMPLE
        Get-ModrinthSearch -Query 'sodium'

        Returns the first 10 projects that match the query sodium

    .EXAMPLE
        Get-ModrinthSearch -Facets 'project_type:mod', @('categories:fabric', 'categories:quilt') -Index downloads -Limit 25

        Returns the 25 most downloaded mods that support Fabric or Quilt

    .EXAMPLE
        Get-ModrinthSearch -Query 'map' -AllResults | Select-Object -First 250

        Returns the first 250 results, only the pages needed for 250 results are requested

    .EXAMPLE
        (Get-ModrinthSearch -Query 'map' -Raw).total_hits

        Returns the total number of projects that match the query map

    .NOTES
        Endpoint : GET /v2/search

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Projects/Get-ModrinthSearch.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Page')]
    [Alias('Get-LabrinthSearch')]
    param (
        [Parameter(Mandatory = $false, Position = 0)]
        [string]$Query,

        [Parameter(Mandatory = $false)]
        [object[]]$Facets,

        [Parameter(Mandatory = $false)]
        [ValidateSet('relevance', 'downloads', 'follows', 'newest', 'updated')]
        [string]$Index,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$Offset,

        [Parameter(Mandatory = $false)]
        [ValidateRange(0, 100)]
        [int]$Limit,

        [Parameter(Mandatory = $true, ParameterSetName = 'AllResults')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false, ParameterSetName = 'Page')]
        [switch]$Raw
    )

    process {

        Write-Verbose "[ $($MyInvocation.MyCommand.Name) ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameter set"

        $QueryParameter = ConvertTo-ModrinthApiParameter -BoundParameter $PSBoundParameters -Include 'Query', 'Index', 'Offset', 'Limit'

        if ($PSBoundParameters.ContainsKey('Facets') -and $Facets) {

            if ($Facets.Count -eq 1 -and $Facets[0] -is [string] -and $Facets[0].TrimStart().StartsWith('[')) {
                $QueryParameter['facets'] = $Facets[0]
            }
            else {
                # Every item is an AND group, the facets inside a group are ORed
                $Groups = New-Object -TypeName System.Collections.Generic.List[string[]]
                foreach ($Item in $Facets) { $Groups.Add([string[]]@($Item | ForEach-Object { [string]$_ })) }
                $QueryParameter['facets'] = ConvertTo-Json -InputObject $Groups.ToArray() -Compress -Depth 5
            }

        }

        if ($AllResults) {
            Invoke-ModrinthRequest -Method GET -ResourceUri '/search' -QueryParameter $QueryParameter -AllResults
            return
        }

        $Response = Invoke-ModrinthRequest -Method GET -ResourceUri '/search' -QueryParameter $QueryParameter

        if ($Raw) { $Response }
        else { $Response.hits }

    }

}
