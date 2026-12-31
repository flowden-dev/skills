# ui ---------------------------------------------------------------
# Copy this part unchanged into the script. Colors and layout live here only.
# Needs $AppName, $AppLogo and $LogFile. PowerShell ignores case and called functions see the values of
# the caller, so never use the names $AppName, $AppLogo, $LogFile, $Pages, $Page, $Failed, $Ui..., $c... or $b... for anything else.
# Runs on Windows PowerShell 5.1 and newer.

$ErrorActionPreference = 'Stop'
$UiEsc = [char]27
$UiAnsi = "$UiEsc\[[0-9;?]*[A-Za-z]"
$Ui = @{ Live = $false; Top = $false; Rows = 24; Cols = 80; W = 74; Area = 74; Pad = '   '; Last = @(); Pulse = $false; Worker = $null; Tick = 0; Output = 0; Input = 0 }
$UiOut = New-Object System.Collections.Generic.List[string]
$UiArea = New-Object System.Collections.Generic.List[string]
$UiFacts = New-Object System.Collections.Generic.List[string]
$UiSteps = New-Object System.Collections.Generic.List[object]
$Pages = @()
$Page = 0
$Failed = $null
$UndoFile = "$LogFile.undo"

function Start-Ui {
    $Ui.OnWindows = [Environment]::OSVersion.Platform -eq 'Win32NT'
    foreach ($name in 'cAccent', 'cGreen', 'cRed', 'cAmber', 'cDim', 'cBold', 'cOff', 'cLow', 'bShade', 'bRow', 'bAccent', 'bGreen', 'bAmber') { Set-Variable -Scope Script -Name $name -Value '' }
    if (-not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) { $Ui.Live = -not $Ui.OnWindows -or (Enable-Terminal) }
    if (-not $Ui.Live) { return }
    $script:cOff = "$UiEsc[0m"; $script:cBold = "$UiEsc[1m"
    if ($env:NO_COLOR) {
        $script:bRow = $cBold
        $script:bAccent = $script:bGreen = $script:bAmber = "$UiEsc[7m"
    }
    else {
        $script:cAccent = "$UiEsc[38;2;63;220;245m"; $script:cGreen = "$UiEsc[38;2;75;215;155m"; $script:cRed = "$UiEsc[38;2;255;112;136m"
        $script:cAmber = "$UiEsc[38;2;245;184;77m"; $script:cDim = "$UiEsc[38;2;150;150;156m"; $script:cLow = "$UiEsc[38;2;30;110;124m"
        $script:bShade = "$UiEsc[48;2;34;34;39m"; $script:bRow = "$UiEsc[48;2;20;58;66m"
        $script:bAccent = "$UiEsc[48;2;63;220;245m$UiEsc[38;2;6;34;42m"; $script:bGreen = "$UiEsc[48;2;75;215;155m$UiEsc[38;2;4;38;26m"
        $script:bAmber = "$UiEsc[48;2;245;184;77m$UiEsc[38;2;46;28;0m"
    }
    $Ui.Encoding = [Console]::OutputEncoding
    [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding $false
    # The old console keeps a cursor per screen, so it is hidden after the switch
    [Console]::Write("$UiEsc[?1049h$UiEsc[?25l$UiEsc[2J")
    $Ui.Top = $true
}

function Enable-Terminal {
    try {
        $script:Api = Add-Type -PassThru -Namespace ScriptUi -Name Native -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int id);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr handle, out uint mode);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr handle, uint mode);
'@
        $mode = [uint32]0
        if ($Api::GetConsoleMode($Api::GetStdHandle(-10), [ref]$mode)) { $Ui.Input = $mode }
        if (-not $Api::GetConsoleMode($Api::GetStdHandle(-11), [ref]$mode)) { return $false }
        $Ui.Output = $mode
        return $Api::SetConsoleMode($Api::GetStdHandle(-11), $mode -bor 4)
    }
    catch { return $false }
}

# A click into the old console selects text and stops the script, so this is off while steps run
function Set-ClickSelect([bool]$On) {
    if (-not $Ui.Input) { return }
    $mode = if ($On) { $Ui.Input } else { ($Ui.Input -bor 0x80) -band (-bnot 0x40) }
    $null = $Api::SetConsoleMode($Api::GetStdHandle(-10), [uint32]$mode)
}

function Close-Screen {
    if (-not $Ui.Top) { return }
    $Ui.Top = $false
    Set-ClickSelect $true
    [Console]::Write("$cOff$UiEsc[?1049l$UiEsc[?25h")
}

