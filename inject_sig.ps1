$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"
$encUTF8 = [System.Text.Encoding]::UTF8

foreach ($file in $htmlFiles) {
    if ($file.Name -match "fix" -or $file.Name -match "polish" -or $file.Name -match "recover" -or $file.Name -match "upgrade" -or $file.Name -match "revert" -or $file.Name -match "sig") { continue }
    $text = [System.IO.File]::ReadAllText($file.FullName, $encUTF8)
    
    if ($text.Contains('</article>') -and -not $text.Contains('author-signature')) {
        $sig = "`n            <div class=`"author-signature fade-in`">solivagant</div>`n        "
        $text = $text.Replace('</article>', "$sig</article>")
        [System.IO.File]::WriteAllText($file.FullName, $text, $encUTF8)
    }
}
Write-Output "Injected signatures."
