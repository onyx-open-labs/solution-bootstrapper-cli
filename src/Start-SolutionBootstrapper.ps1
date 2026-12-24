<#
.SYNOPSIS
Displays the Onyx Open Labs welcome and offers to initialize repository folders.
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
            'bootstrapper.scaffold.failed' { 'Unable to initialize standard repository folders.' }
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
                'bootstrapper.scaffold.failed' { $eventMessage }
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

function Stop-Bootstrapper {
    param([string]$Message, [string]$EventName, [string]$Reason)

    $diagnostic = [ordered]@{
        timestamp = [DateTime]::UtcNow.ToString('o')
        level = 'Error'
        message = $Message
        'event.name' = $EventName
        'service.name' = 'solution-bootstrapper-cli'
        environment = 'local'
    }
    if ($Reason) { $diagnostic.reason = $Reason }
    $diagnosticJson = $diagnostic | ConvertTo-Json -Compress
    Write-ConsoleLogRecord -State $logState -EventName $EventName -Type 'output' -Stream 'stderr' -Level 'Error' -Reason $Reason -Content $diagnosticJson
    [Console]::Error.WriteLine($diagnosticJson)
    Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.console.output' -Type 'output' -Stream 'stderr' -Level 'Error' -Content $Message
    # Terminate this script without terminating the calling PowerShell process.
    throw $Message
}

function Get-ScaffoldPathAttributes {
    param([string]$Path)

    try { [IO.File]::GetAttributes($Path) }
    catch [IO.FileNotFoundException] { $null }
    catch [IO.DirectoryNotFoundException] { $null }
}

function Initialize-RepositoryFolders {
    param([System.Management.Automation.PathInfo]$Location)

    if ($Location.Provider.Name -ne 'FileSystem') {
        throw [InvalidOperationException]::new('Repository scaffolding requires a filesystem location.')
    }

    $root = $Location.ProviderPath
    $directories = @(
        '.github', '.github/workflows', 'docs', 'docs/architecture', 'docs/design',
        'docs/decisions', 'docs/operations', 'docs/api', 'docs/standards', 'src', 'tests', 'build', 'deploy'
    )
    $guide = 'docs/repository-structure.md'
    $guideExists = $false
    foreach ($relativePath in ($directories + $guide)) {
        $path = [IO.Path]::Combine($root, $relativePath)
        $attributes = Get-ScaffoldPathAttributes -Path $path
        if ($null -eq $attributes) { continue }

        $isDirectory = [bool]($attributes -band [IO.FileAttributes]::Directory)
        $shouldBeDirectory = $relativePath -ne $guide
        if (($attributes -band [IO.FileAttributes]::ReparsePoint) -or $isDirectory -ne $shouldBeDirectory) {
            throw [IO.IOException]::new('A scaffold path conflicts with an existing item.')
        }
        if (-not $shouldBeDirectory) { $guideExists = $true }
    }

    foreach ($directory in $directories) {
        $null = [IO.Directory]::CreateDirectory([IO.Path]::Combine($root, $directory))
    }
    if ($guideExists) { return }

    $content = @'
# Standard .NET repository structure

The common folders keep source, tests, documentation, automation, and delivery assets in predictable places.

## Common folders

- `.github/` holds GitHub-specific repository automation.
- `.github/workflows/` holds workflow definitions for build, test, and release automation.
- `docs/` holds technical documentation and handover material.
- `docs/architecture/` holds system views, integration diagrams, and architecture overviews.
- `docs/design/` holds detailed technical designs.
- `docs/decisions/` holds architecture decision records.
- `docs/operations/` holds support, deployment, recovery, and handover guidance.
- `docs/api/` holds API and interface documentation.
- `docs/standards/` holds applicable engineering standards.
- `src/` holds production projects. Give each project a folder named for its project and assembly.
- `tests/` holds automated test projects. Mirror production project names where practical.
- `build/` holds shared local and CI scripts for building, testing, packaging, and publishing.
- `deploy/` holds deployment definitions, release assets, and environment configuration without secrets.

## Optional folders

- `.github/actions/` holds reusable composite actions where needed.
- `deploy/docker/`, `deploy/bicep/`, `deploy/scripts/`, and `deploy/environments/` hold container definitions, infrastructure templates, deployment commands, and environment settings. Use `deploy/installers/` for applicable desktop packaging.
- `.agents/skills/` and `.codex/` hold optional repository-scoped skills and Codex configuration.
- `.specify/` and `specs/` hold optional Spec Kit configuration and feature artifacts. Retain the structure produced by the installed tooling.

A simple solution can start with one production project and one test project. Add separate domain, application, infrastructure, or host projects when their responsibilities justify separate boundaries. Choose project subfolders once the application type and architecture are known.

Source standard: [Standard .NET Repository Structure](https://onyxdigital.atlassian.net/wiki/x/C4C6m).
'@
    $guidePath = [IO.Path]::Combine($root, $guide)
    $bytes = [Text.Encoding]::UTF8.GetBytes($content + [Environment]::NewLine)
    $stream = [IO.File]::Open($guidePath, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None)
    try {
        try { $stream.Write($bytes, 0, $bytes.Length) }
        finally { $stream.Dispose() }
    }
    catch {
        # CreateNew succeeded, so this is the guide created by this run.
        [IO.File]::Delete($guidePath)
        throw
    }
}

$logState = @(
    New-ConsoleLogState -Enabled ([bool]$EnableLogging) -Directory $PSScriptRoot
    New-ConsoleLogState -Enabled ([bool]$EnableTextLogging) -Directory $PSScriptRoot -Text
)
Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.started'

$appVersion = '1.0.0' # x-release-please-version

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
Write-BootstrapperOutput 'Initialize the standard repository folders in the current directory? [y/N]'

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
    Stop-Bootstrapper -EventName 'bootstrapper.input.failed' -Reason $failureReason `
        -Message 'Unable to read acknowledgement. Run in an interactive console and press Enter to exit.'
}

if (([string]$acknowledgement).Trim() -in @('y', 'yes')) {
    try { Initialize-RepositoryFolders -Location (Get-Location) }
    catch {
        Stop-Bootstrapper -EventName 'bootstrapper.scaffold.failed' `
            -Message 'Unable to initialize standard repository folders. Use a writable filesystem directory and check for files or links in scaffold paths before retrying.'
    }
    Write-BootstrapperOutput 'Repository folders are ready. See docs/repository-structure.md.'
}

Write-ConsoleLogRecord -State $logState -EventName 'bootstrapper.session.completed' -Outcome 'completed'
