# Dependency-free behavioral harness. All storage belongs to this test invocation.
$ErrorActionPreference = 'Stop'
$repositoryRoot = Split-Path $PSScriptRoot -Parent
$sourcePath = Join-Path $repositoryRoot 'src/Start-SolutionBootstrapper.ps1'
$fixtureRoot = Join-Path $repositoryRoot ('tmp-console-log-' + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $fixtureRoot
$fixtureScript = Join-Path $fixtureRoot 'Start-SolutionBootstrapper.ps1'
Copy-Item -LiteralPath $sourcePath -Destination $fixtureScript

function Assert-True($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

if (-not ('ConsoleLoggingHost' -as [type])) {
    Add-Type -Path (Join-Path $PSScriptRoot 'ConsoleLoggingHost.cs')
}

function Invoke-TestSession {
    param([string]$InputText = '', [string]$Mode = 'enabled', [bool]$Cancel = $false, [Action]$OnRead, [Nullable[bool]]$TextLogging,
        [string]$TargetDirectory = (Get-Location).Path)
    $testHost = New-Object ConsoleLoggingHost
    $testHost.TestUI.Input = $InputText
    $testHost.TestUI.Cancel = $Cancel
    $testHost.TestUI.OnRead = $OnRead
    $runspace = [runspacefactory]::CreateRunspace($testHost)
    $pipeline = [powershell]::Create()
    $stderr = New-Object IO.StringWriter
    $originalStderr = [Console]::Error
    try {
        $runspace.Open()
        $null = $runspace.SessionStateProxy.Path.SetLocation([WildcardPattern]::Escape($TargetDirectory))
        # Logging degradation must stay recoverable under strict caller preferences.
        $runspace.SessionStateProxy.SetVariable('WarningPreference', 'Stop')
        $runspace.SessionStateProxy.SetVariable('ErrorActionPreference', 'Stop')
        $pipeline.Runspace = $runspace
        $null = $pipeline.AddCommand($fixtureScript)
        if ($Mode -ne 'omitted') { $null = $pipeline.AddParameter('EnableLogging', ($Mode -eq 'enabled')) }
        if ($PSBoundParameters.ContainsKey('TextLogging')) { $null = $pipeline.AddParameter('EnableTextLogging', $TextLogging) }
        [Console]::SetError($stderr)
        $invocationFailed = $false
        try { $result = @($pipeline.Invoke()) }
        catch [System.Management.Automation.MethodInvocationException] {
            # Expected terminating input errors/cancellation are observable results.
            $invocationFailed = $true
            $result = @()
        }
        return @{ Output = $result; Errors = @($pipeline.Streams.Error); Stderr = $stderr.ToString(); Failed = ($invocationFailed -or $pipeline.HadErrors) }
    }
    finally {
        [Console]::SetError($originalStderr)
        $stderr.Dispose()
        $pipeline.Dispose()
        $runspace.Dispose()
    }
}

function Read-TestEvents {
    @(Get-Content -LiteralPath $logPath -Encoding UTF8 | Where-Object { $_.StartsWith('{') } |
        ForEach-Object { $_ | ConvertFrom-Json })
}

function Assert-CompleteSession($Events) {
    $expectedOutput = @(
        '', 'Onyx Open Labs Solution Bootstrapper', 'Version: 1.0.0', '', # x-release-please-version
        'Published by Onyx Open Labs | MIT License (see LICENSE)',
        'GitHub: https://github.com/onyx-open-labs',
        '------------------------------------------------------------------------', '',
        'Welcome to Onyx Open Labs Solution Bootstrapper', '',
        'Initialize the standard repository folders in the current directory? [y/N]'
    )
    Assert-True ($Events.Count -eq 14) 'Success must contain exactly 14 events.'
    Assert-True ($Events[0].'event.name' -ceq 'bootstrapper.session.started' -and $Events[0].type -ceq 'session') 'Start must precede display.'
    for ($index = 0; $index -lt 11; $index++) {
        $event = $Events[$index + 1]
        Assert-True ($event.'event.name' -ceq 'bootstrapper.console.output' -and $event.type -ceq 'output' -and $event.stream -ceq 'output' -and $event.content -ceq $expectedOutput[$index]) "Output call $index differs from the display fixture."
    }
    Assert-True ($Events[12].'event.name' -ceq 'bootstrapper.console.input' -and $Events[12].type -ceq 'input') 'Submission must follow the prompt.'
    Assert-True ($Events[13].'event.name' -ceq 'bootstrapper.session.completed' -and $Events[13].outcome -ceq 'completed') 'Completion must follow submission.'
    for ($index = 0; $index -lt 14; $index++) {
        Assert-True ($Events[$index].sequence -eq ($index + 1) -and $Events[$index].'session.id' -ceq $Events[0].'session.id') 'Session sequence or identity changed.'
    }
}

function Assert-InputFailure($Events, [string]$Reason, [bool]$Submitted) {
    $expectedCount = if ($Submitted) { 15 } else { 14 }
    Assert-True ($Events.Count -eq $expectedCount) 'Unexpected failed-read event count.'
    $inputs = @($Events | Where-Object { $_.type -ceq 'input' })
    Assert-True ($inputs.Count -eq [int]$Submitted) 'Failed read submission count differs.'
    if ($Submitted) {
        Assert-True ($Events[12].type -ceq 'input' -and $Events[12].content.Length -eq 1 -and [int][char]$Events[12].content[0] -eq 26) 'Submitted Ctrl+Z must precede its diagnostic.'
    }
    $diagnostic = $Events[-2]
    $authored = $Events[-1]
    Assert-True ($diagnostic.'event.name' -ceq 'bootstrapper.input.failed' -and $diagnostic.reason -ceq $Reason -and ($diagnostic.content | ConvertFrom-Json).reason -ceq $Reason) 'Missing safe diagnostic before authored error.'
    Assert-True ($authored.'event.name' -ceq 'bootstrapper.console.output' -and $authored.content -ceq 'Unable to read acknowledgement. Run in an interactive console and press Enter to exit.') 'Missing final authored error.'
    foreach ($event in @($diagnostic, $authored)) {
        Assert-True ($event.type -ceq 'output' -and $event.stream -ceq 'stderr' -and $event.level -ceq 'Error') 'Failure stream or level differs.'
    }
    for ($index = 0; $index -lt $Events.Count; $index++) {
        Assert-True ($Events[$index].sequence -eq ($index + 1)) 'Failed-read sequence differs.'
    }
    Assert-True (@($Events | Where-Object { $_.'event.name' -ceq 'bootstrapper.session.completed' }).Count -eq 0) 'Failed read completed.'
}

function Invoke-TestProcess {
    param([string]$Arguments)
    $start = New-Object Diagnostics.ProcessStartInfo
    $start.FileName = (Get-Process -Id $PID).Path
    $start.Arguments = '-NoProfile -File "' + $fixtureScript + '" ' + $Arguments
    $start.UseShellExecute = $false
    $start.CreateNoWindow = $true
    $start.RedirectStandardInput = $true
    $start.RedirectStandardOutput = $true
    $start.RedirectStandardError = $true
    $child = New-Object Diagnostics.Process
    $child.StartInfo = $start
    try {
        $null = $child.Start()
        $stdoutTask = $child.StandardOutput.ReadToEndAsync()
        $stderrTask = $child.StandardError.ReadToEndAsync()
        if (-not $child.WaitForExit(5000)) { throw 'Redirected-input child exceeded five seconds.' }
        return @{ ExitCode = $child.ExitCode; Output = $stdoutTask.GetAwaiter().GetResult(); Stderr = $stderrTask.GetAwaiter().GetResult() }
    }
    finally {
        if ($child.Id -and -not $child.HasExited) { $child.Kill(); $child.WaitForExit() }
        $child.Dispose()
    }
}

try {
    # Load only function definitions into a private test scope, never dot-source the app.
    $tokens = $null
    $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile(
        $fixtureScript, [ref]$tokens, [ref]$errors)
    Assert-True ($errors.Count -eq 0) 'Production script must parse.'
    $functions = $ast.FindAll({ param($node)
        $node -is [System.Management.Automation.Language.FunctionDefinitionAst]
    }, $false)
    foreach ($definition in $functions) {
        . ([scriptblock]::Create($definition.Extent.Text))
    }
    Assert-True ([bool](Get-Command New-ConsoleLogState -ErrorAction SilentlyContinue)) 'Logging state boundary is missing.'
    $logPath = Join-Path $fixtureRoot 'Start-SolutionBootstrapper.log'
    $textPath = Join-Path $fixtureRoot 'Start-SolutionBootstrapper.txt.log'
    $textOnly = Invoke-TestSession -Mode omitted -TextLogging $true -InputText 'human acknowledgement'
    Assert-True (-not $textOnly.Failed -and -not (Test-Path $logPath)) 'Text-only logging enabled JSON or failed.'
    $text = [IO.File]::ReadAllText($textPath)
    Assert-True ($text -match '(?m)^\d{2}:\d{2}:\d{2} [+-]\d{2}:\d{2} INFO Solution Bootstrapper started\.') 'Missing readable start.'
    Assert-True ($text.Contains('INFO Input: human acknowledgement') -and $text.Contains('INFO Solution Bootstrapper completed.')) 'Text session missing input/completion.'
    $seedText = $text
    $both = Invoke-TestSession -TextLogging $true
    Assert-True (-not $both.Failed -and (Test-Path $logPath)) 'Combined logging failed.'
    Assert-True ([IO.File]::ReadAllText($textPath).StartsWith($seedText)) 'Text append changed prior bytes.'
    $textState = New-ConsoleLogState -Enabled $true -Directory $fixtureRoot -Text
    $beforeLocal = [DateTime]::Now
    Write-ConsoleLogRecord -State $textState -EventName 'bootstrapper.console.output' -Type output -Content 'local clock check'
    $afterLocal = [DateTime]::Now
    $clockLine = @(Get-Content -LiteralPath $textPath | Where-Object { $_.EndsWith('INFO local clock check') })[-1]
    $possibleTimes = @()
    for ($clock = $beforeLocal; $clock -le $afterLocal.AddSeconds(1); $clock = $clock.AddSeconds(1)) {
        $possibleTimes += $clock.ToString("HH':'mm':'ss zzz", [Globalization.CultureInfo]::InvariantCulture)
    }
    Assert-True ($clockLine.Substring(0, 15) -in $possibleTimes) 'Text timestamp does not match the local clock.'
    $originalCulture = [Threading.Thread]::CurrentThread.CurrentCulture
    try {
        [Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('fi-FI')
        $beforeFinnish = [DateTime]::Now
        Write-ConsoleLogRecord -State $textState -EventName 'bootstrapper.console.output' -Type output -Content 'Finnish clock check'
        $afterFinnish = [DateTime]::Now
        $finnishLine = @(Get-Content -LiteralPath $textPath | Where-Object { $_.EndsWith('INFO Finnish clock check') })[-1]
        Assert-True ($finnishLine -match '^\d{2}:\d{2}:\d{2} [+-]\d{2}:\d{2} INFO Finnish clock check$') 'fi-FI changed literal timestamp colons.'
        $possibleFinnishTimes = @()
        for ($clock = $beforeFinnish; $clock -le $afterFinnish.AddSeconds(1); $clock = $clock.AddSeconds(1)) {
            $possibleFinnishTimes += $clock.ToString("HH':'mm':'ss zzz", [Globalization.CultureInfo]::InvariantCulture)
        }
        Assert-True ($finnishLine.Substring(0, 15) -in $possibleFinnishTimes) 'fi-FI timestamp lost local time or offset.'
    }
    finally { [Threading.Thread]::CurrentThread.CurrentCulture = $originalCulture }
    Write-ConsoleLogRecord -State $textState -EventName 'bootstrapper.console.output' -Type output -Level Warning -Content 'PRIVATE-SENTINEL' -Sensitive
    Write-ConsoleLogRecord -State $textState -EventName 'bootstrapper.console.output' -Type output -Level Error -Content "first`nsecond"
    $text = [IO.File]::ReadAllText($textPath)
    Assert-True ($text.Contains('WARN [REDACTED]') -and -not $text.Contains('PRIVATE-SENTINEL')) 'Text redaction failed.'
    Assert-True ($text -match '(?m)^\d{2}:\d{2}:\d{2} [+-]\d{2}:\d{2} ERROR second') 'Multiline text lacks severity/time.'
    Remove-Item -LiteralPath $textPath
    $null = New-Item -ItemType Directory -Path $textPath
    $priorEventCount = @(Read-TestEvents).Count
    $degraded = Invoke-TestSession -TextLogging $true
    $warnings = @($degraded.Stderr -split '\r?\n' | Where-Object { $_ })
    Assert-True (-not $degraded.Failed -and $warnings.Count -eq 1 -and $warnings[0].Contains('bootstrapper.logging.failed')) 'Text failure must warn once without failing interaction.'
    $newEvents = @(Read-TestEvents | Select-Object -Skip $priorEventCount)
    Assert-CompleteSession $newEvents
    $jsonBefore = [Convert]::ToBase64String([IO.File]::ReadAllBytes($logPath))
    $lock = [IO.File]::Open($logPath, 'Open', 'ReadWrite', 'None')
    try { $bothFailed = Invoke-TestSession -TextLogging $true }
    finally { $lock.Dispose() }
    $warnings = @($bothFailed.Stderr -split '\r?\n' | Where-Object { $_ } | ForEach-Object { $_ | ConvertFrom-Json })
    Assert-True (-not $bothFailed.Failed -and $warnings.Count -eq 2) 'Both failed writers must warn once without failing interaction.'
    Assert-True (@($warnings | Where-Object { $_.'event.name' -ceq 'bootstrapper.logging.failed' }).Count -eq 2 -and $warnings[0].'session.id' -cne $warnings[1].'session.id') 'Expected separate recording warnings.'
    Assert-True ($jsonBefore -ceq [Convert]::ToBase64String([IO.File]::ReadAllBytes($logPath))) 'Both-writer failure changed JSON history.'
    Remove-Item -LiteralPath $textPath
    [IO.File]::WriteAllText($textPath, "old text session completed.`r`n")
    $priorText = [IO.File]::ReadAllText($textPath)
    $lock = [IO.File]::Open($logPath, 'Open', 'ReadWrite', 'None')
    try { $degraded = Invoke-TestSession -TextLogging $true }
    finally { $lock.Dispose() }
    $warnings = @($degraded.Stderr -split '\r?\n' | Where-Object { $_ })
    Assert-True (-not $degraded.Failed -and $warnings.Count -eq 1 -and $warnings[0].Contains('bootstrapper.logging.failed')) 'JSON failure must warn once without failing interaction.'
    $newText = [IO.File]::ReadAllText($textPath).Substring($priorText.Length)
    Assert-True ($newText -match '\A\d{2}:\d{2}:\d{2} [+-]\d{2}:\d{2} INFO Solution Bootstrapper started\.' -and $newText -match 'INFO Solution Bootstrapper completed\.\r\n\z') 'JSON failure stopped the fresh text session.'
    Remove-Item -LiteralPath $textPath, $logPath
    Write-Output 'PASS text logging: independent/combined switches, append, readable levels, redaction, multiline and isolated failure.'
    $state = New-ConsoleLogState -Enabled $true -Directory $fixtureRoot
    $originalError = [Console]::Error
    $capturedError = New-Object System.IO.StringWriter
    [Console]::SetError($capturedError)
    try {
        # A directory occupying the filename deterministically prevents creation.
        $null = New-Item -ItemType Directory -Path $logPath
        Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.session.started'
        Remove-Item -LiteralPath $logPath
        Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.session.completed' -Outcome 'completed'
        Assert-True (-not (Test-Path -LiteralPath $logPath)) 'Faulted run retried after storage recovered.'
        $warnings = @($capturedError.ToString() -split '\r?\n' | Where-Object { $_ })
        Assert-True ($warnings.Count -eq 1) 'Expected exactly one create-failure warning.'
        $warning = $warnings[0] | ConvertFrom-Json
        Assert-True ($warning.'event.name' -ceq 'bootstrapper.logging.failed') 'Wrong warning event.'
        Assert-True ($warning.level -ceq 'Warning') 'Wrong warning level.'
        Assert-True (-not $warnings[0].Contains($fixtureRoot)) 'Warning leaked a path.'
        $fresh = New-ConsoleLogState -Enabled $true -Directory $fixtureRoot
        Write-ConsoleLogRecord -State $fresh -EventName 'bootstrapper.session.started'
        Assert-True (Test-Path -LiteralPath $logPath) 'New run did not recover.'
    }
    finally { [Console]::SetError($originalError); $capturedError.Dispose() }
    Write-Output 'PASS foundation: create failure, one warning, no retry, next-run recovery.'

    Remove-Item -LiteralPath $logPath
    $session = Invoke-TestSession -InputText 'synthetic acknowledgement'
    Assert-True (-not $session.Failed) 'Enabled controlled-host invocation failed.'
    $events = @(Read-TestEvents)
    Assert-CompleteSession $events
    Assert-True ($events[0].'event.name' -ceq 'bootstrapper.session.started') 'Missing first start event.'
    Assert-True ($events[-1].'event.name' -ceq 'bootstrapper.session.completed') 'Missing last completion event.'
    $inputEvents = @($events | Where-Object { $_.type -eq 'input' })
    Assert-True ($inputEvents.Count -eq 1 -and $inputEvents[0].content -ceq 'synthetic acknowledgement') 'Submitted input missing.'
    $recordedOutput = @($events | Where-Object { $_.type -eq 'output' } | ForEach-Object { $_.content }) -join "`n"
    $displayedBanner = [string]$session.Output[0]
    Assert-True ($displayedBanner.Contains('___')) 'Console ASCII header is missing.'
    Assert-True (-not ([IO.File]::ReadAllText($logPath).Contains($displayedBanner.Split("`n")[0].TrimEnd("`r")))) 'ASCII header leaked into the log.'
    $expectedLoggedOutput = @($session.Output | Select-Object -Skip 1) -join "`n"
    Assert-True ($recordedOutput -ceq $expectedLoggedOutput) 'Recorded output differs from displayed output excluding the ASCII header.'
    $ordinal = 0
    foreach ($event in $events) {
        $ordinal++
        foreach ($field in @('schema.version','timestamp','level','message','event.name','service.name','environment','session.id','sequence','type')) {
            Assert-True ($null -ne $event.$field) "Missing event field $field."
        }
        Assert-True ($event.sequence -eq $ordinal) 'Event ordering mismatch.'
        Assert-True ($event.'schema.version' -eq 1) 'Wrong schema version.'
        Assert-True ($event.'service.name' -ceq 'solution-bootstrapper-cli' -and $event.environment -ceq 'local') 'Wrong event identity.'
        # Newer ConvertFrom-Json versions materialize ISO timestamps as DateTime.
        $timestamp = if ($event.timestamp -is [DateTime]) {
            [DateTimeOffset]::new($event.timestamp)
        } else {
            [DateTimeOffset]::Parse($event.timestamp)
        }
        Assert-True ($timestamp.Offset -eq [TimeSpan]::Zero) 'Timestamp is not UTC.'
        Assert-True ($event.'session.id' -ceq $events[0].'session.id') 'Session identity changed.'
    }
    Write-Output 'PASS US1: enabled interaction, ordered schema and exact output reconstruction.'

    $firstSessionId = $events[0].'session.id'
    $emptySession = Invoke-TestSession
    Assert-True (-not $emptySession.Failed) 'Empty acknowledgement failed.'
    $events = @(Read-TestEvents)
    $starts = @($events | Where-Object { $_.'event.name' -eq 'bootstrapper.session.started' })
    Assert-True ($starts.Count -eq 2 -and $starts[1].'session.id' -cne $firstSessionId) 'Session identity was reused.'
    $inputs = @($events | Where-Object { $_.type -eq 'input' })
    Assert-True ($inputs[-1].content -ceq '') 'Empty submitted input was omitted.'
    $unicode = 'synthetic-' + [char]0x03A9 + [char]0x4E2D
    $state = New-ConsoleLogState -Enabled $true -Directory $fixtureRoot
    Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.console.output' -Type output -Content ("line one`n" + $unicode)
    Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.console.input' -Type input -Content 'SYNTHETIC-SENSITIVE-SENTINEL' -Sensitive
    $events = @(Read-TestEvents)
    Assert-True ($events[-2].content -ceq ("line one`n" + $unicode)) 'Multiline/Unicode round-trip failed.'
    Assert-True ($events[-1].content -ceq '[REDACTED]' -and $events[-1].redacted) 'Sensitive event was not redacted.'
    Assert-True (-not ([IO.File]::ReadAllText($logPath).Contains('SYNTHETIC-SENSITIVE-SENTINEL'))) 'Sensitive value leaked.'
    Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.console.output' -Type output -Level Warning -Content 'SYNTHETIC-SENSITIVE-OUTPUT' -Sensitive
    $sensitiveOutput = @(Read-TestEvents)[-1]
    Assert-True ($sensitiveOutput.redacted -and $sensitiveOutput.content -ceq '[REDACTED]' -and $sensitiveOutput.level -ceq 'Warning') 'Sensitive warning output contract failed.'
    Assert-True (-not ([IO.File]::ReadAllText($logPath).Contains('SYNTHETIC-SENSITIVE-OUTPUT'))) 'Sensitive output leaked.'
    $raw = [IO.File]::ReadAllBytes($logPath)
    Assert-True (-not ($raw.Length -ge 3 -and $raw[0] -eq 239 -and $raw[1] -eq 187 -and $raw[2] -eq 191)) 'New log has a BOM.'
    Remove-Item -LiteralPath $logPath
    $eof = Invoke-TestSession -InputText ([string][char]26)
    Assert-True $eof.Failed 'EOF must fail.'
    $events = @(Read-TestEvents)
    Assert-InputFailure $events 'input.closed' $true
    Assert-True (@($events | Where-Object { $_.'event.name' -eq 'bootstrapper.session.completed' }).Count -eq 0) 'EOF logged normal completion.'
    Assert-True (@($events | Where-Object { $_.reason -eq 'input.closed' }).Count -eq 1) 'EOF diagnostic was not captured.'
    Remove-Item -LiteralPath $logPath
    $cancelled = Invoke-TestSession -Cancel $true
    $events = @(Read-TestEvents)
    Assert-True (@($events | Where-Object { $_.type -eq 'input' }).Count -eq 0) 'Cancellation recorded a submission.'
    Assert-True (@($events | Where-Object { $_.'event.name' -eq 'bootstrapper.session.completed' }).Count -eq 0) 'Cancellation logged normal completion.'
    Write-Output 'PASS US1: empty/Unicode, multiline, redaction, fresh identities, EOF/cancellation without completion.'

    # Fault each internal boundary after an actual persisted event. Recovery must
    # not call even the restored boundary again in this invocation.
    foreach ($boundary in @('ConvertTo-ConsoleLogJson', 'Open-ConsoleLogStream', 'Add-ConsoleLogLine', 'Flush-ConsoleLogStream', 'Close-ConsoleLogStream')) {
        Remove-Item -LiteralPath $logPath -ErrorAction SilentlyContinue
        $state = New-ConsoleLogState -Enabled $true -Directory $fixtureRoot
        Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.session.started'
        $seed = [IO.File]::ReadAllBytes($logPath)
        $originalBody = (Get-Item -LiteralPath "Function:$boundary").ScriptBlock
        $capturedError = New-Object IO.StringWriter
        $originalError = [Console]::Error
        $script:attemptCount = 0
        try {
            [Console]::SetError($capturedError)
            if ($boundary -eq 'Close-ConsoleLogStream') {
                Set-Item -LiteralPath "Function:$boundary" -Value { param($Stream) $script:attemptCount++; $Stream.Dispose(); throw 'SYNTHETIC-PRIVATE-EXCEPTION' }
            }
            else {
                Set-Item -LiteralPath "Function:$boundary" -Value { $script:attemptCount++; throw 'SYNTHETIC-PRIVATE-EXCEPTION' }
            }
            Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.console.output' -Type output -Content 'before failure'
            Assert-True ($script:attemptCount -eq 1) "$boundary failure was not exercised."
            Set-Item -LiteralPath "Function:$boundary" -Value { $script:attemptCount++; throw 'Unexpected retry after recovery.' }
            Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.console.input' -Type input -Content 'after recovery'
            Write-ConsoleLogRecord -State $state -EventName 'bootstrapper.session.completed' -Outcome completed
            Assert-True ($script:attemptCount -eq 1) "$boundary retried after the first fault."
            $warnings = @($capturedError.ToString() -split '\r?\n' | Where-Object { $_ })
            Assert-True ($warnings.Count -eq 1) "$boundary produced duplicate warnings or retried."
            Assert-True (-not $warnings[0].Contains('SYNTHETIC-PRIVATE-EXCEPTION')) 'Raw exception leaked.'
            $after = [IO.File]::ReadAllBytes($logPath)
            Assert-True ([Convert]::ToBase64String($seed) -ceq [Convert]::ToBase64String($after[0..($seed.Length - 1)])) 'Failure changed previous bytes.'
        }
        finally {
            Set-Item -LiteralPath "Function:$boundary" -Value $originalBody
            [Console]::SetError($originalError)
            $capturedError.Dispose()
        }
    }
    Write-Output 'PASS foundation: serialization/write/flush/close faults, no subsequent attempts, preserved prefix.'

    foreach ($mode in @('omitted', 'disabled')) {
        Remove-Item -LiteralPath $logPath -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $textPath -ErrorAction SilentlyContinue
        $switches = @{ Mode = $mode }
        if ($mode -eq 'disabled') { $switches.TextLogging = $false }
        $result = Invoke-TestSession @switches
        Assert-True (-not $result.Failed -and -not (Test-Path -LiteralPath $logPath) -and -not (Test-Path -LiteralPath $textPath)) "$mode created a log or failed."
        $before = @{}
        foreach ($path in @($logPath, $textPath)) {
            [IO.File]::WriteAllText($path, 'opaque seed')
            $before[$path] = @{ Bytes = [Convert]::ToBase64String([IO.File]::ReadAllBytes($path)); Modified = [IO.File]::GetLastWriteTimeUtc($path) }
        }
        $result = Invoke-TestSession @switches
        foreach ($path in @($logPath, $textPath)) {
            Assert-True ($before[$path].Bytes -ceq [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))) "$mode changed bytes in $path."
            Assert-True ($before[$path].Modified -eq [IO.File]::GetLastWriteTimeUtc($path)) "$mode changed modification time in $path."
        }
        Assert-True (-not $result.Failed -and ($result.Output -join "`n") -ceq ($session.Output -join "`n")) "$mode changed completion or display."
    }
    # Disabled recording must not even reach serialization or storage.
    $disabledState = New-ConsoleLogState -Enabled $false -Directory 'invalid directory'
    $originalBody = (Get-Item Function:Add-ConsoleLogLine).ScriptBlock
    try {
        Set-Item Function:Add-ConsoleLogLine -Value { throw 'Disabled recording accessed storage.' }
        Write-ConsoleLogRecord -State $disabledState -EventName 'bootstrapper.session.started'
        Assert-True ($disabledState.status -eq 'Disabled') 'Disabled state attempted storage.'
    }
    finally { Set-Item Function:Add-ConsoleLogLine -Value $originalBody }
    Write-Output 'PASS US2: omitted/false, absent/seeded file, unchanged bytes/time/display, disabled storage bypass.'

    foreach ($disabledWriter in @('json', 'text')) {
        foreach ($mode in @('omitted', 'disabled')) {
            foreach ($seeded in @($false, $true)) {
                Remove-Item -LiteralPath $logPath, $textPath -ErrorAction SilentlyContinue
                $disabledPath = if ($disabledWriter -eq 'json') { $logPath } else { $textPath }
                if ($seeded) {
                    [IO.File]::WriteAllText($disabledPath, 'synthetic disabled history')
                    $beforeBytes = [Convert]::ToBase64String([IO.File]::ReadAllBytes($disabledPath))
                    $beforeTime = [IO.File]::GetLastWriteTimeUtc($disabledPath)
                }
                $switches = if ($disabledWriter -eq 'json') { @{ Mode = $mode; TextLogging = $true } } else { @{ Mode = 'enabled' } }
                if ($disabledWriter -eq 'text' -and $mode -eq 'disabled') { $switches.TextLogging = $false }
                $result = Invoke-TestSession @switches
                Assert-True (-not $result.Failed -and ($result.Output -join "`n") -ceq ($session.Output -join "`n")) 'Independent switch changed display or completion.'
                if ($seeded) {
                    Assert-True ($beforeBytes -ceq [Convert]::ToBase64String([IO.File]::ReadAllBytes($disabledPath)) -and $beforeTime -eq [IO.File]::GetLastWriteTimeUtc($disabledPath)) "$disabledWriter $mode changed disabled history."
                }
                else { Assert-True (-not (Test-Path -LiteralPath $disabledPath)) "$disabledWriter $mode created disabled history." }
                if ($disabledWriter -eq 'text') { Assert-CompleteSession @(Read-TestEvents) }
                else {
                    $enabledText = [IO.File]::ReadAllText($textPath)
                    Assert-True ($enabledText.Contains('INFO Solution Bootstrapper started.') -and $enabledText.Contains('INFO Solution Bootstrapper completed.')) 'Enabled text writer did not complete.'
                }
            }
        }
    }
    Write-Output 'PASS US2: each omitted/false writer stays absent or unchanged while the other completes.'

    foreach ($seedText in @('foreign prefix', "foreign prefix`r`n", "foreign prefix`n", '{partial')) {
        [IO.File]::WriteAllText($logPath, $seedText, (New-Object Text.UTF8Encoding($false)))
        $seed = [IO.File]::ReadAllBytes($logPath)
        $savedLocation = Get-Location
        try {
            Set-Location -LiteralPath $PSScriptRoot
            $first = Invoke-TestSession
            $firstBytes = [IO.File]::ReadAllBytes($logPath)
            Set-Location -LiteralPath $repositoryRoot
            $second = Invoke-TestSession
        }
        finally { Set-Location -LiteralPath $savedLocation }
        Assert-True (-not $first.Failed -and -not $second.Failed) 'Repeated sessions failed.'
        $after = [IO.File]::ReadAllBytes($logPath)
        Assert-True ([Convert]::ToBase64String($firstBytes) -ceq [Convert]::ToBase64String($after[0..($firstBytes.Length - 1)])) 'Second append changed first-run bytes.'
        Assert-True ([Convert]::ToBase64String($seed) -ceq [Convert]::ToBase64String($after[0..($seed.Length - 1)])) 'Append modified seeded bytes.'
        $appended = [Text.Encoding]::UTF8.GetString($after, $seed.Length, $after.Length - $seed.Length)
        $boundaryPrefix = if ($seed[-1] -eq 10) { '{' } else { "`r`n{" }
        Assert-True ($appended.StartsWith($boundaryPrefix, [StringComparison]::Ordinal)) 'Wrong exact separator after seed.'
        $appendedEvents = @($appended -split '\r?\n' | Where-Object { $_.StartsWith('{') } | ForEach-Object { $_ | ConvertFrom-Json })
        $starts = @($appendedEvents | Where-Object { $_.'event.name' -eq 'bootstrapper.session.started' })
        Assert-True ($starts.Count -eq 2 -and $starts[0].'session.id' -cne $starts[1].'session.id') 'Appended sessions not distinguishable.'
        Assert-True ($appendedEvents.Count -eq 28) 'Expected two complete sessions.'
        Assert-CompleteSession @($appendedEvents[0..13])
        Assert-CompleteSession @($appendedEvents[14..27])
    }
    Assert-True (-not (Test-Path (Join-Path $PSScriptRoot 'Start-SolutionBootstrapper.log'))) 'Log followed working directory.'
    Write-Output 'PASS US3: immutable foreign/partial prefix, missing newline, two sessions, working-folder independence.'

    foreach ($obstruction in @('directory', 'lock')) {
        Remove-Item -LiteralPath $logPath
        $lock = $null
        if ($obstruction -eq 'directory') {
            $null = New-Item -ItemType Directory -Path $logPath
        }
        else {
            [IO.File]::WriteAllText($logPath, 'locked seed')
            $lock = [IO.File]::Open($logPath, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        }
        $restoreStorage = {
            if ($null -ne $lock) { $lock.Dispose() }
            else { [IO.Directory]::Delete($logPath) }
        }.GetNewClosure()
        try {
            $failedRecording = Invoke-TestSession -OnRead $restoreStorage
            Assert-True (-not $failedRecording.Failed) "$obstruction logging failure changed normal completion."
            Assert-True (($failedRecording.Output -join "`n") -ceq ($session.Output -join "`n")) 'Logging failure changed welcome.'
            $warnings = @($failedRecording.Stderr -split '\r?\n' | Where-Object { $_ })
            Assert-True ($warnings.Count -eq 1) "$obstruction should warn once."
            Assert-True (($warnings[0] | ConvertFrom-Json).'event.name' -ceq 'bootstrapper.logging.failed') 'Unexpected integrated warning.'
            if ($obstruction -eq 'directory') {
                Assert-True (-not (Test-Path -LiteralPath $logPath)) 'Recording resumed after directory removal.'
            }
            else {
                Assert-True ([IO.File]::ReadAllText($logPath) -ceq 'locked seed') 'Recording resumed after lock release.'
            }
            $freshSession = Invoke-TestSession
            Assert-True (-not $freshSession.Failed) 'Next session did not recover.'
            $events = @(Read-TestEvents)
            Assert-True ($events[-1].outcome -ceq 'completed') 'Next session missing completion.'
        }
        finally { if ($null -ne $lock) { $lock.Dispose() } }
    }
    Write-Output 'PASS US3: real directory/lock failure, storage recovery mid-run, one warning, next-run success.'

    Remove-Item -LiteralPath $logPath
    $scaffoldTarget = Join-Path $fixtureRoot 'scaffold [with spaces]'
    $null = New-Item -Path $scaffoldTarget -ItemType Directory
    $scaffold = Invoke-TestSession -InputText ' YeS ' -Mode omitted -TargetDirectory $scaffoldTarget
    Assert-True (-not $scaffold.Failed -and $scaffold.Output[-1] -like '*docs/repository-structure.md*') 'Confirmed scaffold did not report success.'
    $expectedDirectories = @('.github', '.github/workflows', 'docs', 'docs/architecture', 'docs/design',
        'docs/decisions', 'docs/operations', 'docs/api', 'docs/standards', 'src', 'tests', 'build', 'deploy')
    $actualDirectories = @(Get-ChildItem -LiteralPath $scaffoldTarget -Directory -Recurse -Force | ForEach-Object {
        $_.FullName.Substring($scaffoldTarget.Length + 1).Replace('\', '/')
    })
    Assert-True (-not (Compare-Object -ReferenceObject $expectedDirectories -DifferenceObject $actualDirectories)) 'Confirmed scaffold directory tree differs.'
    $guidePath = Join-Path $scaffoldTarget 'docs/repository-structure.md'
    $createdFiles = @(Get-ChildItem -LiteralPath $scaffoldTarget -File -Recurse -Force)
    Assert-True ($createdFiles.Count -eq 1 -and $createdFiles[0].FullName -eq (Get-Item -LiteralPath $guidePath).FullName) 'Scaffold produced files other than the Markdown guide.'
    $guide = Get-Content -LiteralPath $guidePath -Raw
    foreach ($folder in $expectedDirectories) {
        Assert-True ($guide.Contains(('- `{0}/`' -f $folder))) "Guide omits the purpose of $folder."
    }
    Assert-True ($guide.Contains('https://onyxdigital.atlassian.net/wiki/x/C4C6m')) 'Guide omits the repository standard.'
    Write-Output 'PASS confirmed scaffold creates the exact tree and one source-linked guide.'

    $declineTarget = Join-Path $fixtureRoot 'decline'
    $null = New-Item -Path $declineTarget -ItemType Directory
    foreach ($response in @('', 'n', 'unexpected text')) {
        $declined = Invoke-TestSession -InputText $response -Mode omitted -TargetDirectory $declineTarget
        Assert-True (-not $declined.Failed) 'Declining should complete normally.'
    }
    $cancelledScaffold = Invoke-TestSession -InputText 'yes' -Cancel $true -Mode omitted -TargetDirectory $declineTarget
    Assert-True ($cancelledScaffold.Failed -and -not (Get-ChildItem -LiteralPath $declineTarget -Force)) 'Decline or cancellation triggered scaffolding.'
    [IO.File]::WriteAllText($guidePath, 'Existing guide bytes')
    $originalGuideTime = (Get-Item -LiteralPath $guidePath).LastWriteTimeUtc
    $rootMarker = Join-Path $scaffoldTarget 'README.md'
    [IO.File]::WriteAllText($rootMarker, 'Existing root file')
    [IO.Directory]::Delete((Join-Path $scaffoldTarget 'docs/design'))
    $repeated = Invoke-TestSession -InputText 'y' -Mode omitted -TargetDirectory $scaffoldTarget
    Assert-True (-not $repeated.Failed -and (Test-Path -LiteralPath (Join-Path $scaffoldTarget 'docs/design') -PathType Container)) 'Repeat did not restore the missing directory.'
    Assert-True ([IO.File]::ReadAllText($guidePath) -ceq 'Existing guide bytes' -and
        (Get-Item -LiteralPath $guidePath).LastWriteTimeUtc -eq $originalGuideTime -and
        [IO.File]::ReadAllText($rootMarker) -ceq 'Existing root file') 'Repeat modified an existing file.'
    Assert-True (@(Get-ChildItem -LiteralPath $scaffoldTarget -File -Recurse -Force).Count -eq 2) 'Repeat added an unexpected file.'
    Write-Output 'PASS declined and cancelled scaffolds are empty, and repeated confirmation preserves files.'

    $conflictTarget = Join-Path $fixtureRoot 'conflict'
    $null = New-Item -Path $conflictTarget -ItemType Directory
    $blockingFile = Join-Path $conflictTarget 'tests'
    [IO.File]::WriteAllText($blockingFile, 'Existing file')
    $blocked = Invoke-TestSession -InputText 'yes' -TargetDirectory $conflictTarget
    $diagnostic = @($blocked.Stderr -split '\r?\n' | Where-Object { $_.StartsWith('{') } | ConvertFrom-Json)
    Assert-True ($blocked.Failed -and $diagnostic.Count -eq 1 -and
        $diagnostic[0].'event.name' -ceq 'bootstrapper.scaffold.failed' -and $diagnostic[0].level -ceq 'Error' -and
        -not $blocked.Stderr.Contains($fixtureRoot)) 'Blocked scaffold did not report a safe failure.'
    $conflictEvents = @(Read-TestEvents)
    Assert-True (@($conflictEvents | Where-Object { $_.'event.name' -eq 'bootstrapper.scaffold.failed' }).Count -eq 1 -and
        $conflictEvents[-1].level -ceq 'Error' -and
        @($conflictEvents | Where-Object { $_.'event.name' -eq 'bootstrapper.session.completed' }).Count -eq 0) 'Blocked scaffold logged a completion or missed its error event.'
    Assert-True ([IO.File]::ReadAllText($blockingFile) -ceq 'Existing file' -and
        @(Get-ChildItem -LiteralPath $conflictTarget -Force).Count -eq 1) 'A known conflict partially initialized the target.'
    Remove-Item -LiteralPath $logPath

    $junctionTarget = Join-Path $fixtureRoot 'linked'
    $junctionDestination = Join-Path $fixtureRoot 'outside-linked-target'
    $null = New-Item -Path $junctionTarget, $junctionDestination -ItemType Directory
    $junction = Join-Path $junctionTarget 'docs'
    $null = New-Item -ItemType Junction -Path $junction -Target $junctionDestination
    try {
        $linked = Invoke-TestSession -InputText 'y' -Mode omitted -TargetDirectory $junctionTarget
        Assert-True ($linked.Failed -and $linked.Stderr.Contains('bootstrapper.scaffold.failed') -and
            @(Get-ChildItem -LiteralPath $junctionTarget -Force).Count -eq 1 -and
            -not (Get-ChildItem -LiteralPath $junctionDestination -Force)) 'A linked scaffold path allowed writes.'
    }
    finally { [IO.Directory]::Delete($junction) }
    Write-Output 'PASS conflicting and linked paths fail safely before writing.'

    $omitted = Invoke-TestProcess
    Assert-True ($omitted.ExitCode -ne 0 -and -not (Test-Path -LiteralPath $logPath)) 'Default redirected run changed failure or created a log.'
    $unknown = Invoke-TestProcess -Arguments '-UnrecognizedOption'
    Assert-True ($unknown.ExitCode -ne 0 -and -not (Test-Path -LiteralPath $logPath)) 'Unknown argument enabled logging.'
    $enabledFailure = Invoke-TestProcess -Arguments '-EnableLogging'
    Assert-True ($enabledFailure.ExitCode -eq $omitted.ExitCode) 'Logging changed failure exit code.'
    Assert-True ($enabledFailure.Output -ceq $omitted.Output) 'Logging changed real-process output.'
    $diagnostics = @($enabledFailure.Stderr -split '\r?\n' | Where-Object { $_.StartsWith('{') } | ForEach-Object { $_ | ConvertFrom-Json })
    Assert-True ($diagnostics.Count -eq 1 -and $diagnostics[0].reason -ceq 'input.redirected') 'Real-process input diagnostic changed.'
    $events = @(Read-TestEvents)
    Assert-InputFailure $events 'input.redirected' $false
    Assert-True (@($events | Where-Object { $_.'event.name' -eq 'bootstrapper.input.failed' -and $_.reason -eq 'input.redirected' }).Count -eq 1) 'Real-process failure absent from log.'
    Assert-True (@($events | Where-Object { $_.'event.name' -eq 'bootstrapper.session.completed' }).Count -eq 0) 'Failed process logged completion.'
    Write-Output 'PASS real process: default/unknown argument, enabled redirected-input failure, exact output and safe diagnostic.'
}
finally {
    $resolvedFixture = [IO.Path]::GetFullPath($fixtureRoot)
    $workspacePrefix = [IO.Path]::GetFullPath($repositoryRoot).TrimEnd('\') + '\'
    if (-not $resolvedFixture.StartsWith($workspacePrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Refusing cleanup outside the workspace.'
    }
    Remove-Item -LiteralPath $resolvedFixture -Recurse -Force
}
