# Baut aus rohmaterial + reihenfolge.txt + titel.txt (+ Musik, + Untertitel) das fertige Video.
# Originaldateien werden nur gelesen, nie verändert.
. (Join-Path $PSScriptRoot 'gemeinsam.ps1')

Info ''
Info '=== Video bauen ==='
$FF = Finde-FFmpeg
if (-not $FF) { Abbruch 'ffmpeg fehlt. Bitte zuerst "Material pruefen.bat" starten, das installiert ffmpeg.' }
$E = Lies-Einstellungen
$Ueb = $E.Uebergang
$BW = 1080; $BH = 1920

foreach ($o in 'Roh', 'Musik', 'Fertig', 'Untertitel') {
    if (-not (Test-Path -LiteralPath $Ordner[$o])) { New-Item -ItemType Directory -Path $Ordner[$o] | Out-Null }
}
# Arbeitsordner für Zwischendateien (wird bei jedem Durchlauf geleert)
$Arb = $Ordner.Arbeit
if ((Split-Path -Leaf $Arb) -ne '_arbeit') { Abbruch 'Interner Fehler beim Arbeitsordner.' }
if (Test-Path -LiteralPath $Arb) { Get-ChildItem -LiteralPath $Arb | Remove-Item -Recurse -Force }
else { New-Item -ItemType Directory -Path $Arb | Out-Null }

