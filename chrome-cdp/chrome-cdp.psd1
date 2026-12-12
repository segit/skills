@{
    RootModule        = 'chrome-cdp.psm1'
    ModuleVersion     = '1.1.0'
    GUID              = '33d3ed44-9d79-4b2b-831e-555817ebc1ed'
    Description       = 'Start a separate Chrome instance, on its own temp user data dir, with the DevTools Protocol on a free port.'
    FunctionsToExport = @('Start-ChromeCdp')
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
}
