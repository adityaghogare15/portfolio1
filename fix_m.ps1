$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"

foreach ($file in $htmlFiles) {
    if ($file.Name -match "fix") { continue }
    $content = Get-Content $file.FullName -Encoding UTF8 -Raw

    $content = $content.Replace("â€™", "’")
    $content = $content.Replace("â€¦", "…")
    $content = $content.Replace("â€œ", "“")
    $content = $content.Replace("â€", "”")
    $content = $content.Replace("â€”", "—")
    $content = $content.Replace("ðŸŒ“", "🌓")
    $content = $content.Replace("â€˜", "‘")

    Set-Content -Path $file.FullName -Value $content -NoNewline -Encoding UTF8
}

Write-Output "Fixed Mojibake in $($htmlFiles.Count) files."