function Stop-Ui {
    if ($Ui.Worker) { $null = $Ui.Worker.BeginStop($null, $null); $Ui.Worker = $null }
    Close-Screen
    if ($Ui.Output) { $null = $Api::SetConsoleMode($Api::GetStdHandle(-11), [uint32]$Ui.Output) }
    if ($Ui.Encoding) { [Console]::OutputEncoding = $Ui.Encoding }
}

# Runs the script and always gives the console back
function Invoke-Script([scriptblock]$Body) {
    $done = $false
    $code = 1
    try {
        Start-Ui
        $code = [int](& $Body | Select-Object -Last 1)
        $done = $true
    }
    catch {
        $done = $true
        Close-Screen
        $text = "`n $cRed$(if ($Ui.Live) { '×' } else { 'Error:' })$cOff $($_.Exception.Message)`n"
        # A thrown text was written for people, anything else is a fault in the script and needs its place
        if ($_.FullyQualifiedErrorId -ne $_.Exception.Message) { $text += "`n$cDim$($_.InvocationInfo.PositionMessage)$cOff`n" }
        [Console]::Error.WriteLine($text)
        # A window from a double-click would be gone before anybody can read this
        if ($Ui.Live -and $Ui.OnWindows) { [Console]::Write(" ${cAccent}Enter$cOff Close"); $null = [Console]::ReadLine(); $code = 4 }
    }
    finally {
        Stop-Ui
        if (-not $done) { [Console]::WriteLine("`n $cAmber!$cOff Cancelled   ${cDim}Log  $LogFile$cOff`n") }
    }
    exit $code
}

# text -------------------------------------------------------------

function Get-Size([string]$Text) { ($Text -replace $UiAnsi, '').Length }

function Fit([string]$Text, [int]$Width) {
    $size = Get-Size $Text
    if ($size -le $Width) { return $Text + (' ' * ($Width - $size)) }
    $cut = New-Object System.Text.StringBuilder
    $left = $Width
    foreach ($piece in [regex]::Split($Text, "($UiAnsi)")) {
        if ($piece.StartsWith("$UiEsc")) { $null = $cut.Append($piece); continue }
        $take = [Math]::Min($piece.Length, $left)
        $null = $cut.Append($piece.Substring(0, $take))
        $left -= $take
    }
    return "$($cut.ToString())$cOff"
}

function Center([string]$Text, [int]$Width) { Fit ((' ' * [Math]::Max([Math]::Floor(($Width - (Get-Size $Text)) / 2), 0)) + $Text) $Width }

function Fill([string]$Back, [string]$Text, [int]$Width) {
    $line = Fit $Text $Width
    if ($cOff) { $line = $line.Replace($cOff, "$cOff$Back") }
    "$Back$line$cOff"
}

function Clean([string]$Text) { (($Text -replace $UiAnsi, '').TrimEnd() -split "`r")[-1] -replace '[\x00-\x1f]', ' ' }

function Format-Time([double]$Seconds) {
    $s = [int][Math]::Floor($Seconds)
    if ($s -lt 60) { "${s}s" } elseif ($s -lt 3600) { "$([Math]::Floor($s / 60))m $($s % 60)s" } else { "$([Math]::Floor($s / 3600))h $([Math]::Floor($s % 3600 / 60))m" }
}

function Format-Size([double]$Bytes) {
    $unit = 'KB'
    $value = $Bytes / 1KB
    foreach ($next in 'MB', 'GB', 'TB') { if ($value -ge 1024) { $value /= 1024; $unit = $next } }
    [string]::Format([cultureinfo]::InvariantCulture, '{0:0.0} {1}', $value, $unit)
}

function Add-Fact([string]$Label, [string]$Text) { $UiFacts.Add("$cDim$($Label.PadRight(12))$cOff $cAccent$Text$cOff") }

# screen -----------------------------------------------------------

