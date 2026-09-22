# Prüft, ob ffmpeg da ist (installiert es sonst), und listet alles Material auf.
. (Join-Path $PSScriptRoot 'gemeinsam.ps1')

Info ''
Info '=== Schritt 1: ffmpeg suchen ==='
$FF = Finde-FFmpeg
if (-not $FF) {
    Info 'ffmpeg fehlt. Ich installiere jetzt NUR ffmpeg (mit winget, dem Windows-Installer) ...'
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Abbruch 'winget fehlt. Bitte "App-Installer" aus dem Microsoft Store installieren und nochmals starten.'
    }
    & winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements
    $FF = Finde-FFmpeg
    if (-not $FF) { Abbruch 'ffmpeg konnte nicht installiert werden. Bitte PC neu starten und nochmals versuchen.' }
}
$version = ((Starte $FF.FFmpeg @('-hide_banner', '-version')).Out -split "`n")[0]
Gut "ffmpeg gefunden: $version"

Info ''
Info '=== Schritt 2: Material ansehen ==='
foreach ($o in 'Roh', 'Musik', 'Fertig', 'Untertitel') {
    if (-not (Test-Path -LiteralPath $Ordner[$o])) { New-Item -ItemType Directory -Path $Ordner[$o] | Out-Null }
}
$dateien = @(Get-ChildItem -LiteralPath $Ordner.Roh -File | Sort-Object Name) +
           @(Get-ChildItem -LiteralPath $Ordner.Musik -File -ErrorAction SilentlyContinue | Sort-Object Name)
if ($dateien.Count -eq 0) { Abbruch "Im Ordner $($Ordner.Roh) liegt nichts." }

$zeilen = New-Object System.Collections.Generic.List[object]
$probleme = New-Object System.Collections.Generic.List[string]
foreach ($d in $dateien) {
    Write-Host "  lese $($d.Name) ..." -ForegroundColor DarkGray
    $art = Art-Von $d.FullName
    if ($art -eq 'Unbekannt') { $probleme.Add("$($d.Name): unbekannter Dateityp, wird ignoriert."); continue }
    $i = Hole-Info $d.FullName
    if (-not $i) { $probleme.Add("$($d.Name): kann nicht gelesen werden (defekt oder unbekanntes Format)."); continue }
    $laut = $null
    if ($i.HatTon) { $laut = Miss-Lautheit $d.FullName }
    $format = '-'
    if ($i.Breite -gt 0) {
        if ($i.Hoehe -gt $i.Breite) { $format = 'Hoch' } elseif ($i.Hoehe -lt $i.Breite) { $format = 'Quer' } else { $format = 'Quadrat' }
    }
    $zeilen.Add([pscustomobject]@{
        Datei      = $d.Name
        Art        = $art
        Laenge     = if ($art -eq 'Foto') { '-' } else { (Txt $i.Dauer 1) + ' s' }
        Aufloesung = if ($i.Breite) { "$($i.Breite)x$($i.Hoehe)" } else { '-' }
        Format     = $format
        Bilder_s   = if ($art -eq 'Video' -and $i.Fps) { Txt $i.Fps 1 } else { '-' }
        Ton        = if ($art -eq 'Foto') { '-' } elseif ($laut) { (Txt $laut.input_i 1) + ' LUFS (' + (Pegel-Wort $laut.input_i) + ')' } else { 'kein Ton' }
        _Info      = $i
        _Laut      = $laut
    })
}

$zeilen | Format-Table Datei, Art, Laenge, Aufloesung, Format, Bilder_s, Ton -AutoSize | Out-String -Width 200 | Write-Host

