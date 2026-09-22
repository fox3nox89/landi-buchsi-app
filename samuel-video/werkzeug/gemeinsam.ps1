# Gemeinsame Hilfsfunktionen für "Material pruefen" und "Video bauen".
# Diese Datei muss nicht angepasst werden.

$ErrorActionPreference = 'Continue'
$Inv = [Globalization.CultureInfo]::InvariantCulture

$Basis = Split-Path -Parent $PSScriptRoot
$Ordner = @{
    Roh        = Join-Path $Basis 'rohmaterial'
    Musik      = Join-Path $Basis 'musik'
    Fertig     = Join-Path $Basis 'fertig'
    Untertitel = Join-Path $Basis 'untertitel'
    Arbeit     = Join-Path $Basis '_arbeit'
}

$VideoEndungen = @('.mp4', '.mov', '.m4v', '.mkv', '.avi', '.webm', '.3gp', '.mts')
$FotoEndungen  = @('.jpg', '.jpeg', '.png', '.heic', '.heif', '.webp', '.bmp', '.tif', '.tiff')
$AudioEndungen = @('.mp3', '.m4a', '.wav', '.aac', '.ogg', '.flac', '.opus')

# Ziel-Lautheit der Stimme (so laut wie typische Handy-Videos)
$ZielLautheit = -16

# Rechnet mit niedriger Priorität, damit der PC nebenher brauchbar bleibt (z. B. für Spiele).
try { (Get-Process -Id $PID).PriorityClass = 'BelowNormal' } catch { }

function Info([string]$t) { Write-Host $t }
function Hinweis([string]$t) { Write-Host "  ! $t" -ForegroundColor Yellow }
function Gut([string]$t) { Write-Host $t -ForegroundColor Green }
function Abbruch([string]$t) {
    Write-Host ''
    Write-Host "STOPP: $t" -ForegroundColor Red
    exit 1
}

function Zahl([string]$s) {
    return [double]::Parse(($s.Trim() -replace ',', '.'), $Inv)
}
function Txt([double]$z, [int]$stellen = 3) {
    return [Math]::Round($z, $stellen).ToString($Inv)
}

# Liest eine Textdatei, egal ob als UTF-8 oder im alten Windows-Format gespeichert.
function Lies-Textdatei([string]$pfad) {
    $bytes = [IO.File]::ReadAllBytes($pfad)
    try {
        $text = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes)
    } catch {
        try { $text = [Text.Encoding]::GetEncoding(1252).GetString($bytes) }
        catch { $text = [Text.Encoding]::GetEncoding(28591).GetString($bytes) }
    }
    return ($text.TrimStart([char]0xFEFF) -split "\r?\n")
}

function Schreibe-Textdatei([string]$pfad, [string]$inhalt) {
    [IO.File]::WriteAllText($pfad, $inhalt, (New-Object System.Text.UTF8Encoding($false)))
}

# Zeilen ohne Kommentare (# ...) und ohne Leerzeilen, mit Zeilennummer
function Lies-Nutzzeilen([string]$pfad) {
    $nr = 0
    foreach ($z in (Lies-Textdatei $pfad)) {
        $nr++
        $z = ($z -replace '#.*$', '').Trim()
        if ($z) { [pscustomobject]@{ Nr = $nr; Text = $z } }
    }
}

function Lies-Einstellungen {
    $e = @{
        Uebergang        = 0.5
        Musik            = 'ja'
        Musik_Lautstaerke = -20
        Rand             = 'unscharf'
        Maximale_Laenge  = 60
        Titel_Groesse    = 78
    }
    $pfad = Join-Path $Basis 'einstellungen.txt'
    if (Test-Path -LiteralPath $pfad) {
        foreach ($z in (Lies-Nutzzeilen $pfad)) {
            if ($z.Text -match '^\s*([A-Za-z_]+)\s*=\s*(.+?)\s*$') {
                $e[$Matches[1]] = $Matches[2]
            }
        }
    }
    foreach ($k in 'Uebergang', 'Musik_Lautstaerke', 'Maximale_Laenge', 'Titel_Groesse') {
        try { $e[$k] = Zahl ([string]$e[$k]) } catch { Abbruch "In einstellungen.txt ist '$k' keine Zahl." }
    }
    $e.Musik = ([string]$e.Musik).ToLower()
    $e.Rand = ([string]$e.Rand).ToLower()
    return $e
}

# --- Programme aufrufen -------------------------------------------------------

function Quote-Arg([string]$a) {
    if ($a -eq '') { return '""' }
    if ($a -notmatch '[\s"]') { return $a }
    $a = $a -replace '(\\*)"', '$1$1\"'
    $a = $a -replace '(\\+)$', '$1$1'
    return '"' + $a + '"'
}

function Starte([string]$exe, [string[]]$argumente, [string]$ordner = '', [switch]$Live) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.Arguments = (($argumente | ForEach-Object { Quote-Arg $_ }) -join ' ')
    $psi.UseShellExecute = $false
    if ($ordner) { $psi.WorkingDirectory = $ordner }
    if (-not $Live) {
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
        $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    }
    $p = [System.Diagnostics.Process]::Start($psi)
    if ($Live) {
        $p.WaitForExit()
        return [pscustomobject]@{ Code = $p.ExitCode; Out = ''; Err = '' }
    }
    $errTask = $p.StandardError.ReadToEndAsync()
    $out = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    return [pscustomobject]@{ Code = $p.ExitCode; Out = $out; Err = $errTask.Result }
}

