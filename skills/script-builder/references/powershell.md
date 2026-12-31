# PowerShell

- [Structure](#structure)
- [Functions](#functions)
- [Template](#template)
- [Traps](#traps)

## Structure

1. `[CmdletBinding()] param([switch]$Yes)`
2. Values: `$AppName`, `$AppLogo`, `$LogFile`. With administrator rights the log goes below Program Files, otherwise below the local app data of the user.
3. `assets/ui.ps1`, unchanged.
4. Steps, checks and questions.
5. `Invoke-Script { ... }` around everything that runs. It returns the exit code and always gives the console back.

The base runs in the PowerShell that is built into Windows and in newer ones. `assets/start.cmd` starts the built-in one. If the script needs a newer PowerShell, change `powershell` to `pwsh` there and check first that it is installed.

Save the file as UTF-8 **with BOM** and Windows line endings, or the built-in PowerShell turns the frames into garbage. Put `assets/start.cmd` beside it under the same name.

## Functions

| Call | Does |
| --- | --- |
| `Assert-Admin $PSCommandPath` | First call when rights are needed. Asks and starts the script again as administrator |
| `Read-Choice question options index` | Returns the index, -1 for Esc |
| `Read-Text question default check [-Secret]` | Returns the text, `$null` for Esc. The check returns what is wrong, or nothing |
| `Add-Fact label value` | Adds a line to the next overview or result |
| `Read-Confirm question first second [-Careful]` | Shows the facts and two buttons, `$true` for the first. `-Careful` selects the second, for dangerous things |
| `$script:Pages`, `$script:Page` | List of setup pages at the left and the current one |
| `Add-Step name { } [seconds]` | Adds a step. Give the seconds you measured in the test to all steps, then the time left is shown |
| `Invoke-All title answers functions` | Runs the steps. Returns `done`, `kept` or `undone`. `$Failed` has `Name` and `Cause` |
| `Show-Result text [-Warn]` | Last screen with the facts, which also stay in the console |
| `Get-Took` | Time of all steps |

A step is a separate runspace. It knows the values in `$Answers`, the functions named in `Invoke-All`, and these:

| Call | Does |
| --- | --- |
| `Log text` | Line for the log and the screen |
| `Fail text` | Stops with a cause for the user |
| `Invoke-Tool file arguments [good codes]` | Runs a program, logs its output and stops on a bad exit code. winget, msiexec and robocopy have good codes other than 0 |
| `Backup-File path` | Keeps a copy of a file and notes how to restore it. Call it before the change |
| `Add-Undo 'command'` | Notes one line of PowerShell that takes back what was just done. Put values into it with single quotes, and double every single quote inside |
| `Invoke-Undo` | Takes back everything since the first run, newest first. Use it as the step for Remove. "Undo changes" after an error only takes back the current run |
| `Download address file [sha256]` | With progress and check |
| `Progress done total` | Bar for anything else, in bytes |

## Template

```powershell
[CmdletBinding()]
param([switch]$Yes)

$AppName = 'Notes'
$AppLogo = @()
$LogFile = Join-Path $env:ProgramFiles 'Notes\setup.log'

# Insert assets/ui.ps1 here

$Choice = @{ Port = '8080'; Folder = (Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'Notes\Data') }

function Test-Port([string]$Text) { if ($Text -notmatch '^\d{2,5}$' -or [int]$Text -gt 65535) { 'Not a port, such as 8080' } }

function Read-Answers {
    $script:Pages = 'Port', 'Overview'
    $script:Page = 0
    while ($Page -lt $Pages.Count) {
        $ok = $true
        switch ($Page) {
            0 { $x = Read-Text 'Which port should it use?' $Choice.Port ${function:Test-Port}; if ($null -eq $x) { $ok = $false } else { $Choice.Port = $x } }
            1 { Add-Fact 'Port' $Choice.Port; Add-Fact 'Folder' $Choice.Folder; $ok = Read-Confirm 'Ready to install' 'Install' 'Back' }
        }
        if ($ok) { $script:Page++ } elseif ($Page) { $script:Page-- } else { return $false }
    }
    return $true
}

Invoke-Script {
    if ([Environment]::OSVersion.Platform -eq 'Win32NT') { Assert-Admin $PSCommandPath $(if ($Yes) { '-Yes' }) }
    $file = Join-Path $Choice.Folder 'notes.conf'
    if ((Test-Path -LiteralPath $file) -and (Get-Content -LiteralPath $file -Raw) -match '(?m)^port = (\d+)') { $Choice.Port = $Matches[1] }
    if (-not (Read-Answers)) { Show-Result 'Cancelled' -Warn; return 0 }
    Add-Step 'System check' {
        $client = New-Object Net.Sockets.TcpClient
        try { $client.Connect('127.0.0.1', [int]$Answers.Port); $used = $true } catch { $used = $false } finally { $client.Dispose() }
        if ($used) { Fail "Port $($Answers.Port) is in use" }
        Log "Port $($Answers.Port) is free"
    }
    Add-Step 'Folder' {
        if (Test-Path -LiteralPath $Answers.Folder) { return }
        $null = New-Item -ItemType Directory -Force -Path $Answers.Folder
        Add-Undo "if (-not (Get-ChildItem -LiteralPath '$($Answers.Folder.Replace("'", "''"))' -Force)) { Remove-Item -LiteralPath '$($Answers.Folder.Replace("'", "''"))' }"
    }
    Add-Step 'Settings' {
        $file = Join-Path $Answers.Folder 'notes.conf'
        Backup-File $file
        $lines = @(if (Test-Path -LiteralPath $file) { Get-Content -LiteralPath $file | Where-Object { $_ -notmatch '^port = ' } })
        [IO.File]::WriteAllLines($file, [string[]](@("port = $($Answers.Port)") + $lines))
    }
    $state = Invoke-All 'Installation' $Choice
    if ($state -eq 'undone') { Show-Result 'All changes undone'; return 0 }
    if ($state -eq 'kept') {
        Add-Fact 'Reason' $Failed.Cause
        Add-Fact 'Log' $LogFile
        Show-Result "Stopped at $($Failed.Name)" -Warn
        return 3
    }
    Add-Fact 'Folder' $Choice.Folder
    Add-Fact 'Log' $LogFile
    Show-Result "Ready in $(Get-Took)"
    return 0
}
```

Exit codes: 0 done, 3 kept for later, 1 or 4 error. `start.cmd` keeps the window open only for 1, so do not return 1 yourself.

## Traps

- Names ignore case, and called functions see the values of the caller. `$n` and `$N` are the same, and a loop variable can overwrite a value of the base. The names to avoid are at the top of `ui.ps1`.
- An empty or single result is not a list. Put `@( )` around everything you count, index or add to, also around `if` with a list inside.
- Everything a function does not catch becomes part of its result. Write `$null = ...` before calls that return something you do not need.
- The built-in PowerShell of Windows is older than the one you may know. As of version 5.1 it has no `? :`, `??`, `&&`, `||`, no `-Parallel` and no `utf8NoBOM`. Its `-Encoding UTF8` writes a BOM, which some programs do not accept. Write those files with `[IO.File]::WriteAllText`.
- There, a line on the error output of a program stops the script when `$ErrorActionPreference` is `Stop`. `Invoke-Tool` takes care of that.
- PATH and other machine values reach running programs and services only after they start again.
- Do not use `net session` to look for administrator rights, because the service behind it may be off. `Assert-Admin` asks Windows directly.
- Every user can create files below `C:\ProgramData`. Never run a script or read a command from there with administrator rights.
- A click into the old console selects text and stops the script. The base switches that off while steps run.
