<#
.SYNOPSIS
Displays the Onyx Open Labs welcome screen and waits for Enter.
#>
#requires -Version 5.1

$appVersion = '0.1.0'

# Literal text preserves the banner's backtick and leading spaces.
$banner = @'
  ___                      ___                     _          _
 / _ \ _ __  _   ___  __  / _ \ _ __   ___ _ __   | |    __ _| |__  ___
| | | | '_ \| | | \ \/ / | | | | '_ \ / _ \ '_ \  | |   / _` | '_ \/ __|
| |_| | | | | |_| |>  <  | |_| | |_) |  __/ | | | | |__| (_| | |_) \__ \
 \___/|_| |_|\__, /_/\_\  \___/| .__/ \___|_| |_| |_____\__,_|_.__/|___/
             |___/             |_|
'@
Write-Output $banner
Write-Output ''
Write-Output 'Onyx Open Labs Solution Bootstrapper'
Write-Output "Version: $appVersion"
Write-Output ''
Write-Output 'Published by Onyx Open Labs | MIT License (see LICENSE)'
Write-Output 'GitHub: https://github.com/onyx-open-labs'
Write-Output '------------------------------------------------------------------------'
Write-Output ''
Write-Output 'Welcome to Onyx Open Labs Solution Bootstrapper'
Write-Output ''
Write-Output 'Press Enter to exit.'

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
    [Console]::Error.WriteLine(($diagnostic | ConvertTo-Json -Compress))
    # Terminate this script without terminating the calling PowerShell process.
    throw $message
}