function Start-Frame {
    $rows = [Console]::WindowHeight
    $cols = [Console]::WindowWidth
    if (-not $Ui.Last.Count -or $rows -ne $Ui.Rows -or $cols -ne $Ui.Cols) {
        $Ui.Rows = $rows
        $Ui.Cols = $cols
        $Ui.Last = @($null) * $rows
        $Ui.Pad = if ($cols -lt 80) { ' ' } else { '   ' }
        $Ui.W = $cols - 2 * $Ui.Pad.Length
        [Console]::Write("$cOff$UiEsc[2J$UiEsc[?25l")
    }
    $UiOut.Clear()
    $UiArea.Clear()
    $Ui.Area = $Ui.W
    if ($rows -gt 27 -and @($AppLogo).Count -eq 3 -and $AppLogo[0].Length -le $Ui.W) {
        $UiOut.Add('')
        foreach ($line in $AppLogo) { $UiOut.Add((Center "$cAccent$line$cOff" $Ui.W)) }
    }
    else { $UiOut.Add((Center "$cBold$cAccent$AppName$cOff" $Ui.W)) }
    $UiOut.Add('')
    if ($Pages.Count) {
        if ($Ui.W -ge 74) { $Ui.Area = $Ui.W - 24 } else { $UiOut.Add("$cDim$($Page + 1)/$($Pages.Count)$cOff  $cBold$cAccent$($Pages[$Page])$cOff"); $UiOut.Add('') }
    }
}

function Get-Box([string]$Title, [string[]]$Lines, [int]$Width, [string]$Color) {
    "$Color┌─$cOff $cBold$Title$cOff $Color$('─' * [Math]::Max($Width - (Get-Size $Title) - 5, 0))┐$cOff"
    foreach ($line in $Lines) { "$Color│$cOff $(Fit $line ($Width - 4)) $Color│$cOff" }
    "$Color└$('─' * ($Width - 2))┘$cOff"
}

function Add-Box([string]$Title, [string[]]$Lines, [string]$Color) { foreach ($line in Get-Box $Title $Lines $Ui.Area $Color) { $UiArea.Add($line) } }

function Add-Banner([string]$Back, [string]$Text) { foreach ($line in '', "  $cBold$Text", '') { $UiArea.Add((Fill $Back $line $Ui.Area)) } }

function Add-Keys([string[]]$Pairs) {
    $text = ' '
    for ($i = 0; $i -lt $Pairs.Count; $i += 2) { $text += "$cBold$cAccent$($Pairs[$i])$cOff $($Pairs[$i + 1])    " }
    $UiArea.Add('')
    $UiArea.Add((Fill $bShade $text $Ui.Area))
}

function Show-Frame {
    if ($Pages.Count -and $Ui.Area -lt $Ui.W) {
        $list = for ($i = 0; $i -lt $Pages.Count; $i++) {
            if ($i -lt $Page) { "$cGreen√ $($Pages[$i])$cOff" } elseif ($i -eq $Page) { "$bAccent$cBold$(Fit "  $($Pages[$i])" 18)$cOff" } else { "$cDim  $($Pages[$i])$cOff" }
        }
        $side = @(Get-Box 'Setup' $list 22 $cDim)
        for ($i = 0; $i -lt [Math]::Max($side.Count, $UiArea.Count); $i++) {
            $left = if ($i -lt $side.Count) { $side[$i] } else { ' ' * 22 }
            $right = if ($i -lt $UiArea.Count) { $UiArea[$i] } else { '' }
            $UiOut.Add("$left  $right")
        }
    }
    else { $UiOut.AddRange($UiArea) }
    $text = New-Object System.Text.StringBuilder
    for ($i = 0; $i -lt $Ui.Rows; $i++) {
        $line = if ($i -lt $UiOut.Count) { $UiOut[$i] } else { '' }
        if ($Ui.Last[$i] -cne $line) { $null = $text.Append("$UiEsc[$($i + 1);1H$($Ui.Pad)$line$cOff$UiEsc[K"); $Ui.Last[$i] = $line }
    }
    if ($text.Length) { [Console]::Write($text.ToString()) }
}

# Returns the key, or nothing when only the picture has to change
function Read-Key {
    $wait = [Diagnostics.Stopwatch]::StartNew()
    while (-not [Console]::KeyAvailable) {
        if ($wait.ElapsedMilliseconds -ge 600) { $Ui.Pulse = -not $Ui.Pulse; return }
        if ([Console]::WindowWidth -ne $Ui.Cols -or [Console]::WindowHeight -ne $Ui.Rows) { return }
        Start-Sleep -Milliseconds 20
    }
    $Ui.Pulse = $false
    [Console]::ReadKey($true)
}

function Clear-Keys { while ([Console]::KeyAvailable) { $null = [Console]::ReadKey($true) } }

function Get-Edge { if ($Ui.Pulse) { $cLow } else { $cAccent } }

function Assert-Terminal { if (-not $Yes) { throw "$AppName needs a terminal, or -Yes for the defaults" } }

