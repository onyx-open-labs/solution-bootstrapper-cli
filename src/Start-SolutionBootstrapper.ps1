<#
.SYNOPSIS
Displays the Onyx Open Labs welcome screen and waits for Enter.
.PARAMETER EnableLogging
Appends console interactions to Start-SolutionBootstrapper.log beside this script.
Disabled by default. Do not enter secrets in free text when recording is enabled.
.PARAMETER EnableTextLogging
Appends human-readable console interactions to Start-SolutionBootstrapper.txt.log.
Independent of EnableLogging; disabled by default. Do not enter secrets while recording.
#>
#requires -Version 5.1
param([switch]$EnableLogging, [switch]$EnableTextLogging)

function New-ConsoleLogState {
    param([bool]$Enabled, [string]$Directory, [switch]$Text)
    # Disabled runs do not resolve a path, create an identity or touch storage.
    if (-not $Enabled) { return @{ status = 'Disabled' } }
    return @{
        status = 'Active'
        sessionId = [Guid]::NewGuid().ToString()
        sequence = 0
        warningEmitted = $false
        text = [bool]$Text
        path = [IO.Path]::Combine($Directory, $(if ($Text) { 'Start-SolutionBootstrapper.txt.log' } else { 'Start-SolutionBootstrapper.log' }))
    }
}

function ConvertTo-ConsoleLogJson {
    param($Record)
    ConvertTo-Json -InputObject $Record -Depth 4 -Compress -ErrorAction Stop
}

function Open-ConsoleLogStream {
    param([string]$Path)
    [IO.File]::Open($Path, [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::Read)
}

function Flush-ConsoleLogStream {
    param($Stream)
    $Stream.Flush()
}

function Close-ConsoleLogStream {
    param($Stream)
    $Stream.Dispose()
}

function Add-ConsoleLogLine {
    param([string]$Path, [string]$Json)
    $stream = $null
    try {
        $stream = Open-ConsoleLogStream -Path $Path
        $separator = ''
        if ($stream.Length -gt 0) {
            $null = $stream.Seek(-1, [IO.SeekOrigin]::End)
            if ($stream.ReadByte() -ne 10) { $separator = "`r`n" }
        }
        $null = $stream.Seek(0, [IO.SeekOrigin]::End)
        $encoding = New-Object System.Text.UTF8Encoding($false)
        $bytes = $encoding.GetBytes($separator + $Json + "`r`n")
        $stream.Write($bytes, 0, $bytes.Length)
        Flush-ConsoleLogStream -Stream $stream
    }
    finally {
        if ($null -ne $stream) { Close-ConsoleLogStream -Stream $stream }
    }
}

function Write-ConsoleLogRecord {
    param(
        [hashtable[]]$State,
        [string]$EventName,
        [string]$Type = 'session',
        [AllowEmptyString()][string]$Content = '',
        [string]$Stream = 'output',
        [string]$Level = 'Information',
        [string]$Reason,
        [switch]$Sensitive,
        [string]$Outcome
    )
    # Each destination owns its failure latch so a failed file cannot stop the other.
    $arguments = @{} + $PSBoundParameters
    foreach ($destination in $State) {
        $arguments.State = $destination
        Write-SingleConsoleLogRecord @arguments
    }
}

function Write-SingleConsoleLogRecord {
    param(
        [hashtable]$State,
        [string]$EventName,
        [string]$Type = 'session',
        [AllowEmptyString()][string]$Content = '',
        [string]$Stream = 'output',
        [string]$Level = 'Information',
        [string]$Reason,
        [switch]$Sensitive,
        [string]$Outcome
    )
    if ($State.status -ne 'Active') { return }
    # This boundary deliberately handles all logging failures without failing the app.
    try {
        $State.sequence++
        $eventMessage = switch ($EventName) {
            'bootstrapper.session.started' { 'Console logging session started.' }
            'bootstrapper.session.completed' { 'Console logging session completed.' }
            'bootstrapper.console.input' { 'Console input submitted.' }
            'bootstrapper.input.failed' { 'Unable to read console acknowledgement.' }
            default { 'Console output displayed.' }
        }
        $record = [ordered]@{
            'schema.version' = 1
            timestamp = [DateTime]::UtcNow.ToString('o')
            level = $Level
            message = $eventMessage
            'event.name' = $EventName
            'service.name' = 'solution-bootstrapper-cli'
            environment = 'local'
            'session.id' = $State.sessionId
            sequence = $State.sequence
            type = $Type
        }
        if ($Type -in @('input', 'output')) {
            $record.content = if ($Sensitive) { '[REDACTED]' } else { $Content }
            $record.redacted = [bool]$Sensitive
            if ($Type -eq 'output') { $record.stream = $Stream }
        }
        if ($Reason -in @('input.redirected', 'host.unsupported', 'input.closed', 'input.read.failed')) {
            $record.reason = $Reason
        }
        if ($Outcome -eq 'completed') { $record.outcome = $Outcome }
        if ($State.text) {
            $label = switch ($Level) {
                'Information' { 'INFO' }
                'Warning' { 'WARN' }
                default { $Level.ToUpperInvariant() }
            }
            $textMessage = switch ($EventName) {
                'bootstrapper.session.started' { 'Solution Bootstrapper started.' }
                'bootstrapper.session.completed' { 'Solution Bootstrapper completed.' }
                'bootstrapper.input.failed' { $eventMessage }
                default {
                    if ($Type -in @('input', 'output')) { $record.content }
                    else { $eventMessage }
                }
            }
            if ($Type -eq 'input') { $textMessage = 'Input: ' + $textMessage }
            # Prefix every physical line to keep multiline input readable and labelled.
            $prefix = [DateTime]::Parse($record.timestamp, [Globalization.CultureInfo]::InvariantCulture).ToLocalTime().ToString("HH':'mm':'ss zzz", [Globalization.CultureInfo]::InvariantCulture) + ' ' + $label + ' '
            $line = (($textMessage -split '\r\n|\n|\r' | ForEach-Object { $prefix + $_ }) -join "`r`n")
        }
        else { $line = ConvertTo-ConsoleLogJson -Record $record }
        Add-ConsoleLogLine -Path $State.path -Json $line
        if ($EventName -eq 'bootstrapper.session.completed') { $State.status = 'Completed' }
    }
    catch {
        $State.status = 'Faulted'
        $State.warningEmitted = $true
        # Independent of the failed serializer, recording path and WarningPreference.
        $warning = '{"timestamp":"' + [DateTime]::UtcNow.ToString('o') +
            '","level":"Warning","message":"Console logging is unavailable or incomplete for this run. Check access and free space beside the script before enabling logging again.",' +
            '"event.name":"bootstrapper.logging.failed","service.name":"solution-bootstrapper-cli","environment":"local","session.id":"' +
            $State.sessionId + '"}'
        [Console]::Error.WriteLine($warning)
    }
}

function Write-BootstrapperOutput {
    param([AllowEmptyString()][string]$Content)
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.output' -Type 'output' -Content $Content
    Write-Output $Content
}

$logState = @(
    New-ConsoleLogState -Enabled ([bool]$EnableLogging) -Directory $PSScriptRoot
    New-ConsoleLogState -Enabled ([bool]$EnableTextLogging) -Directory $PSScriptRoot -Text
)
Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.started'

$appVersion = '0.3.0'

# Literal text preserves the banner's backtick and leading spaces.
$banner = @'
  ___                      ___                     _          _
 / _ \ _ __  _   ___  __  / _ \ _ __   ___ _ __   | |    __ _| |__  ___
| | | | '_ \| | | \ \/ / | | | | '_ \ / _ \ '_ \  | |   / _` | '_ \/ __|
| |_| | | | | |_| |>  <  | |_| | |_) |  __/ | | | | |__| (_| | |_) \__ \
 \___/|_| |_|\__, /_/\_\  \___/| .__/ \___|_| |_| |_____\__,_|_.__/|___/
             |___/             |_|
