# PSScriptAnalyzer settings for the Pester tests
#
# Pester runs BeforeAll, BeforeDiscovery, & It blocks in separate scopes, so the variable & parameter
# usage rules report false positives in test files. Every other rule of the main settings is used
@{
    Severity     = @('Error', 'Warning')

    ExcludeRules = @(
        'PSUseSingularNouns',
        'PSAvoidUsingPlainTextForPassword',
        'PSUseDeclaredVarsMoreThanAssignments',
        'PSReviewUnusedParameter',
        # Tests read & reset module state in the global scope & define small test data helper functions
        'PSAvoidGlobalVars',
        'PSUseShouldProcessForStateChangingFunctions'
    )

    Rules        = @{
        PSUseCompatibleSyntax = @{
            Enable          = $true
            TargetVersions  = @('5.1', '7.0')
        }
    }
}