# --- Was passt nicht zusammen? ---
$clips = @($zeilen | Where-Object { $_.Art -in 'Video', 'Foto' })
$videos = @($zeilen | Where-Object { $_.Art -eq 'Video' })
$formate = @($clips | ForEach-Object { $_.Format } | Sort-Object -Unique)
if ($formate -contains 'Quer' -and $formate -contains 'Hoch') {
    $probleme.Add('Hoch- und Querformat gemischt. Querformat-Clips bekommen oben/unten einen unscharfen Rand (oder werden zugeschnitten, siehe einstellungen.txt).')
}
foreach ($z in $clips) {
    $i = $z._Info
    $kurzeSeite = [Math]::Min($i.Breite, $i.Hoehe)
    if ($kurzeSeite -gt 0 -and $kurzeSeite -lt 1080) {
        $probleme.Add("$($z.Datei): nur $($z.Aufloesung). Wird auf Hochformat vergrössert und wirkt etwas weicher als das iPhone-Video.")
    }
    if ($i.HDR) {
        $probleme.Add("$($z.Datei): iPhone-HDR-Video. Wird in normale Farben umgerechnet (sonst sähe es blass aus). Farben im Ergebnis kurz prüfen.")
    }
    if ($z.Art -eq 'Video' -and $i.Fps -gt 0 -and [Math]::Abs($i.Fps - 30) -gt 0.5) {
        $probleme.Add("$($z.Datei): $($z.Bilder_s) Bilder pro Sekunde statt 30. Wird angepasst (bei 24 -> 30 kaum sichtbar).")
    }
    if ($z.Art -eq 'Video' -and -not $i.HatTon) { $probleme.Add("$($z.Datei): hat keinen Ton. Dort hört man nur die Musik.") }
    if ($z.Art -eq 'Foto' -and [IO.Path]::GetExtension($z.Datei).ToLower() -in '.heic', '.heif') {
        $probleme.Add("$($z.Datei): HEIC-Foto (iPhone). Falls es später Probleme macht: auf dem iPhone als JPG teilen/speichern.")
    }
}
$mitTon = @($videos | Where-Object { $_._Laut -and $_._Laut.input_i -gt -45 })
if ($mitTon.Count -ge 2) {
    $werte = $mitTon | ForEach-Object { $_._Laut.input_i }
    $diff = ($werte | Measure-Object -Maximum).Maximum - ($werte | Measure-Object -Minimum).Minimum
    if ($diff -gt 6) { $probleme.Add("Die Clips sind unterschiedlich laut (bis $(Txt $diff 0) LUFS Unterschied). Wird beim Bauen automatisch angeglichen.") }
}
foreach ($z in $videos) {
    if ($z._Laut -and $z._Laut.input_tp -gt -0.5) { $probleme.Add("$($z.Datei): Ton ist stellenweise übersteuert (zu laut aufgenommen). Das kann man nachträglich nur begrenzt retten.") }
}
$e = Lies-Einstellungen
$summe = ($videos | ForEach-Object { $_._Info.Dauer } | Measure-Object -Sum).Sum
$summe += 3 * @($clips | Where-Object { $_.Art -eq 'Foto' }).Count
$gesamt = $summe - $e.Uebergang * [Math]::Max(0, $clips.Count - 1)
Info ("Gesamtlänge, wenn alles drin ist (Fotos je 3 s, mit Überblendungen): ca. {0} s" -f (Txt $gesamt 1))
if ($gesamt -gt $e.Maximale_Laenge) {
    $probleme.Add("Alles zusammen ist ca. $(Txt $gesamt 1) s lang, erlaubt sind $($e.Maximale_Laenge) s. In reihenfolge.txt etwas weglassen oder kürzen (z. B. 'botschaft.mov | 1-44').")
}
if (-not ($zeilen | Where-Object { $_.Art -eq 'Musik' })) {
    $probleme.Add('Im Ordner "musik" liegt keine Musik. Das Video wird dann ohne Hintergrundmusik gebaut.')
}

Info ''
if ($probleme.Count -eq 0) { Gut 'Alles passt gut zusammen.' }
else {
    Info 'Das passt nicht ganz zusammen (wird grösstenteils automatisch gelöst):'
    foreach ($p in $probleme) { Hinweis $p }
}

# Bericht zusätzlich als Textdatei speichern
$bericht = Join-Path $Basis 'material-bericht.txt'
$text = ($zeilen | Format-Table Datei, Art, Laenge, Aufloesung, Format, Bilder_s, Ton -AutoSize | Out-String -Width 200)
$text += "`r`nHinweise:`r`n" + (($probleme | ForEach-Object { "- $_" }) -join "`r`n")
Schreibe-Textdatei $bericht $text
Info ''
Info "Bericht gespeichert: $bericht"
