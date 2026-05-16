import os
import glob

html_files = glob.glob('d:/portfolio/*.html')
fixed_files = 0
fallback_files = 0

for file in html_files:
    with open(file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Try the mathematically perfect reversal of the double-encoding
    try:
        fixed_content = content.encode('cp1252').decode('utf-8')
        with open(file, 'w', encoding='utf-8') as f:
            f.write(fixed_content)
        fixed_files += 1
    except Exception as e:
        # Fallback to manual dictionary replacement for anything cleanly matched
        replacements = {
            'â€™': '’',
            'â€œ': '“',
            'â€': '”',
            'â€”': '—',
            'ðŸŒ“': '🌓',
            'â€¦': '…',
            'â€˜': '‘'
        }
        fixed_content = content
        for bad, good in replacements.items():
            fixed_content = fixed_content.replace(bad, good)
        
        with open(file, 'w', encoding='utf-8') as f:
            f.write(fixed_content)
        fallback_files += 1

print(f"Perfectly reversed {fixed_files} files.")
print(f"Fallback replaced {fallback_files} files.")
