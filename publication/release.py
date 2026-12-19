"""Read-only release checks. Never regenerate or refresh the approved manifest."""
from pathlib import Path
import hashlib
import json
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = 'publication/release.json'
SITE = {'index.html','slides.pdf','report.pdf','rna.html','genes.html','.nojekyll'}


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def verify(root, files, visible):
    require(set(visible) == set(files) | {MANIFEST}, 'Unexpected or missing repository file')
    require({p.name for p in (root/'site').iterdir()} == SITE, 'Unexpected Pages contents')
    for name, expected in files.items():
        path = root/name
        require(path.resolve() == path and path.is_relative_to(root) and path.is_file(), name)
        require(path.stat().st_nlink == 1, 'Linked file ' + name)
        require(hashlib.sha256(path.read_bytes()).hexdigest() == expected, 'Changed file ' + name)
        if name.endswith('.md'):
            for link in re.findall(r'\]\(([^)]+)\)', path.read_text('utf8')):
                if link.startswith('https://'):
                    continue
                target = (path.parent/link.split('#')[0]).resolve()
                require(target.is_relative_to(root) and target.exists(), 'Broken link '+link)
    deck = (root/'site/index.html').read_text('utf8')
    require(deck.count('<section ')==42 and 'Copyright (C) 2011-2024' in deck, 'Deck or licence')
    for demo in ('rna','genes'):
        body = (root/'site'/f'{demo}.html').read_text('utf8')
        require('Synthetic example' in body and 'Private analysis' not in body, demo)


def main():
    manifest = ROOT/MANIFEST
    require(manifest.resolve()==manifest and manifest.stat().st_nlink==1,'Linked manifest')
    files = json.loads(manifest.read_text('utf8'))
    names = subprocess.check_output(['git','ls-files','--cached','--others','--exclude-standard','-z'],
                                    cwd=ROOT).decode().strip('\0').split('\0')
    verify(ROOT, files, names)
    print(f'Passed inventory of {len(names)} paths and {len(SITE)} Pages files.')


if __name__=='__main__':
    main()
