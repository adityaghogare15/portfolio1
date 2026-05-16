import os
import glob
import re

html_files = glob.glob('d:/portfolio/*.html')

for file in html_files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()

    # 1. Inject Head Script
    head_script = """
    <script>
        if (localStorage.getItem('theme') === 'dark' || (!('theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
            document.documentElement.setAttribute('data-theme', 'dark');
        }
    </script>"""
    if "localStorage.getItem('theme')" not in content:
        content = content.replace('</head>', head_script + '\n</head>')

    # 2. Inject Nav Toggle Button
    toggle_li = """
                <li><button class="theme-toggle" aria-label="Toggle Dark Mode" onclick="toggleTheme()" style="background:none; border:none; cursor:pointer; color:var(--text-primary); font-size: 1.2rem; display:flex; align-items:center;">🌓</button></li>"""
    if 'toggleTheme()' not in content:
        content = re.sub(r'(</ul>)', toggle_li + r'\n            \1', content, count=1)

    # 3. Inject Footer
    footer = """
    <footer class="site-footer" style="padding: 4rem 3rem; text-align: center; border-top: 1px solid var(--bg-secondary); margin-top: 5rem;">
        <p style="font-family: var(--font-body); font-size: 0.9rem; color: var(--text-muted); letter-spacing: 2px;">&copy; 2026 Aditya Ghogare / solivagant</p>
    </footer>"""
    if 'class="site-footer"' not in content:
        content = content.replace('</body>', footer + '\n</body>')

    # 4. Inject Body Script
    body_script = """
    <script>
        function toggleTheme() {
            const root = document.documentElement;
            const newTheme = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-theme', newTheme);
            localStorage.setItem('theme', newTheme);
        }
    </script>"""
    if 'function toggleTheme()' not in content:
        content = content.replace('</body>', body_script + '\n</body>')

    with open(file, 'w', encoding='utf-8') as f:
        f.write(content)
print(f"Processed {len(html_files)} HTML files for global injections.")
