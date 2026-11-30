# PDF'lere sag tikla > Yazdir secenegi ekler.
# Kullanici profiline (HKCU) yazar; yonetici izni istemez.
# Varsayilan PDF goruntuleyicisini degistirmez.
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Windows.Forms
$dialog = New-Object System.Windows.Forms.OpenFileDialog
$dialog.Title = 'SumatraPDF Portable uygulamasini secin'
$dialog.Filter = 'SumatraPDF uygulamasi (SumatraPDF*.exe)|SumatraPDF*.exe|Uygulamalar (*.exe)|*.exe'
$dialog.CheckFileExists = $true

if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host 'Islem iptal edildi. Herhangi bir ayar degistirilmedi.'
    return
}

$exe = (Resolve-Path -LiteralPath $dialog.FileName).ProviderPath
if ((Split-Path -Path $exe -Leaf) -notmatch '^SumatraPDF[^\\/]*\.exe$') {
    throw 'Secilen dosya SumatraPDF uygulamasi gibi gorunmuyor. Islem yapilmadi.'
}

$base = 'HKCU:\Software\Classes\SystemFileAssociations\.pdf\shell'
# ASCII source for Windows PowerShell 5.1; build Turkish labels explicitly.
$printLabel = 'Yazd' + [char]0x0131 + 'r'
$dialogLabel = $printLabel + ' (Yaz' + [char]0x0131 + 'c' + [char]0x0131 + ' Se' + [char]0x00E7 + ')'
$entries = @(
    @{ Key = 'OpenSourcePdfQuickPrint'; Label = $printLabel; Args = '-print-to-default -print-settings "fit,center,paper=A4,ignore-pdf-print-settings"' },
    @{ Key = 'OpenSourcePdfPrintDialog'; Label = $dialogLabel; Args = '-print-dialog -exit-when-done' }
)

# Yalnizca kendi onceki kurulumumuzu guncelle; baska araclara dokunma.
foreach ($entry in $entries) {
    $key = "$base\$($entry.Key)"
    if (Test-Path -LiteralPath $key) {
        $marker = (Get-ItemProperty -LiteralPath $key -Name 'PdfQuickPrintProject' -ErrorAction SilentlyContinue).PdfQuickPrintProject
        if ($marker -ne '1') {
            throw "Bu secenek baska bir araca ait: $key. Mevcut ayarlar degistirilmedi."
        }
    }
}

foreach ($entry in $entries) {
    $key = "$base\$($entry.Key)"
    New-Item -Path "$key\command" -Force | Out-Null
    Set-Item -Path $key -Value $entry.Label
    New-ItemProperty -Path $key -Name 'MultiSelectModel' -PropertyType String -Value 'Document' -Force | Out-Null
    New-ItemProperty -Path $key -Name 'PdfQuickPrintProject' -PropertyType String -Value '1' -Force | Out-Null
    $command = '"' + $exe + '" ' + $entry.Args + ' "%1"'
    Set-Item -Path "$key\command" -Value $command
}


# Earlier installations used these two known names without a project marker.
# Only offer removal if the label and Sumatra print command match.
$legacy = @(
    @{ Key = 'PDFDirectPrint'; Label = $printLabel; Verb = '-print-to-default' },
    @{ Key = 'PDFPrintDialog'; Label = $dialogLabel; Verb = '-print-dialog' }
)
foreach ($entry in $legacy) {
    $key = "$base\$($entry.Key)"
    if (-not (Test-Path -LiteralPath $key)) { continue }
    $label = (Get-Item -LiteralPath $key).GetValue('')
    $commandKey = Get-Item -LiteralPath "$key\command" -ErrorAction SilentlyContinue
    $command = if ($commandKey) { $commandKey.GetValue('') } else { '' }
    if ($label -eq $entry.Label -and $command -match '^"[^"]*\\SumatraPDF[^"\\]*\.exe"\s+' -and $command -match ('(?:^|\s)' + [regex]::Escape($entry.Verb) + '(?:\s|$)')) {
        $answer = Read-Host "Eski ve yinelenen $($entry.Key) kaydi kaldirilsin mi? (E/H)"
        if ($answer -eq 'E') {
            Remove-Item -LiteralPath $key -Recurse -Force
        }
    } else {
        Write-Warning "Eski kayit otomatik dogrulanamadi, dokunulmadi: $($entry.Key)"
    }
}

Write-Host ''
Write-Host 'Tamamlandi! PDF dosyasina sag tiklayin.' -ForegroundColor Green
Write-Host 'Windows 11 icin gerekirse: Diger secenekleri goster.'
Write-Host 'Varsayilan yazici: A4, sayfaya sigdir ve ortala.'
Write-Host 'Yazici Sec: kagit ve olcek ayarlarini pencereden kontrol edin.'
Write-Host 'PDF varsayilan uygulamaniz degistirilmedi.'
Write-Host 'NOT: SumatraPDF.exe dosyasini sonradan tasimayin.'