function Get-Entries([string[]]$Options, [int]$Pick) {
    for ($i = 0; $i -lt $Options.Count; $i++) { if ($i -eq $Pick) { "$bAccent$cBold$(Fit "  $($Options[$i])" ($Ui.Area - 4))$cOff" } else { "  $($Options[$i])" } }
}

# Returns the index, -1 for Esc
function Read-Choice([string]$Question, [string[]]$Options, [int]$Default = 0) {
    if (-not $Ui.Live) { Assert-Terminal; return $Default }
    $pick = $Default
    Clear-Keys
    while ($true) {
        Start-Frame
        Add-Box $Question (@('') + @(Get-Entries $Options $pick) + @('')) (Get-Edge)
        Add-Keys '↑↓', 'Select', 'Enter', 'Next', 'Esc', 'Back'
        Show-Frame
        $key = Read-Key
        if (-not $key) { continue }
        switch ($key.Key) {
            'UpArrow' { $pick = ($pick + $Options.Count - 1) % $Options.Count }
            'DownArrow' { $pick = ($pick + 1) % $Options.Count }
            'Enter' { return $pick }
            'Escape' { return -1 }
        }
    }
}

# Returns the text, $null for Esc. Check gets the text and returns what is wrong, or nothing.
function Read-Text([string]$Question, [string]$Default, [scriptblock]$Check, [switch]$Secret) {
    if (-not $Ui.Live) {
        Assert-Terminal
        $why = if ($Check) { & $Check $Default }
        if ($why) { throw "$Question $why" }
        return $Default
    }
    $text = ''
    $why = ''
    Clear-Keys
    while ($true) {
        Start-Frame
        $width = $Ui.Area - 4
        $seen = if ($Secret) { '*' * $text.Length } else { $text }
        if ($seen.Length -gt $width - 5) { $seen = $seen.Substring($seen.Length - $width + 5) }
        $line = if ($seen) { "$seen$UiEsc[7m $cOff" } elseif ($Default -and -not $Secret) { "$UiEsc[7m$($Default[0])$cOff$cDim$($Default.Substring(1))$cOff" } else { "$UiEsc[7m $cOff" }
        $note = if ($why) { "$cRed× $why$cOff" } else { '' }
        Add-Box $Question @('', "$cAccent┌$('─' * ($width - 2))┐$cOff", "$cAccent│$cOff $(Fit $line ($width - 4)) $cAccent│$cOff", "$cAccent└$('─' * ($width - 2))┘$cOff", $note) (Get-Edge)
        Add-Keys 'Enter', 'Next', 'Esc', 'Back'
        Show-Frame
        $key = Read-Key
        if (-not $key) { continue }
        switch ($key.Key) {
            'Enter' {
                $value = if ($text) { $text } else { $Default }
                $why = if ($Check) { & $Check $value }
                if (-not $why) { return $value }
            }
            'Escape' { return $null }
            'Backspace' { $why = ''; if ($text) { $text = $text.Substring(0, $text.Length - 1) } }
            default { if (-not [char]::IsControl($key.KeyChar)) { $why = ''; $text += $key.KeyChar } }
        }
    }
}

# Shows the facts above two buttons. Returns $true for the first one. Use -Careful for anything that cannot be undone.
function Read-Confirm([string]$Question, [string]$First, [string]$Second, [switch]$Careful) {
    if (-not $Ui.Live) { Assert-Terminal; $UiFacts.Clear(); return -not $Careful }
    $one = -not $Careful
    Clear-Keys
    while ($true) {
        Start-Frame
        $buttons = foreach ($item in @(@($First, $one), @($Second, (-not $one)))) { if ($item[1]) { "$bAccent$cBold   $($item[0])   $cOff" } else { "$bShade   $($item[0])   $cOff" } }
        $lines = @('')
        if ($UiFacts.Count) { $lines += $UiFacts.ToArray(); $lines += '' }
        Add-Box $Question ($lines + @(($buttons -join '   '), '')) (Get-Edge)
        Add-Keys '← →', 'Select', 'Enter', 'OK'
        Show-Frame
        $key = Read-Key
        if (-not $key) { continue }
        switch ($key.Key) {
            { "$_" -in 'LeftArrow', 'RightArrow', 'UpArrow', 'DownArrow' } { $one = -not $one }
            'Enter' { $UiFacts.Clear(); return $one }
            'Escape' { $UiFacts.Clear(); return $false }
        }
    }
}