function Finde-FFmpeg {
    $exe = if ($env:OS -eq 'Windows_NT') { '.exe' } else { '' }
    $kandidaten = New-Object System.Collections.Generic.List[string]
    $kandidaten.Add((Join-Path $PSScriptRoot "ffmpeg\bin\ffmpeg$exe"))
    $c = Get-Command ffmpeg -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { $kandidaten.Add($c.Source) }
    if ($env:LOCALAPPDATA) {
        $kandidaten.Add((Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\ffmpeg.exe'))
        $pakete = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
        if (Test-Path $pakete) {
            Get-ChildItem $pakete -Filter 'ffmpeg.exe' -Recurse -ErrorAction SilentlyContinue |
                ForEach-Object { $kandidaten.Add($_.FullName) }
        }
    }
    foreach ($k in $kandidaten) {
        if ($k -and (Test-Path -LiteralPath $k)) {
            $probe = Join-Path (Split-Path $k) "ffprobe$exe"
            if (Test-Path -LiteralPath $probe) { return @{ FFmpeg = $k; FFprobe = $probe } }
        }
    }
    return $null
}

function Hat-Filter([string]$name) {
    $r = Starte $FF.FFmpeg @('-hide_banner', '-filters')
    return ($r.Out -match "\s$name\s")
}

# --- Dateien untersuchen ------------------------------------------------------

function Art-Von([string]$pfad) {
    $end = [IO.Path]::GetExtension($pfad).ToLower()
    if ($VideoEndungen -contains $end) { return 'Video' }
    if ($FotoEndungen -contains $end) { return 'Foto' }
    if ($AudioEndungen -contains $end) { return 'Musik' }
    return 'Unbekannt'
}

function Hole-Info([string]$pfad) {
    $r = Starte $FF.FFprobe @('-v', 'error', '-print_format', 'json', '-show_format', '-show_streams', $pfad)
    if ($r.Code -ne 0 -or -not $r.Out) { return $null }
    $j = $r.Out | ConvertFrom-Json
    $info = [ordered]@{
        Pfad = $pfad; Name = [IO.Path]::GetFileName($pfad); Art = (Art-Von $pfad)
        Dauer = 0.0; Breite = 0; Hoehe = 0; Fps = 0.0; VFR = $false; HDR = ''
        HatTon = $false; Codec = ''
    }
    if ($j.format.duration) { $info.Dauer = Zahl $j.format.duration }
    $v = $j.streams | Where-Object { $_.codec_type -eq 'video' -and -not ($_.disposition -and $_.disposition.attached_pic -eq 1) } | Select-Object -First 1
    if ($v) {
        $info.Codec = $v.codec_name
        $w = [int]$v.width; $h = [int]$v.height
        # Handy-Videos sind oft "gedreht" gespeichert
        $rot = 0
        if ($v.side_data_list) {
            foreach ($sd in $v.side_data_list) { if ($null -ne $sd.rotation) { $rot = [int]$sd.rotation } }
        }
        if ($v.tags -and $v.tags.rotate) { $rot = [int]$v.tags.rotate }
        if ([Math]::Abs($rot) % 180 -eq 90) { $t = $w; $w = $h; $h = $t }
        $info.Breite = $w; $info.Hoehe = $h
        foreach ($feld in 'avg_frame_rate', 'r_frame_rate') {
            $fr = $v.$feld
            if ($fr -and $fr -match '^(\d+)/(\d+)$' -and [int]$Matches[2] -ne 0) {
                $f = [double]$Matches[1] / [double]$Matches[2]
                if ($feld -eq 'avg_frame_rate') { $info.Fps = $f }
                elseif ($info.Fps -gt 0 -and [Math]::Abs($f - $info.Fps) -gt 0.5) { $info.VFR = $true }
            }
        }
        if ($v.color_transfer -in @('arib-std-b67', 'smpte2084')) { $info.HDR = $v.color_transfer }
    }
    if ($j.streams | Where-Object { $_.codec_type -eq 'audio' }) { $info.HatTon = $true }
    return [pscustomobject]$info
}

# Misst die Lautheit (LUFS). Gibt $null zurück, wenn kein Ton vorhanden ist.
function Miss-Lautheit([string]$pfad, [string]$vorfilter = '') {
    $af = 'loudnorm=I=' + $ZielLautheit + ':TP=-1.5:LRA=11:print_format=json'
    if ($vorfilter) { $af = "$vorfilter,$af" }
    $r = Starte $FF.FFmpeg @('-hide_banner', '-nostats', '-i', $pfad, '-map', '0:a:0', '-vn', '-af', $af, '-f', 'null', '-')
    $m = [regex]::Match($r.Err, '\{[^{}]*"input_i"[^{}]*\}')
    if (-not $m.Success) { return $null }
    $j = $m.Value | ConvertFrom-Json
    $res = @{}
    foreach ($k in 'input_i', 'input_tp', 'input_lra', 'input_thresh', 'target_offset') {
        $wert = [string]$j.$k
        if ($wert -match 'inf') { $res[$k] = -99.0 } else { $res[$k] = Zahl $wert }
    }
    return $res
}

function Pegel-Wort($lufs) {
    if ($null -eq $lufs) { return 'kein Ton' }
    if ($lufs -le -45) { return 'praktisch still' }
    if ($lufs -lt -28) { return 'sehr leise' }
    if ($lufs -lt -20) { return 'eher leise' }
    if ($lufs -le -12) { return 'gut' }
    return 'sehr laut'
}
