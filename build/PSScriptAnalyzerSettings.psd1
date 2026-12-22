# PSScriptAnalyzer settings used by the Pester tests, the CI workflow, & the build scripts
@{
    Severity     = @('Error', 'Warning')

    ExcludeRules = @(
        # Plural nouns are used where the API resource is plural (Get-ModrinthModuleSettings, Set-ModrinthProjectBulk -Ids)
        'PSUseSingularNouns',
        # -ApiKey is a plain text token parameter by design, it is converted to a SecureString immediately
        'PSAvoidUsingPlainTextForPassword',
        # The -ApiKey parameter & the tests convert plain text keys to a SecureString by design
        'PSAvoidUsingConvertToSecureStringWithPlainText'
    )

    Rules        = @{
        PSUseCompatibleSyntax = @{
            Enable          = $true
            TargetVersions  = @('5.1', '7.0')
        }
    }
}