# Starts the script again with administrator rights when it has none. Call it first inside of Invoke-Script.
function Test-Admin {
    $me = New-Object Security.Principal.WindowsPrincipal ([Security.Principal.WindowsIdentity]::GetCurrent())
    $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Undo runs what is in its file. An administrator may only use one that normal users cannot write.
function Get-SafeUndo([string]$Path, [string]$Programs) {
    if ($Path.StartsWith("$Programs\", [StringComparison]::OrdinalIgnoreCase)) { return $Path }
    "$Programs\$AppName\setup.undo"
}

function Assert-Admin([string]$Path, [string[]]$Arguments) {
    if (Test-Admin) { return }
    if (-not $Ui.Live) { throw "$AppName needs administrator rights" }
    if (-not (Read-Confirm 'Administrator rights required' 'Continue' 'Cancel')) { Stop-Ui; exit 0 }
    $all = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$Path`"") + $Arguments
    try { Start-Process -FilePath (Get-Process -Id $PID).Path -ArgumentList $all -Verb RunAs } catch { throw 'Windows did not give the rights' }
    Stop-Ui
    exit 0
}

# steps ------------------------------------------------------------

# With usual seconds on every step the time left is shown. Run gets a runspace of its own: it knows the
# helpers below, $Answers and functions named in Invoke-All -Functions, but no other value of the script.
function Add-Step([string]$Title, [scriptblock]$Run, [int]$Seconds = 0) { $UiSteps.Add(@{ Name = $Title; Run = $Run; Seconds = $Seconds; State = 'wait'; Took = 0; Cause = ''; Log = @() }) }

$StepHelpers = @{
    'Log'         = 'param([string]$Text) $null = $Work.Log.Add($Text)'
    'Progress'    = 'param([long]$Done, [long]$Total) $Work.Total = $Total; $Work.Done = $Done'
    'Fail'        = 'param([string]$Text) $Work.Cause = $Text; throw $Text'
    'Invoke-Tool' = @'
param([string]$File, [string[]]$Arguments, [int[]]$Good = @(0))
$ErrorActionPreference = 'Continue'
& $File @Arguments 2>&1 | ForEach-Object { Log "$_" }
if ($null -ne $LASTEXITCODE -and $LASTEXITCODE -notin $Good) { Fail "$([IO.Path]::GetFileName($File)) stopped with code $LASTEXITCODE" }
'@
    'Add-Undo'    = @'
param([string]$Command)
$line = $Command -replace '\r?\n', '; '
if (@(Read-Lines "$($Work.UndoFile).new") -contains $line) { return }
Add-Content -LiteralPath "$($Work.UndoFile).new" -Value $line -Encoding UTF8
'@
    'Backup-File' = @'
param([string]$Path)
$q = { "'" + $args[0].Replace("'", "''") + "'" }
$created = "Remove-Item -LiteralPath $(& $q $Path) -Force"
$first = "Move-Item -LiteralPath $(& $q "$Path.before-setup") -Destination $(& $q $Path) -Force"
$later = "Move-Item -LiteralPath $(& $q "$Path.before-run") -Destination $(& $q $Path) -Force"
$known = @(Read-Lines "$($Work.UndoFile).new")
if ($known -contains $created -or $known -contains $first -or $known -contains $later) { return }
if (-not (Test-Path -LiteralPath $Path)) { Add-Undo $created; return }
$known = @(Read-Lines $Work.UndoFile)
$again = $known -contains $created -or $known -contains $first
$copy = if ($again) { "$Path.before-run" } else { "$Path.before-setup" }
if ($again -or -not (Test-Path -LiteralPath $copy)) {
    Copy-Item -LiteralPath $Path -Destination "$copy.tmp" -Force
    Move-Item -LiteralPath "$copy.tmp" -Destination $copy -Force
}
Add-Undo $(if ($again) { $later } else { $first })
'@
    'Download'    = @'
param([string]$Url, [string]$Path, [string]$Sha256)
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$response = $source = $target = $null
try {
    $request = [Net.WebRequest]::Create($Url)
    $request.UserAgent = 'PowerShell'
    $response = $request.GetResponse()
    $source = $response.GetResponseStream()
    $target = [IO.File]::Create($Path)
    $buffer = New-Object byte[] 131072
    $done = 0
    while (($count = $source.Read($buffer, 0, $buffer.Length)) -gt 0) { $target.Write($buffer, 0, $count); $done += $count; Progress $done $response.ContentLength }
}
catch { Log $_.Exception.Message; Fail 'Download failed' }
finally { foreach ($item in $target, $source, $response) { if ($item) { $item.Dispose() } } }
if ($Sha256 -and (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Sha256) { Fail 'Download is damaged' }
'@
    'Invoke-Undo' = @'
param([switch]$Last)
$bad = $false
foreach ($file in @("$($Work.UndoFile).new") + @(if (-not $Last) { $Work.UndoFile })) {
    if (-not (Test-Path -LiteralPath $file)) { continue }
    $lines = @(Read-Lines $file)
    $rest = New-Object Collections.Generic.List[string]
    for ($i = $lines.Count - 1; $i -ge 0; $i--) {
        Log $lines[$i]
        try { $null = & ([scriptblock]::Create($lines[$i])) } catch { $rest.Insert(0, $lines[$i]); Log $_.Exception.Message }
    }
    if ($rest.Count) { $bad = $true; Set-Content -LiteralPath $file -Value $rest -Encoding UTF8 } else { Remove-Item -LiteralPath $file -Force }
}
if ($bad) { Fail 'Not everything could be undone' }
'@
    'Read-Lines'  = 'param([string]$Path) if (Test-Path -LiteralPath $Path) { Get-Content -LiteralPath $Path -Encoding UTF8 }'
}

# The .new file holds the changes since the last complete run. After a complete run they join the list
# for Remove, and copies that only served this run go.
function Save-Undo {
    if (-not (Test-Path -LiteralPath "$UndoFile.new")) { return }
    $known = @(if (Test-Path -LiteralPath $UndoFile) { Get-Content -LiteralPath $UndoFile -Encoding UTF8 })
    foreach ($line in @(Get-Content -LiteralPath "$UndoFile.new" -Encoding UTF8)) {
        if ($line -match "^Move-Item -LiteralPath '(.+\.before-run)' -Destination ") { Remove-Item -LiteralPath $Matches[1].Replace("''", "'") -Force -ErrorAction SilentlyContinue }
        elseif ($known -notcontains $line) { Add-Content -LiteralPath $UndoFile -Value $line -Encoding UTF8 }
    }
    Remove-Item -LiteralPath "$UndoFile.new" -Force
}

function Get-Bar([double]$Share, [int]$Width) {
    $Share = [Math]::Max([Math]::Min($Share, 1), 0)
    $full = [int][Math]::Floor($Share * ($Width - 6))
    "$cAccent$('█' * $full)$cOff$cDim$('░' * ($Width - 6 - $full))$cOff  $cBold$([Math]::Floor($Share * 100).ToString().PadLeft(3))%$cOff"
}

function Add-Total([double]$Seconds) {
    $now = $all = $left = 0.0
    $place = 0
    $known = $true
    for ($i = 0; $i -lt $UiSteps.Count; $i++) {
        $weight = $UiSteps[$i].Seconds
        if (-not $weight) { $known = $false; $weight = 10 }
        $all += $weight
        if ($UiSteps[$i].State -eq 'ok') { $now += $weight; $place = $i }
        elseif ($UiSteps[$i].State -eq 'busy') { $place = $i; $now += [Math]::Min($Seconds, $weight * 0.95); $left += [Math]::Max($weight - $Seconds, 0) }
        else { $left += $weight }
    }
    $side = if ($known -and $left -ge 1) { "${cDim}about $(Format-Time $left) left$cOff" } else { '' }
    $UiArea.Add("$(Fit "${cDim}Step $($place + 1) of $($UiSteps.Count)$cOff" ($Ui.Area - (Get-Size $side)))$side")
    $UiArea.Add((Get-Bar ($now / $all) $Ui.Area))
    $UiArea.Add('')
}

function Add-Steps([string]$Title, [int]$Current, [double]$Seconds, $Work, [int]$Reserve) {
    $width = $Ui.Area - 4
    $room = [Math]::Max($Ui.Rows - 1 - $UiOut.Count - $UiArea.Count - 2 - $Reserve, 2)
    $from = 0
    $last = $UiSteps.Count
    if ($last -gt $room) { $from = [Math]::Max([Math]::Min($Current - [int][Math]::Floor($room / 2), $last - $room), 0); $last = $from + $room }
    $lines = for ($i = $from; $i -lt $last; $i++) {
        $step = $UiSteps[$i]
        switch ($step.State) {
            'ok' { $time = Format-Time $step.Took; "$cGreen√$cOff $(Fit $step.Name ($width - 2 - $time.Length))$cDim$time$cOff" }
            'wait' { "$cDim· $($step.Name)$cOff" }
            'bad' { "$cBold$cRed× $(Fit $step.Name ($width - 8))$cOff${cRed}failed$cOff" }
            'busy' {
                $time = Format-Time $Seconds
                $spin = '··••●●••'[$Ui.Tick % 8]
                Fill $bRow "$cBold$cAccent$spin $(Fit $step.Name ($width - 2 - $time.Length))$time$cOff" $width
                $more = @()
                if ($Work.Total -gt 0) {
                    $info = "$(Format-Size $Work.Done) of $(Format-Size $Work.Total)"
                    if ($Seconds -ge 1 -and $Work.Done) { $speed = $Work.Done / $Seconds; $info += "   $(Format-Size $speed)/s   $(Format-Time (($Work.Total - $Work.Done) / $speed)) left" }
                    $more = @((Get-Bar ($Work.Done / $Work.Total) ($width - 4)), "$cDim$info$cOff")
                }
                else { $count = $Work.Log.Count; $more = @(for ($k = [Math]::Max($count - 3, 0); $k -lt $count; $k++) { "$cDim$(Clean $Work.Log[$k])$cOff" }) }
                foreach ($k in 0..2) { "  $cDim│$cOff $(if ($k -lt $more.Count) { $more[$k] })" }
            }
        }
    }
    Add-Box $Title $lines $cDim
}

# Runs every step that is not done. Returns $true, or $false with the step in $Failed.
function Invoke-Steps([string]$Title, [hashtable]$Answers = @{}, [string[]]$Functions = @()) {
    $script:Failed = $null
    $script:Pages = @()
    if ($Ui.OnWindows -and (Test-Admin)) { $script:UndoFile = Get-SafeUndo $UndoFile ([Environment]::GetFolderPath('ProgramFiles')) }
    foreach ($file in $LogFile, $UndoFile) { $null = New-Item -ItemType Directory -Force -Path (Split-Path -Parent $file) }
    Set-ClickSelect $false
    try {
        for ($i = 0; $i -lt $UiSteps.Count; $i++) {
            $step = $UiSteps[$i]
            if ($step.State -eq 'ok') { continue }
            $step.State = 'busy'
            if (-not $Ui.Live) { [Console]::WriteLine("[$($i + 1)/$($UiSteps.Count)] $($step.Name)") }
            $work = [hashtable]::Synchronized(@{ Log = [Collections.ArrayList]::Synchronized((New-Object Collections.ArrayList)); Done = 0; Total = 0; Cause = ''; UndoFile = $UndoFile })
            $session = [Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
            foreach ($pair in @('Work', $work), @('Answers', $Answers), @('ErrorActionPreference', 'Stop'), @('ProgressPreference', 'SilentlyContinue')) {
                $session.Variables.Add((New-Object Management.Automation.Runspaces.SessionStateVariableEntry $pair[0], $pair[1], ''))
            }
            foreach ($item in $StepHelpers.GetEnumerator()) { $session.Commands.Add((New-Object Management.Automation.Runspaces.SessionStateFunctionEntry $item.Key, $item.Value)) }
            foreach ($item in $Functions) { $session.Commands.Add((New-Object Management.Automation.Runspaces.SessionStateFunctionEntry $item, (Get-Item "function:$item").Definition)) }
            $worker = [powershell]::Create($session)
            $Ui.Worker = $worker
            $clock = [Diagnostics.Stopwatch]::StartNew()
            $task = $worker.AddScript($step.Run.ToString()).BeginInvoke()
            while (-not $task.IsCompleted) {
                if ($Ui.Live) {
                    Start-Frame
                    if ($UiSteps.Count -gt 4) { Add-Total $clock.Elapsed.TotalSeconds }
                    Add-Steps $Title $i $clock.Elapsed.TotalSeconds $work 3
                    Show-Frame
                    $Ui.Tick++
                }
                Start-Sleep -Milliseconds 100
            }
            try { $null = $worker.EndInvoke($task) }
            catch {
                $reason = $_.Exception
                while ($reason.InnerException) { $reason = $reason.InnerException }
                if (-not $work.Cause) {
                    $record = $reason.ErrorRecord
                    $work.Cause = 'Unexpected error'
                    if ($record -and $record.InvocationInfo.Line) { $null = $work.Log.Add("Failed: $($record.InvocationInfo.Line.Trim())") }
                    $null = $work.Log.Add($(if ($record) { $record.Exception.Message } else { $reason.Message }))
                }
            }
            $Ui.Worker = $null
            $worker.Dispose()
            $step.Took = $clock.Elapsed.TotalSeconds
            $step.Log = @($work.Log)
            Add-Content -LiteralPath $LogFile -Encoding UTF8 -Value (@('', "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $($step.Name)") + $step.Log)
            if ($work.Cause) {
                $step.State = 'bad'
                $step.Cause = $work.Cause
                $script:Failed = $step
                if (-not $Ui.Live) {
                    $step.Log | Select-Object -Last 5 | ForEach-Object { [Console]::Error.WriteLine($_) }
                    [Console]::Error.WriteLine("      failed: $($work.Cause)   Log: $LogFile")
                }
                return $false
            }
            $step.State = 'ok'
            if (-not $Ui.Live) { [Console]::WriteLine("      ok $(Format-Time $step.Took)") }
        }
        return $true
    }
    finally { Set-ClickSelect $true }
}

# Runs the steps and asks what to do after a failure. Returns done, kept or undone.
# Undo takes back this run, not an earlier complete one.
function Invoke-All([string]$Title, [hashtable]$Answers = @{}, [string[]]$Functions = @()) {
    $undoing = $false
    while (-not (Invoke-Steps $Title $Answers $Functions)) {
        if (-not $Ui.Live) { return 'kept' }
        $pick = 0
        $chosen = $false
        Clear-Keys
        while (-not $chosen) {
            Start-Frame
            Add-Steps $Title $UiSteps.IndexOf($Failed) 0 $null 15
            $UiArea.Add('')
            $gap = @(if ($Ui.Rows -gt 26) { '' })
            $count = [Math]::Max([Math]::Min($Ui.Rows - $UiOut.Count - $UiArea.Count - 14, 3), 1)
            $lines = $gap + @($Failed.Log | Where-Object { $_ -ne $Failed.Cause } | Select-Object -Last $count | ForEach-Object { "$cDim│ $(Clean $_)$cOff" })
            $lines += @('', "${cDim}Log$cOff   $cAccent$LogFile$cOff", '') + @(Get-Entries @('Try again', 'Keep and continue later', 'Undo changes') $pick) + $gap
            Add-Box "$cRed$($Failed.Name)   $($Failed.Cause)$cOff" $lines $cRed
            Add-Keys '↑↓', 'Select', 'Enter', 'OK'
            Show-Frame
            $key = Read-Key
            if (-not $key) { continue }
            switch ($key.Key) { 'UpArrow' { $pick = ($pick + 2) % 3 } 'DownArrow' { $pick = ($pick + 1) % 3 } 'Enter' { $chosen = $true } }
        }
        if ($pick -eq 0) { $Failed.State = 'wait' }
        if ($pick -eq 1) { return 'kept' }
        if ($pick -eq 2) {
            $UiSteps.Clear()
            Add-Step 'Undo changes' { Invoke-Undo -Last }
            $undoing = $true
        }
    }
    if ($undoing) { return 'undone' }
    Save-Undo
    return 'done'
}

function Get-Took { $sum = 0; foreach ($step in $UiSteps) { $sum += $step.Took }; Format-Time $sum }

# Shows the facts until Enter and leaves them in the normal console
function Show-Result([string]$Text, [switch]$Warn) {
    $mark = if ($Warn) { '!' } else { '√' }
    $script:Pages = @()
    if ($Ui.Live) {
        Clear-Keys
        while ($true) {
            Start-Frame
            Add-Banner $(if ($Warn) { $bAmber } else { $bGreen }) "$mark $Text"
            if ($UiFacts.Count) { $UiArea.Add(''); Add-Box 'Result' $UiFacts.ToArray() $cDim }
            Add-Keys 'Enter', 'Close'
            Show-Frame
            $key = Read-Key
            if ($key -and "$($key.Key)" -in 'Enter', 'Escape') { break }
        }
        Close-Screen
    }
    else { $mark = if ($Warn) { 'Note' } else { 'OK' } }
    [Console]::WriteLine("`n $(if ($Warn) { $cAmber } else { $cGreen })$mark $Text$cOff`n")
    foreach ($line in $UiFacts) { [Console]::WriteLine(" $line") }
    if ($UiFacts.Count) { [Console]::WriteLine() }
    $UiFacts.Clear()
}
