function New-ModrinthThreadMessage {
<#
    .SYNOPSIS
        Sends a message to a Modrinth thread

    .DESCRIPTION
        The New-ModrinthThreadMessage cmdlet sends a message to a thread, such as the
        moderation thread of a project or a report

        The fields of the message vary by message type, only the fields that apply to the
        text type (Body, Private, & ReplyingTo) are needed to send a text message. The type
        is always sent & defaults to text

        Requires a token with the THREAD_WRITE scope

    .PARAMETER Id
        The ID of the thread

    .PARAMETER Type
        The type of the message

        Allowed values:
        'status_change', 'text', 'thread_closure', 'deleted'

    .PARAMETER Body
        The text of the message (markdown), only used by the text type

    .PARAMETER Private
        Whether the message is only visible to moderators, only used by the text type

    .PARAMETER ReplyingTo
        The ID of the message that this message replies to, only used by the text type

    .PARAMETER OldStatus
        The old status of the project, only used by the status_change type

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER NewStatus
        The new status of the project, only used by the status_change type

        Allowed values:
        'approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown'

    .PARAMETER AdditionalProperty
        A hashtable of additional API properties to send, such as properties that do not have a
        parameter or properties that must be sent as $null, such as @{ replying_to = $null }

        The parameters of this function replace properties with the same name

    .EXAMPLE
        New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'This is the text of the message.'

        Sends a text message to the thread QQRRSSTT after asking for confirmation & returns the thread

    .EXAMPLE
        New-ModrinthThreadMessage -Id 'QQRRSSTT' -Body 'Thanks!' -ReplyingTo 'SSTTUUVV' -Confirm:$false

        Sends a text message that replies to the message SSTTUUVV without asking for confirmation

    .NOTES
        Endpoint : POST /v2/thread/{id}
        Scope    : THREAD_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/New-ModrinthThreadMessage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('New-LabrinthThreadMessage')]
    param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Id,

        [Parameter(Mandatory = $false)]
        [ValidateSet('status_change', 'text', 'thread_closure', 'deleted')]
        [string]$Type = 'text',

        [Parameter(Mandatory = $false)]
        [string]$Body,

        [Parameter(Mandatory = $false)]
        [bool]$Private,

        [Parameter(Mandatory = $false)]
        [string]$ReplyingTo,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$OldStatus,

        [Parameter(Mandatory = $false)]
        [ValidateSet('approved', 'archived', 'rejected', 'draft', 'unlisted', 'processing', 'withheld', 'scheduled', 'private', 'unknown')]
        [string]$NewStatus,

        [Parameter(Mandatory = $false)]
        [hashtable]$AdditionalProperty
    )

    process {

        $BodyParams = @{
            BoundParameter  = $PSBoundParameters
            Include         = 'Body', 'Private', 'ReplyingTo', 'OldStatus', 'NewStatus'
            InputObject     = $AdditionalProperty
        }
        $RequestBody = ConvertTo-ModrinthApiParameter @BodyParams

        # The type is required by the API, so its default value is always sent
        $RequestBody['type'] = $Type

        if ($PSCmdlet.ShouldProcess("Thread [ $Id ]", "Send a [ $Type ] message")) {
            Invoke-ModrinthRequest -Method POST -ResourceUri "/thread/$([System.Uri]::EscapeDataString($Id))" -Body $RequestBody -Authentication Required
        }

    }

}
