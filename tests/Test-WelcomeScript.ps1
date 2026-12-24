# Run this harness under each target runtime; no external modules are required.
$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path $PSScriptRoot -Parent
$scriptPath = Join-Path $repositoryRoot 'src/Start-SolutionBootstrapper.ps1'
if (-not (Test-Path -LiteralPath $scriptPath)) {
    throw 'Production script is missing: src/Start-SolutionBootstrapper.ps1'
}

$fixtureRoot = Join-Path $repositoryRoot ('tmp-welcome-' + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $fixtureRoot
Copy-Item -LiteralPath $scriptPath -Destination $fixtureRoot
$scriptPath = Join-Path $fixtureRoot 'Start-SolutionBootstrapper.ps1'
try {

$targetDirectory = Join-Path $fixtureRoot 'target'
$null = New-Item -ItemType Directory -Path $targetDirectory

$parseTokens = $null
$parseErrors = $null
$null = [System.Management.Automation.Language.Parser]::ParseFile(
    $scriptPath, [ref]$parseTokens, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) { throw "Production script has parsing errors: $parseErrors" }

$spec = Get-Content -LiteralPath (Join-Path $repositoryRoot 'specs/001-welcome-script/spec.md') -Raw
$displayBlocks = [regex]::Matches($spec, '(?s)```text\r?\n(.*?)\r?\n```')
if ($displayBlocks.Count -ne 2) { throw 'Expected banner and publisher fixtures in specification.' }
$expectedOutput = ($displayBlocks[0].Groups[1].Value + "`n`n" +
    $displayBlocks[1].Groups[1].Value + "`n" +
    ('-' * 72) + "`n`n" +
    'Welcome to Onyx Open Labs Solution Bootstrapper' + "`n`n" +
    'Initialize the standard repository folders in the current directory? [y/N]').Replace("`r", '')
$runtimePath = (Get-Process -Id $PID).Path

foreach ($scenario in @('open-pipe', 'redirected-confirmation')) {
    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $runtimePath
    $startInfo.Arguments = '-NoProfile -File "' + $scriptPath + '"'
    $startInfo.WorkingDirectory = $targetDirectory
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $child = New-Object System.Diagnostics.Process
    $child.StartInfo = $startInfo
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $null = $child.Start()
        $stdoutTask = $child.StandardOutput.ReadToEndAsync()
        $stderrTask = $child.StandardError.ReadToEndAsync()
        if ($scenario -eq 'redirected-confirmation') { $child.StandardInput.WriteLine('yes') }
        # Keep stdin open deliberately: an unconditional ReadLine would hang here.
        if (-not $child.WaitForExit(5000)) { throw "${scenario}: child exceeded five-second limit." }
        $timer.Stop()
        $stdout = $stdoutTask.GetAwaiter().GetResult().Replace("`r", '').TrimEnd("`n")
        $stderr = $stderrTask.GetAwaiter().GetResult()
        if ($timer.Elapsed.TotalSeconds -gt 5) { throw "${scenario}: failure was too slow." }
        if ($child.ExitCode -eq 0) { throw "${scenario}: expected unsuccessful process result." }
        if ($stdout -cne $expectedOutput) { throw "${scenario}: display does not match specification/order." }
        if (Get-ChildItem -LiteralPath $targetDirectory -Force) {
            throw "${scenario}: redirected input must never write to the target."
        }
        $events = @($stderr -split '\r?\n' | Where-Object { $_.StartsWith('{') } |
            ForEach-Object { $_ | ConvertFrom-Json })
        if ($events.Count -ne 1) { throw "${scenario}: expected exactly one JSON event." }
        $event = $events[0]
        foreach ($field in @('timestamp', 'level', 'message', 'event.name', 'service.name', 'environment', 'reason')) {
            if (-not $event.$field) { throw "${scenario}: missing diagnostic field $field." }
        }
        if ($event.level -cne 'Error' -or $event.'event.name' -cne 'bootstrapper.input.failed' -or
            $event.'service.name' -cne 'solution-bootstrapper-cli' -or
            $event.environment -cne 'local' -or $event.reason -cne 'input.redirected') {
            throw "${scenario}: unexpected diagnostic values."
        }
        # Newer ConvertFrom-Json versions materialize ISO timestamps as DateTime.
        $timestamp = if ($event.timestamp -is [DateTime]) {
            [DateTimeOffset]::new($event.timestamp)
        } else {
            [DateTimeOffset]::Parse($event.timestamp)
        }
        if ($timestamp.Offset -ne [TimeSpan]::Zero -or
            $event.message -notmatch 'interactive console' -or $event.message -notmatch 'Enter') {
            throw "${scenario}: timestamp or actionable message is invalid."
        }
        if (($event | ConvertTo-Json -Compress) -match [regex]::Escape($repositoryRoot)) {
            throw "${scenario}: diagnostic exposed repository path."
        }
        Write-Output ('PASS {0}: exit={1}, elapsed={2:N3}s; exact display and JSON diagnostic.' -f
            $scenario, $child.ExitCode, $timer.Elapsed.TotalSeconds)
    }
    finally {
        if ($child.Id -and -not $child.HasExited) { $child.Kill(); $child.WaitForExit() }
        $child.Dispose()
    }
}
Write-Output "PASS parser and redirected-input contracts on PowerShell $($PSVersionTable.PSVersion)."
if (Test-Path -LiteralPath (Join-Path $fixtureRoot 'Start-SolutionBootstrapper.log')) {
    throw 'Default invocation unexpectedly created a log.'
}
Write-Output 'PASS default failure paths create no log in isolated script directory.'
}
finally {
    $resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
    $workspacePrefix = [IO.Path]::GetFullPath($repositoryRoot).TrimEnd('\') + '\'
    if (-not $resolvedFixture.StartsWith($workspacePrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Refusing cleanup outside workspace.'
    }
    Remove-Item -LiteralPath $resolvedFixture -Recurse -Force
}
