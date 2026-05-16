$ErrorActionPreference = "Stop"

$baseDir = "d:\portfolio"

$template = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{0} | Aditya Ghogare</title>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600&family=Courier+Prime&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header class="site-header">
        <a href="index.html" class="logo">solivagant</a>
        <nav class="site-nav">
            <ul>
                <li><a href="writing.html">Writing</a></li>
                <li><a href="about.html">About</a></li>
                <li><a href="contact.html">Contact</a></li>
            </ul>
        </nav>
    </header>
    <main class="page-container">
        <article>
            <header class="article-header">
                <span class="blog-meta">{2}</span>
                <h1>{0}</h1>
            </header>
            <div class="article-content">
                {1}
            </div>
        </article>
    </main>
</body>
</html>
"@

$listTemplate = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{0} | Aditya Ghogare</title>
    <link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@400;500;600&family=Courier+Prime&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header class="site-header">
        <a href="index.html" class="logo">solivagant</a>
        <nav class="site-nav">
            <ul>
                <li><a href="writing.html">Writing</a></li>
                <li><a href="about.html">About</a></li>
                <li><a href="contact.html">Contact</a></li>
            </ul>
        </nav>
    </header>
    <main class="page-container">
        <h1 class="page-title">{0}</h1>
        <div class="blog-list">
            {1}
        </div>
    </main>
</body>
</html>
"@

$cardTemplate = @"
            <a href="{0}" class="blog-card">
                <span class="blog-meta">{3}</span>
                <h2>{1}</h2>
                <p>{2}</p>
            </a>
"@

function Get-DocxText {
    param([string]$path)
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $tempDir = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $tempDir | Out-Null
    
    try {
        [System.IO.Compression.ZipFile]::ExtractToDirectory($path, $tempDir)
        $docXml = Join-Path $tempDir "word\document.xml"
        if (Test-Path $docXml) {
            $xml = [xml](Get-Content $docXml -Raw)
            $ns = new-object Xml.XmlNamespaceManager $xml.NameTable
            $ns.AddNamespace("w", "http://schemas.openxmlformats.org/wordprocessingml/2006/main")
            
            $paragraphs = $xml.SelectNodes("//w:p", $ns)
            $textOutput = @()
            foreach ($p in $paragraphs) {
                $texts = $p.SelectNodes(".//w:t", $ns)
                $pText = ""
                if ($texts) {
                    foreach ($t in $texts) { $pText += $t.InnerText }
                }
                $pText = $pText.Trim()
                if ($pText) { $textOutput += $pText }
            }
            return $textOutput
        }
    } finally {
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    return @()
}

function Get-TxtText {
    param([string]$path)
    $content = Get-Content $path -Raw
    $paragraphs = $content -split "`r?`n`r?`n"
    $textOutput = @()
    foreach ($p in $paragraphs) {
        $pClean = $p.Trim()
        if ($pClean) { $textOutput += $pClean }
    }
    return $textOutput
}

function Process-Directory {
    param([string]$categoryDir, [string]$categoryName, [string]$outputHtmlName, [string]$pageTitle)
    
    $cardsHtml = ""
    $generatedCount = 0

    if (Test-Path $categoryDir) {
        $files = Get-ChildItem -Path $categoryDir -Include *.docx, *.txt -Recurse
        foreach ($file in $files) {
            $title = $file.BaseName
            if ($file.Extension -eq ".docx") {
                $paragraphs = Get-DocxText -path $file.FullName
            } elseif ($file.Extension -eq ".txt") {
                $paragraphs = Get-TxtText -path $file.FullName
            }
            
            $contentHtml = ""
            $excerpt = ""
            
            foreach ($p in $paragraphs) {
                $contentHtml += "<p>$p</p>`n                "
                if (-not $excerpt -and $p.Length -gt 20) {
                    if ($p.Length -gt 180) { $excerpt = $p.Substring(0, 180) + "..." }
                    else { $excerpt = $p }
                }
            }
            
            $safeUrl = $title -replace " ", "-" -replace ",", "" -replace "\?", "" -replace "!", ""
            $safeUrl = $safeUrl.ToLower() + ".html"
            
            $postHtml = $template -f $title, $contentHtml, $categoryName
            Set-Content -Path (Join-Path $baseDir $safeUrl) -Value $postHtml -Encoding UTF8
            
            $cardsHtml += $cardTemplate -f $safeUrl, $title, $excerpt, $categoryName
            $generatedCount++
        }
    }

    if ($generatedCount -gt 0) {
        $finalList = $listTemplate -f $pageTitle, $cardsHtml
        Set-Content -Path (Join-Path $baseDir $outputHtmlName) -Value $finalList -Encoding UTF8
        Write-Host "Successfully integrated $generatedCount items from $categoryDir into $outputHtmlName!"
    } else {
        Write-Host "No parsable files found in $categoryDir."
    }
}

Write-Host "Starting build process..."
# Process Blogs
Process-Directory -categoryDir (Join-Path $baseDir "writing\blogs") -categoryName "Blogs" -outputHtmlName "blogs.html" -pageTitle "Essays & Reflections"
# Process Books (Disabled for manual multi-chapter novel structure)
# Process-Directory -categoryDir (Join-Path $baseDir "writing\book") -categoryName "Books" -outputHtmlName "books.html" -pageTitle "Books & Novels"
Write-Host "Build finished!"