'@
# Decorative art belongs only in the terminal, not the debugging history.
Write-Output $banner
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Onyx Open Labs Solution Bootstrapper'
Write-BootstrapperOutput "Version: $appVersion"
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Published by Onyx Open Labs | MIT License (see LICENSE)'
Write-BootstrapperOutput 'GitHub: https://github.com/onyx-open-labs'
Write-BootstrapperOutput '------------------------------------------------------------------------'
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Welcome to Onyx Open Labs Solution Bootstrapper'
Write-BootstrapperOutput ''
Write-BootstrapperOutput 'Press Enter to exit.'

$failureReason = $null
if ($Host.Name -notin @('ConsoleHost', 'Visual Studio Code Host')) {
    $failureReason = 'host.unsupported'
}
else {
    try {
        # VS Code's PowerShell extension owns its input independently of console stdin.
        if ($Host.Name -eq 'ConsoleHost' -and [Console]::IsInputRedirected) {
            $failureReason = 'input.redirected'
        }
        else {
            # Use PowerShell's input cmdlet for host routing and cancellation handling.
            $acknowledgement = Read-Host -ErrorAction Stop
            Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.input' -Type 'input' -Content ([string]$acknowledgement)
            # ConsoleHost represents Windows Ctrl+Z followed by Enter as character 26.
            # Empty/null cmdlet output is valid acknowledgement, not evidence of EOF.
            # Compare the character code: culture-sensitive string equality can ignore
            # control characters on newer runtimes and mistake empty Enter for Ctrl+Z.
            if ($null -ne $acknowledgement -and $acknowledgement.Length -eq 1 -and
                [int][char]$acknowledgement[0] -eq 26) {
                $failureReason = 'input.closed'
            }
        }
    }
    catch [System.IO.IOException] {
        $failureReason = 'input.read.failed'
    }
    catch [System.InvalidOperationException] {
        $failureReason = 'input.read.failed'
    }
    catch [System.Management.Automation.Host.HostException] {
        $failureReason = 'input.read.failed'
    }
}

if ($failureReason) {
    $message = 'Unable to read acknowledgement. Run in an interactive console and press Enter to exit.'
    $diagnostic = [ordered]@{
        timestamp = [DateTime]::UtcNow.ToString('o')
        level = 'Error'
        message = $message
        'event.name' = 'bootstrapper.input.failed'
        'service.name' = 'solution-bootstrapper-cli'
        environment = 'local'
        reason = $failureReason
    }
    $diagnosticJson = $diagnostic | ConvertTo-Json -Compress
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.input.failed' -Type 'output' -Stream 'stderr' -Level 'Error' -Reason $failureReason -Content $diagnosticJson
    [Console]::Error.WriteLine($diagnosticJson)
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.output' -Type 'output' -Stream 'stderr' -Level 'Error' -Content $message
    # Terminate this script without terminating the calling PowerShell process.
    throw $message
}

Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.completed' -Outcome 'completed'
