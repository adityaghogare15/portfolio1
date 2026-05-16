import os
import sys
import subprocess

# Ensure docx is installed
try:
    import docx
except ImportError:
    print("Installing python-docx...")
    subprocess.check_call([sys.executable, "-m", "pip", "install", "python-docx"])
    import docx

base_dir = r"d:\portfolio"
blogs_dir = os.path.join(base_dir, "writing", "blogs")

template = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{title} | Aditya Ghogare</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=EB+Garamond:ital,wght@0,400;0,500;0,600;1,400;1,500&family=Playfair+Display:ital,wght@0,400;0,500;0,600;1,400;1,500&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header class="site-header dark-mode-nav">
        <a href="index.html" class="logo">Aditya Ghogare</a>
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
                <span class="blog-meta">Blogs</span>
                <h1 style="font-size: 3.5rem; letter-spacing: -1px; margin-bottom: 2rem;">{title}</h1>
            </header>
            <div class="article-content">
                {content}
            </div>
        </article>
    </main>
</body>
</html>"""

blogs_list_template = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blogs | Aditya Ghogare</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=EB+Garamond:ital,wght@0,400;0,500;0,600;1,400;1,500&family=Playfair+Display:ital,wght@0,400;0,500;0,600;1,400;1,500&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header class="site-header dark-mode-nav">
        <a href="index.html" class="logo">Aditya Ghogare</a>
        <nav class="site-nav">
            <ul>
                <li><a href="writing.html">Writing</a></li>
                <li><a href="about.html">About</a></li>
                <li><a href="contact.html">Contact</a></li>
            </ul>
        </nav>
    </header>
    <main class="page-container">
        <h1 class="page-title">Essays & Reflections</h1>
        <div class="blog-list">
            {cards}
        </div>
    </main>
</body>
</html>"""

card_template = """
            <a href="{url}" class="blog-card">
                <span class="blog-meta">Blogs</span>
                <h2>{title}</h2>
                <p>{excerpt}</p>
            </a>"""

cards_html = ""
generated_count = 0

if os.path.exists(blogs_dir):
    for filename in os.listdir(blogs_dir):
        if filename.endswith(".docx"):
            title = filename.replace(".docx", "")
            doc_path = os.path.join(blogs_dir, filename)
            doc = docx.Document(doc_path)
            
            content_html = ""
            excerpt = ""
            for p in doc.paragraphs:
                text = p.text.strip()
                if text:
                    content_html += f"<p>{text}</p>\n                "
                    if not excerpt and len(text) > 20:
                        excerpt = text[:180] + "..." if len(text) > 180 else text

            # Create safe URL
            safe_url = title.replace(" ", "-").replace(",", "").replace("?", "").replace("!", "").lower() + ".html"
            
            # Save individual article page
            post_html = template.format(title=title, content=content_html)
            with open(os.path.join(base_dir, safe_url), "w", encoding="utf-8") as f:
                f.write(post_html)
                
            # Add to blog list cards
            cards_html += card_template.format(url=safe_url, title=title, excerpt=excerpt)
            generated_count += 1

# Overwrite the blogs.html to include all dynamic cards
if generated_count > 0:
    with open(os.path.join(base_dir, "blogs.html"), "w", encoding="utf-8") as f:
        f.write(blogs_list_template.format(cards=cards_html))
    print(f"Successfully integrated {generated_count} articles from {blogs_dir}!")
else:
    print(f"No .docx files found in {blogs_dir}.")
