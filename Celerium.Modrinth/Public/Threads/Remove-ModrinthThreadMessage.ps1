function Remove-ModrinthThreadMessage {
<#
    .SYNOPSIS
        Deletes a Modrinth thread message

    .DESCRIPTION
        The Remove-ModrinthThreadMessage cmdlet deletes a message of a thread

        Requires a token with the THREAD_WRITE scope

    .PARAMETER Id
        The ID of the message

    .EXAMPLE
        Remove-ModrinthThreadMessage -Id 'IIJJKKLL'

        Deletes the message IIJJKKLL after asking for confirmation

    .EXAMPLE
        Remove-ModrinthThreadMessage -Id 'IIJJKKLL' -Confirm:$false

        Deletes the message IIJJKKLL without asking for confirmation

    .NOTES
        Endpoint : DELETE /v2/message/{id}
        Scope    : THREAD_WRITE

    .LINK
        https://celerium.github.io/Celerium.Modrinth/site/Threads/Remove-ModrinthThreadMessage.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    [Alias('Remove-LabrinthThreadMessage')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Id
    )

    process {

        if ($PSCmdlet.ShouldProcess("Message [ $Id ]", 'Delete')) {
            Invoke-ModrinthRequest -Method DELETE -ResourceUri "/message/$([System.Uri]::EscapeDataString($Id))" -Authentication Required
        }

    }

}