# --- Schrift -----------------------------------------------------------------
$windir = if ($env:WINDIR) { $env:WINDIR } else { 'C:\Windows' }
$schriften = @(
    @{ Datei = "$windir\Fonts\arialbd.ttf"; Name = 'Arial' },
    @{ Datei = "$windir\Fonts\segoeuib.ttf"; Name = 'Segoe UI' },
    @{ Datei = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'; Name = 'DejaVu Sans' }
)
$Schrift = $schriften | Where-Object { Test-Path -LiteralPath $_.Datei } | Select-Object -First 1
if (-not $Schrift) { Abbruch 'Keine passende Schrift gefunden (Arial fett).' }
Copy-Item -LiteralPath $Schrift.Datei (Join-Path $Arb 'schrift.ttf')

# --- reihenfolge.txt -------------------------------------------------------------
$rfPfad = Join-Path $Basis 'reihenfolge.txt'
$rfZeilen = @()
if (Test-Path -LiteralPath $rfPfad) { $rfZeilen = @(Lies-Nutzzeilen $rfPfad) }
if ($rfZeilen.Count -eq 0) {
    $vorschlag = Get-ChildItem -LiteralPath $Ordner.Roh -File | Sort-Object Name |
        Where-Object { (Art-Von $_.FullName) -in 'Video', 'Foto' } |
        ForEach-Object { if ((Art-Von $_.FullName) -eq 'Foto') { "$($_.Name) | 3" } else { $_.Name } }
    $kopf = @(
        '# Reihenfolge der Clips: eine Datei pro Zeile, von oben nach unten.'
        '# Zeilen mit # am Anfang werden ignoriert.'
        '#   botschaft.mov              -> ganzer Clip'
        '#   botschaft.mov | 1.5-44     -> nur von Sekunde 1.5 bis 44'
        '#   flow1.mp4 | stumm          -> Clip ohne eigenen Ton'
        '#   flow1.mp4 | leise          -> eigener Ton leiser als die Stimme'
        '#   foto1.jpg | 4              -> Foto 4 Sekunden lang zeigen'
        '#   flow1.mp4 | zuschneiden    -> Querformat füllt das ganze Bild (Ränder werden abgeschnitten)'
        ''
    )
    Schreibe-Textdatei $rfPfad (($kopf + $vorschlag) -join "`r`n")
    Info "reihenfolge.txt war leer. Ich habe einen Vorschlag gespeichert: $rfPfad"
    Info 'Bitte öffnen, Reihenfolge prüfen, speichern und dann "Video bauen.bat" nochmals starten.'
    exit 0
}

$clips = New-Object System.Collections.Generic.List[object]
foreach ($z in $rfZeilen) {
    $teile = $z.Text -split '\|'
    $name = $teile[0].Trim()
    $rest = (($teile | Select-Object -Skip 1) -join ' ') -replace '(\d)\s*-\s*(\d)', '$1-$2'
    $pfad = Join-Path $Ordner.Roh $name
    if (-not (Test-Path -LiteralPath $pfad)) { Abbruch "reihenfolge.txt, Zeile $($z.Nr): Datei '$name' gibt es im Ordner rohmaterial nicht (Schreibweise prüfen)." }
    $c = [ordered]@{ Nr = $z.Nr; Name = $name; Pfad = $pfad; Art = (Art-Von $pfad); Von = -1.0; Bis = -1.0; FotoDauer = 3.0; Stumm = $false; Leise = $false; Rand = $E.Rand }
    if ($c.Art -notin 'Video', 'Foto') { Abbruch "reihenfolge.txt, Zeile $($z.Nr): '$name' ist kein Video und kein Foto." }
    foreach ($tok in ($rest -split '\s+' | Where-Object { $_ })) {
        $t = $tok.ToLower()
        if ($t -match '^(\d+(?:[.,]\d+)?)-(\d+(?:[.,]\d+)?)$') { $c.Von = Zahl $Matches[1]; $c.Bis = Zahl $Matches[2] }
        elseif ($t -match '^\d+(?:[.,]\d+)?s?$') { $c.FotoDauer = Zahl ($t.TrimEnd('s')) }
        elseif ($t -eq 'stumm') { $c.Stumm = $true }
        elseif ($t -eq 'leise') { $c.Leise = $true }
        elseif ($t -in 'unscharf', 'schwarz', 'zuschneiden') { $c.Rand = $t }
        else { Abbruch "reihenfolge.txt, Zeile $($z.Nr): '$tok' verstehe ich nicht." }
    }
    $clips.Add([pscustomobject]$c)
}

# --- Jeden Clip einzeln aufs gleiche Format bringen ------------------------------
$hatZscale = Hat-Filter 'zscale'
$teilDateien = New-Object System.Collections.Generic.List[string]
$dauern = New-Object System.Collections.Generic.List[double]
$n = 0
foreach ($c in $clips) {
    $n++
    $info = Hole-Info $c.Pfad
    if (-not $info) { Abbruch "$($c.Name) kann nicht gelesen werden." }
    $teil = 'teil_{0:D2}.mkv' -f $n
    $eingabe = @()
    $vf = '[0:v]'
    $af = ''
    $vonText = ''
    $geschnitten = $false

    if ($c.Art -eq 'Video') {
        $von = [Math]::Max(0, $c.Von)
        $bis = if ($c.Bis -gt 0) { [Math]::Min($c.Bis, $info.Dauer) } else { $info.Dauer }
        if ($c.Bis -gt $info.Dauer + 0.1) { Hinweis "$($c.Name) ist nur $(Txt $info.Dauer 1) s lang, 'bis' wird angepasst." }
        $dauer = $bis - $von
        if ($dauer -lt (2 * $Ueb + 0.5)) { Abbruch "reihenfolge.txt, Zeile $($c.Nr): '$($c.Name)' wäre nur $(Txt $dauer 1) s lang, das ist zu kurz." }
        $eingabe = @('-i', $c.Pfad)
        $geschnitten = ($von -gt 0 -or $bis -lt $info.Dauer - 0.05)
        if ($geschnitten) {
            $vf += "trim=start=$(Txt $von):end=$(Txt $bis),"
            $vonText = " (von $(Txt $von 1) bis $(Txt $bis 1) s)"
        }
    } else {
        $dauer = $c.FotoDauer
        if ($dauer -lt (2 * $Ueb + 0.5)) { Abbruch "reihenfolge.txt, Zeile $($c.Nr): Foto-Dauer ist zu kurz." }
        $eingabe = @('-loop', '1', '-framerate', '30', '-i', $c.Pfad)
    }
    Info ("Clip {0}/{1}: {2}{3}, {4} s" -f $n, $clips.Count, $c.Name, $vonText, (Txt $dauer 1))

    # iPhone-HDR in normale Farben umrechnen
    if ($info.HDR) {
        if ($hatZscale) {
            $vf += "zscale=tin=$($info.HDR):min=bt2020nc:pin=bt2020:t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p,"
        } else {
            Hinweis "$($c.Name) ist HDR, aber dieses ffmpeg kann es nicht umrechnen. Farben könnten blass wirken."
        }
    }

    # Auf 1080x1920 bringen, ohne zu verzerren
    $seitenverh = if ($info.Hoehe) { $info.Breite / $info.Hoehe } else { 9 / 16 }
    if ([Math]::Abs($seitenverh - $BW / $BH) -lt 0.01) {
        $vf += "scale=${BW}:${BH}:flags=lanczos"
    } elseif ($c.Rand -eq 'zuschneiden') {
        $vf += "scale=${BW}:${BH}:force_original_aspect_ratio=increase:flags=lanczos,crop=${BW}:${BH}"
    } elseif ($c.Rand -eq 'schwarz') {
        $vf += "scale=${BW}:${BH}:force_original_aspect_ratio=decrease:force_divisible_by=2:flags=lanczos,pad=${BW}:${BH}:(ow-iw)/2:(oh-ih)/2:black"
    } else {
        $vf += "split[g][k];[g]scale=270:480:force_original_aspect_ratio=increase,crop=270:480,boxblur=12:3,scale=${BW}:${BH},eq=brightness=-0.10:saturation=0.8[hg];" +
               "[k]scale=${BW}:${BH}:force_original_aspect_ratio=decrease:force_divisible_by=2:flags=lanczos[vg];[hg][vg]overlay=(W-w)/2:(H-h)/2"
    }
    $vf += ',setsar=1'

    # Untertitel (falls vorhanden): untertitel\<Clipname>.srt
    $srt = Join-Path $Ordner.Untertitel ([IO.Path]::GetFileNameWithoutExtension($c.Name) + '.srt')
    if (Test-Path -LiteralPath $srt) {
        $srtKopie = 'ut_{0:D2}.srt' -f $n
        Schreibe-Textdatei (Join-Path $Arb $srtKopie) ((Lies-Textdatei $srt) -join "`n")
        $stil = "Fontname=$($Schrift.Name),Bold=1,Fontsize=11,PrimaryColour=&H00FFFFFF,OutlineColour=&H80000000,BackColour=&H80000000,BorderStyle=3,Outline=3,Shadow=0,Alignment=2,MarginV=36,MarginL=24,MarginR=24"
        $vf += ",subtitles=${srtKopie}:fontsdir=.:force_style='$stil'"
        Info '   mit Untertiteln'
    }
    $vf += ',setpts=PTS-STARTPTS,fps=30,tpad=stop_mode=clone:stop_duration=2,format=yuv420p[v]'

    # Ton: Stimme angleichen und gut verständlich machen
    $tonDa = ($c.Art -eq 'Video' -and $info.HatTon -and -not $c.Stumm)
    if ($tonDa) {
        $avor = ''
        if ($geschnitten) { $avor = "atrim=start=$(Txt $von):end=$(Txt $bis),asetpts=PTS-STARTPTS," }
        $avor += 'aresample=48000,aformat=channel_layouts=stereo,highpass=f=80'
        $l = Miss-Lautheit $c.Pfad $avor
        $ziel = if ($c.Leise) { $ZielLautheit - 8 } else { $ZielLautheit }
        if ($l -and $l.input_i -gt -45) {
            $norm = "loudnorm=I=${ziel}:TP=-1.5:LRA=11:measured_I=$(Txt $l.input_i 2):measured_TP=$(Txt $l.input_tp 2):measured_LRA=$(Txt $l.input_lra 2):measured_thresh=$(Txt $l.input_thresh 2):offset=$(Txt $l.target_offset 2):linear=true,aresample=48000"
            Info "   Ton: $(Txt $l.input_i 1) LUFS -> $ziel LUFS"
        } else {
            $norm = 'anull'
            Info '   Ton: praktisch still, bleibt wie er ist'
        }
        $af = "[0:a:0]$avor,$norm,apad[a]"
    } else {
        $eingabe += @('-f', 'lavfi', '-i', 'anullsrc=r=48000:cl=stereo')
        $af = '[1:a]anull[a]'
    }

    $argumente = @('-hide_banner', '-y', '-loglevel', 'error') + $eingabe + @(
        '-filter_complex', "$vf;$af", '-map', '[v]', '-map', '[a]', '-t', (Txt $dauer),
        '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '14', '-pix_fmt', 'yuv420p', '-r', '30',
        '-c:a', 'pcm_s16le', '-ar', '48000', '-ac', '2', $teil)
    $r = Starte $FF.FFmpeg $argumente $Arb
    if ($r.Code -ne 0) {
        Write-Host $r.Err -ForegroundColor DarkGray
        Abbruch "Clip '$($c.Name)' konnte nicht umgewandelt werden (siehe Meldung oben)."
    }
    $teilDateien.Add($teil)
    $dauern.Add($dauer)
}

# --- Zeitplan -----------------------------------------------------------------------
$starts = New-Object System.Collections.Generic.List[double]
$Gesamt = 0.0
for ($k = 0; $k -lt $dauern.Count; $k++) {
    if ($k -eq 0) { $starts.Add(0.0); $Gesamt = $dauern[0] }
    else { $starts.Add($Gesamt - $Ueb); $Gesamt = $Gesamt + $dauern[$k] - $Ueb }
}
$Ende = [Math]::Min($Gesamt, $E.Maximale_Laenge)
Info ''
Info 'Zeitplan im fertigen Video (hilft beim Ausfüllen von titel.txt):'
for ($k = 0; $k -lt $clips.Count; $k++) {
    Info ("   {0,6} s bis {1,6} s   {2}" -f (Txt $starts[$k] 1), (Txt ($starts[$k] + $dauern[$k]) 1), $clips[$k].Name)
}
Info "   Gesamt: $(Txt $Gesamt 1) s"
if ($Gesamt -gt $E.Maximale_Laenge + 0.01) {
    Hinweis "Das Video wäre $(Txt $Gesamt 1) s lang. Es wird bei $($E.Maximale_Laenge) s sanft ausgeblendet und abgeschnitten. Besser: in reihenfolge.txt kürzen."
}

# --- Titel ---------------------------------------------------------------------------
$hatYAlign = ((Starte $FF.FFmpeg @('-hide_banner', '-h', 'filter=drawtext')).Out -match 'y_align')
$titelFilter = New-Object System.Collections.Generic.List[string]
$titelPfad = Join-Path $Basis 'titel.txt'
$titel = New-Object System.Collections.Generic.List[object]
if (Test-Path -LiteralPath $titelPfad) {
    foreach ($z in (Lies-Nutzzeilen $titelPfad)) {
        $teile = @($z.Text -split '\|' | ForEach-Object { $_.Trim() })
        if ($teile.Count -lt 3) { Abbruch "titel.txt, Zeile $($z.Nr): Bitte so schreiben:  von | bis | Text" }
        try {
            $von = Zahl $teile[0]
            $bis = if ($teile[1].ToLower() -eq 'ende') { $Ende } else { Zahl $teile[1] }
        } catch { Abbruch "titel.txt, Zeile $($z.Nr): 'von' und 'bis' müssen Sekunden sein (z. B. 1.5), oder 'ende'." }
        $ort = if ($teile.Count -ge 4 -and $teile[3].ToLower() -eq 'mitte') { 'mitte' } else { 'oben' }
        if ($bis -le $von) { Abbruch "titel.txt, Zeile $($z.Nr): 'bis' muss grösser sein als 'von'." }
        if ($von -ge $Ende) { Hinweis "titel.txt, Zeile $($z.Nr): beginnt erst nach dem Videoende, wird weggelassen."; continue }
        if ($bis -gt $Ende) { $bis = $Ende }
        $titel.Add([pscustomobject]@{ Nr = $z.Nr; Von = $von; Bis = $bis; Text = $teile[2]; Ort = $ort })
    }
}
$sortiert = @($titel | Sort-Object Von)
for ($k = 1; $k -lt $sortiert.Count; $k++) {
    if ($sortiert[$k].Von -lt $sortiert[$k - 1].Bis) {
        Abbruch "titel.txt: Zeile $($sortiert[$k - 1].Nr) und Zeile $($sortiert[$k].Nr) sind gleichzeitig sichtbar. Bitte Zeiten so ändern, dass sie sich nicht überschneiden."
    }
}

# Verteilt die Wörter möglichst gleichmässig auf so wenig Zeilen wie nötig
function Verteile([string[]]$woerter, [int]$zeilen) {
    if ($zeilen -le 1 -or $woerter.Count -le 1) { return , @($woerter -join ' ') }
    $best = $null; $bestMax = [int]::MaxValue
    for ($i = 1; $i -le $woerter.Count - 1; $i++) {
        $erste = ($woerter[0..($i - 1)] -join ' ')
        $rest = Verteile $woerter[$i..($woerter.Count - 1)] ($zeilen - 1)
        $max = (@($erste) + $rest | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum
        if ($max -lt $bestMax) { $bestMax = $max; $best = @($erste) + $rest }
    }
    return , $best
}

function Umbrechen([string]$text, [int]$maxZeichen) {
    $alle = New-Object System.Collections.Generic.List[string]
    foreach ($absatz in ($text -split '//')) {
        $woerter = @($absatz.Trim() -split '\s+' | Where-Object { $_ })
        if ($woerter.Count -eq 0) { continue }
        $anzahl = 1; $zeile = ''
        foreach ($wort in $woerter) {
            if ($zeile -eq '') { $zeile = $wort }
            elseif (($zeile.Length + 1 + $wort.Length) -le $maxZeichen) { $zeile += " $wort" }
            else { $anzahl++; $zeile = $wort }
        }
        foreach ($z in (Verteile $woerter ([Math]::Min($anzahl, $woerter.Count)))) { $alle.Add($z) }
    }
    return , $alle
}

$tn = 0
foreach ($t in $sortiert) {
    $tn++
    $fs = [int]$E.Titel_Groesse
    do {
        $maxZeichen = [Math]::Floor(($BW - 2 * 100) / ($fs * 0.62))
        $zeilen = Umbrechen $t.Text $maxZeichen
        $zuBreit = @($zeilen | Where-Object { $_.Length -gt $maxZeichen }).Count -gt 0
        $zuViel = $zeilen.Count -gt 3
        if (($zuBreit -or $zuViel) -and $fs -gt 52) { $fs -= 4 } else { break }
    } while ($true)
    if ($zuBreit -or $zuViel) { Hinweis "titel.txt, Zeile $($t.Nr): Text ist sehr lang und passt evtl. nicht schön. Bitte kürzen." }

    $rand = [int]($fs * 0.28)
    $abstand = [int]($fs * 1.2) + 2 * $rand
    $blockHoehe = $zeilen.Count * $abstand
    $oben = if ($t.Ort -eq 'mitte') { [int](($BH - $blockHoehe) / 2) } else { 250 }
    $a = Txt $t.Von 2; $b = Txt $t.Bis 2
    $alpha = "max(0,min(1,min((t-$a)/0.3,($b-t)/0.3)))"
    for ($zi = 0; $zi -lt $zeilen.Count; $zi++) {
        $datei = "titel_{0}_{1}.txt" -f $tn, ($zi + 1)
        Schreibe-Textdatei (Join-Path $Arb $datei) $zeilen[$zi]
        $y = $oben + $zi * $abstand + $rand
        $f = "drawtext=fontfile=schrift.ttf:textfile=${datei}:expansion=none:fontsize=${fs}:fontcolor=white" +
             ":borderw=2:bordercolor=black@0.5:box=1:boxcolor=black@0.45:boxborderw=${rand}" +
             ":x=(w-text_w)/2:y=${y}:enable='between(t,$a,$b)':alpha='$alpha'"
        if ($hatYAlign) { $f += ':y_align=font' }
        $titelFilter.Add($f)
    }
    Info "Titel $(Txt $t.Von 1)-$(Txt $t.Bis 1) s: $($zeilen -join ' / ')"
}

# --- Musik ---------------------------------------------------------------------------
$musik = $null
if ($E.Musik -ne 'nein') {
    $lieder = @(Get-ChildItem -LiteralPath $Ordner.Musik -File -ErrorAction SilentlyContinue | Where-Object { (Art-Von $_.FullName) -eq 'Musik' } | Sort-Object Name)
    if ($E.Musik -ne 'ja') { $lieder = @($lieder | Where-Object { $_.Name -eq $E.Musik }) }
    if ($lieder.Count -gt 0) {
        $musik = $lieder[0].FullName
        $ml = Miss-Lautheit $musik
        $gain = 0.0
        if ($ml -and $ml.input_i -gt -60) { $gain = ($ZielLautheit + $E.Musik_Lautstaerke) - $ml.input_i }
        Info "Musik: $($lieder[0].Name) (leise darunter, $($E.Musik_Lautstaerke) dB)"
        if ($lieder.Count -gt 1 -and $E.Musik -eq 'ja') { Hinweis 'Mehrere Musikdateien gefunden, ich nehme die erste. Andere wählen: in einstellungen.txt  Musik = dateiname.mp3' }
    } else {
        Hinweis 'Keine Musik gefunden, Video wird ohne Musik gebaut.'
    }
}

# --- Alles zusammenfügen ---------------------------------------------------------------
$eingabe = @()
foreach ($d in $teilDateien) { $eingabe += @('-i', $d) }
$g = New-Object System.Collections.Generic.List[string]
for ($k = 0; $k -lt $teilDateien.Count; $k++) {
    $g.Add("[${k}:v]settb=AVTB,fps=30,format=yuv420p[v$k]")
    $g.Add("[${k}:a]aformat=sample_rates=48000:channel_layouts=stereo[a$k]")
}
$vAkt = '[v0]'; $aAkt = '[a0]'
$laenge = $dauern[0]
for ($k = 1; $k -lt $teilDateien.Count; $k++) {
    $offset = $laenge - $Ueb
    $g.Add("${vAkt}[v$k]xfade=transition=fade:duration=$(Txt $Ueb):offset=$(Txt $offset)[xv$k]")
    $g.Add("${aAkt}[a$k]acrossfade=d=$(Txt $Ueb):c1=tri:c2=tri[xa$k]")
    $vAkt = "[xv$k]"; $aAkt = "[xa$k]"
    $laenge = $laenge + $dauern[$k] - $Ueb
}
$aus = Txt ($Ende - 0.8) 2
$vKette = @($titelFilter) + @('fade=t=in:st=0:d=0.5', "fade=t=out:st=${aus}:d=0.8", 'format=yuv420p')
$g.Add("$vAkt" + ($vKette -join ',') + '[vout]')
if ($musik) {
    $mi = $teilDateien.Count
    $eingabe += @('-stream_loop', '-1', '-i', $musik)
    $mAus = Txt ([Math]::Max(0, $Ende - 4)) 2
    $g.Add("[${mi}:a]aresample=48000,aformat=channel_layouts=stereo,atrim=0:$(Txt $Ende),asetpts=PTS-STARTPTS,volume=$(Txt $gain 2)dB,afade=t=in:d=1.5,afade=t=out:st=${mAus}:d=4[mus]")
    $g.Add("${aAkt}[mus]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.89:level=0,afade=t=out:st=${aus}:d=0.8[aout]")
} else {
    $g.Add("${aAkt}alimiter=limit=0.89:level=0,afade=t=out:st=${aus}:d=0.8[aout]")
}

function Kodiere([string]$maxrate, [string]$bufsize) {
    $argumente = @('-hide_banner', '-y', '-loglevel', 'error', '-stats') + $eingabe + @(
        '-filter_complex', ($g -join ';'), '-map', '[vout]', '-map', '[aout]', '-t', (Txt $Ende),
        '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-maxrate', $maxrate, '-bufsize', $bufsize,
        '-profile:v', 'high', '-level:v', '4.2', '-pix_fmt', 'yuv420p', '-r', '30',
        '-c:a', 'aac', '-b:a', '160k', '-ar', '48000',
        '-movflags', '+faststart', 'ergebnis.mp4')
    return (Starte $FF.FFmpeg $argumente $Arb -Live)
}

Info ''
Info 'Rechne das fertige Video (dauert etwa 1-2 Minuten) ...'
$r = Kodiere '8M' '16M'
if ($r.Code -ne 0) { Abbruch 'Das Zusammenfügen hat nicht geklappt (siehe Meldung oben).' }
$ergebnis = Join-Path $Arb 'ergebnis.mp4'
$mb = (Get-Item -LiteralPath $ergebnis).Length / 1MB
if ($mb -gt 95) {
    Hinweis "Datei ist $(Txt $mb 0) MB, rechne kleiner ..."
    $kbit = [int](85 * 8 * 1024 / $Ende) - 170
    $r = Kodiere "${kbit}k" "$([int]($kbit * 2))k"
    if ($r.Code -ne 0) { Abbruch 'Das Verkleinern hat nicht geklappt.' }
    $mb = (Get-Item -LiteralPath $ergebnis).Length / 1MB
}

# In "fertig" ablegen, nie etwas überschreiben
$stempel = Get-Date -Format 'yyyy-MM-dd_HH-mm'
$ziel = Join-Path $Ordner.Fertig "Samuel-Video_$stempel.mp4"
$nr = 2
while (Test-Path -LiteralPath $ziel) { $ziel = Join-Path $Ordner.Fertig "Samuel-Video_${stempel}_$nr.mp4"; $nr++ }
Copy-Item -LiteralPath $ergebnis $ziel

$check = Hole-Info $ziel
Info ''
Gut 'FERTIG!'
Gut "  Datei:  $ziel"
Gut "  Länge:  $(Txt $check.Dauer 1) s    Grösse: $(Txt $mb 1) MB    Format: $($check.Breite)x$($check.Hoehe)"
if ($env:OS -eq 'Windows_NT') { try { Invoke-Item -LiteralPath $Ordner.Fertig } catch { } }
