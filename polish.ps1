$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"
$encUTF8 = [System.Text.Encoding]::UTF8

foreach ($file in $htmlFiles) {
    if ($file.Name -match "fix" -or $file.Name -match "polish" -or $file.Name -match "recover" -or $file.Name -match "upgrade") { continue }
    $text = [System.IO.File]::ReadAllText($file.FullName, $encUTF8)
    $modified = $false

    # Separation of Nav
    if ($text.Contains('href="writing.html">Writing</a>')) {
        $text = $text.Replace('<li><a href="writing.html">Writing</a></li>', '<li><a href="blogs.html">Essays</a></li>
                <li><a href="book-too-awkward-to-love.html">Books</a></li>')
        $modified = $true
    }

    # Progress Bar container
    if (-not $text.Contains('class="progress-bar"')) {
        $text = $text.Replace('<body>', "<body>`n    <div class=`"progress-container`"><div class=`"progress-bar`" id=`"myBar`"></div></div>")
        $modified = $true
    }

    # OpenGraph tags
    if (-not $text.Contains('og:title')) {
        $title = "Aditya Ghogare | solivagant"
        if ($text -match "<title>(.*?)</title>") { $title = $matches[1] }
        $og = "<meta property=`"og:title`" content=`"$title`">`n    <meta property=`"og:type`" content=`"website`">`n    <meta property=`"og:image`" content=`"https://adityaghogare.com/edited_author_portrait.png`">"
        
        $text = $text.Replace('</head>', "    $og`n</head>")
        $modified = $true
    }

    # Back API & Script
    if (-not $text.Contains('editorial.js')) {
        $btt = "<button id=`"backToTop`" class=`"back-to-top`" title=`"Go to top`">&uarr;</button>`n    <script src=`"editorial.js`"></script>"
        $text = $text.Replace('</body>', "    $btt`n</body>")
        $modified = $true
    }

    if ($modified) {
        [System.IO.File]::WriteAllText($file.FullName, $text, $encUTF8)
    }
}
Write-Output "Applied phase 10 polish site-wide."
