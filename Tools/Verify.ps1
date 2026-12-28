param([switch]$Controls)
$ErrorActionPreference = 'Stop'
Push-Location (Join-Path $PSScriptRoot '..')
try {
    function Invoke-Check($program, [string[]]$arguments) {
        & $program @arguments
        if ($LASTEXITCODE -ne 0) { throw "$program failed ($LASTEXITCODE)" }
    }

    $storage = "$env:APPDATA/Code/User/globalStorage"
    $servers = @(Get-Item "$HOME/.vscode/extensions/johnnymorganz.luau-lsp-*/bin/server.exe")
    if ($servers.Count -ne 1) { throw 'Expected one installed Luau LSP server' }
    $server = $servers[0].FullName
    $formatter = "$storage/johnnymorganz.stylua/stylua.exe"
    $lint = "$storage/kampfkarren.selene-vscode/selene.exe"
    $definitions = "$storage/johnnymorganz.luau-lsp/globalTypes.PluginSecurity.d.luau"
    $runner = '.cache/luau/luau.exe'
    $standard = @('analyze', '--platform', 'standard')

    function Test-Rejection($file, $before, $after, $program, $options, $pattern) {
        $path = "Tests/Control_$([guid]::NewGuid().ToString('N')).luau"
        $source = Get-Content -Raw $file
        if (!$source.Contains($before)) { throw "Missing control target in $file" }
        try {
            [IO.File]::WriteAllText((Join-Path $PWD $path), $source.Replace($before, $after))
            $output = & $program @options $path 2>&1 | Out-String
            $status = $LASTEXITCODE
            Write-Host "Control exit $status" ($output -split "\r?\n" -notmatch '^PASS\s' -join "`n")
            if ($status -eq 0 -or $output -notmatch $pattern) { throw "Expected $pattern" }
        } finally {
            Remove-Item -LiteralPath $path
        }
    }

    Invoke-Check $formatter @('--check', '--syntax', 'Luau', 'ScriptSync', 'Tests')
    Invoke-Check $lint @('ScriptSync', 'Tests')
    Invoke-Check $server @('analyze', '--platform', 'roblox', '--sourcemap', 'FoundationMap.json', '--definitions', "@roblox=$definitions", 'ScriptSync')
    Invoke-Check $server ($standard + 'Tests')
    if ($Controls) {
        Test-Rejection Tests/CatalogCases.luau 'Content.Equipment.Fryer' 'Content.Equipment.Missing' $server $standard 'TypeError:.*Missing'
        Test-Rejection Tests/CatalogCases.luau 'Content.Equipment.Fryer' 'Content.Items.Flour' $server $standard '(?s)TypeError:.*Equipment.*Item'
        Test-Rejection Tests/Run.luau '[Bakery]' 'deliberate mismatch' $runner @() '(?s)(?=.*PASS\s+CAT-04/grant-once)(?=.*cases, 2 failed).*FAIL ENG-03/server-message:.*deliberate mismatch.*Server bootstrap started.*FAIL ENG-03/client-message:.*deliberate mismatch.*Client bootstrap started'
        Invoke-Check $server ($standard + 'Tests')
    }
    Invoke-Check $runner @('Tests/Run.luau')
} finally {
    Pop-Location
}
