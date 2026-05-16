$htmlFiles = Get-ChildItem -Path "d:\portfolio" -Filter "*.html"

foreach ($file in $htmlFiles) {
    if ($file.Name -eq "upgrade.html") { continue }
    $content = Get-Content $file.FullName -Raw

    # 1. Inject Head Script
    $headScript = @'
    <script>
        if (localStorage.getItem('theme') === 'dark' || (!('theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            document.documentElement.setAttribute('data-theme', 'dark');
        }
    </script>
</head>
'@
    
    if (-not $content.Contains("localStorage.getItem('theme')")) {
        $content = $content.Replace("</head>", $headScript)
    }

    # 2. Inject Nav Toggle Button
    $toggleLi = @'
                <li><button class="theme-toggle" aria-label="Toggle Dark Mode" onclick="toggleTheme()" style="background:none; border:none; cursor:pointer; color:var(--text-primary); font-size: 1.2rem; display:flex; align-items:center;">🌓</button></li>
            </ul>
'@
    
    if (-not $content.Contains("toggleTheme()")) {
        $content = $content.Replace("</ul>", $toggleLi)
    }

    # 3. Inject Footer (and Body Script)
    $footerAndScript = @'
    <footer class="site-footer" style="padding: 4rem 3rem; text-align: center; border-top: 1px solid var(--bg-secondary); margin-top: 5rem;">
        <p style="font-family: var(--font-body); font-size: 0.9rem; color: var(--text-muted); letter-spacing: 2px;">&copy; 2026 Aditya Ghogare / solivagant</p>
    </footer>
    <script>
        function toggleTheme() {
            const root = document.documentElement;
            const newTheme = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-theme', newTheme);
            localStorage.setItem('theme', newTheme);
        }
    </script>
</body>
'@
    
    if (-not $content.Contains('class="site-footer"')) {
        $content = $content.Replace("</body>", $footerAndScript)
    }

    Set-Content -Path $file.FullName -Value $content -Encoding UTF8
}

Write-Output "Processed $($htmlFiles.Count) HTML files for global injections."
