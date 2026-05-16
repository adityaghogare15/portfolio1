$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"
$encANSI = [System.Text.Encoding]::GetEncoding(1252)
$encUTF8 = [System.Text.Encoding]::UTF8

foreach ($file in $htmlFiles) {
    # Read the text assuming it is currently UTF8 with mojibake
    $text = [System.IO.File]::ReadAllText($file.FullName, $encUTF8)
    
    # By getting the bytes in ANSI, we perfectly recover the original UTF8 byte structure
    $recoveredBytes = $encANSI.GetBytes($text)
    
    # Decode real UTF8 string
    $fixedText = $encUTF8.GetString($recoveredBytes)
    
    # Write back
    [System.IO.File]::WriteAllText($file.FullName, $fixedText, $encUTF8)
}

Write-Output "Fixed site-wide encoding damage."
