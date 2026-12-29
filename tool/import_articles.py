"""Copies finished articles from a checkout of the blogs repository into assets/articles."""
import json, pathlib, re, sys
src = pathlib.Path(sys.argv[1]); out = pathlib.Path(__file__).parent.parent / 'assets/articles'
names = {'CloudComputing':'Cloud','ComputerVision':'Computer vision','DeepLearning':'Deep learning','Flutter':'Flutter','MachineLearning':'Machine learning','React':'React','WebDevelopment':'Web'}
out.mkdir(parents=True, exist_ok=True)
for f in out.glob('*'): f.unlink()
index = []
for d, label in names.items():
    for f in sorted((src / f'_{d}').glob('*.md')):
        _, front, body = f.read_text(encoding='utf8').split('---\n', 2)
        body = re.split(r'\n#+ *Made with', body)[0]
        # Pages that depend on pictures, embeds or that are unfinished stay web only.
        if 'Under-Construction' in body or re.search(r'<img|<iframe|<script|!\[|\{%', body): 
            print('skipped', f.name); continue
        slug = re.sub(r'[^a-z0-9]+', '-', f.stem.lower())
        get = lambda k: re.search(rf'^{k}: *"?(.*?)"?$', front, re.M).group(1)
        body = re.sub(r'\]\(/([^)]*)\)', r'](https://vaibhavhariramani.github.io/blogs/\1)', body).strip()
        (out / f'{slug}.md').write_text(body + '\n', encoding='utf8')
        index.append({'id': slug, 'title': get('title'), 'summary': get('excerpt'), 'topic': label, 'minutes': max(1, round(len(body.split()) / 200))})
(out / 'index.json').write_text(json.dumps(index, indent=1, ensure_ascii=False), encoding='utf8')
print(len(index), 'articles')
