$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"
$encUTF8 = [System.Text.Encoding]::UTF8

$replace = '<li><a href="writing.html">Writing</a></li>'
$regex = '<li><a href="blogs\.html">Essays</a></li>\s*<li><a href="book-too-awkward-to-love\.html">Books</a></li>'

$count = 0
foreach ($file in $htmlFiles) {
    if ($file.Name -match "fix" -or $file.Name -match "polish" -or $file.Name -match "recover" -or $file.Name -match "upgrade" -or $file.Name -match "revert") { continue }
    
    $text = [System.IO.File]::ReadAllText($file.FullName, $encUTF8)
    
    if ($text -match $regex) {
        $text = [regex]::Replace($text, $regex, $replace)
        [System.IO.File]::WriteAllText($file.FullName, $text, $encUTF8)
        $count++
    }
}
Write-Output "Reverted navigation in $count files."
