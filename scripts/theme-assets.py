#!/usr/bin/env python3
"""Back up and restore only the user-level WhiteSur asset paths we manage."""
import json
import os
from pathlib import Path
import shutil
import sys

home = Path.home()
state = Path(os.environ.get('XDG_STATE_HOME', home / '.local/state')) / 'fedora-to-mac-design/theme-assets'
manifest = state / 'manifest.json'
targets = [
    home / '.local/share/themes/WhiteSur-Dark',
    home / '.config/gtk-4.0/gtk.gresource',
    home / '.config/gtk-4.0/whitesur-resources',
    home / '.local/share/icons/WhiteSur',
    home / '.local/share/icons/WhiteSur-dark',
    home / '.local/share/icons/WhiteSur-light',
    home / '.local/share/icons/WhiteSur-cursors',
]

def snapshot():
    if manifest.exists():
        print(f'El respaldo de temas ya existe: {manifest}')
        return
    state.mkdir(parents=True, exist_ok=True)
    entries = []
    for index, target in enumerate(targets):
        item = {'path': str(target), 'present': target.exists()}
        if item['present']:
            destination = state / f'item-{index}'
            if target.is_dir():
                shutil.copytree(target, destination, symlinks=True)
            else:
                shutil.copy2(target, destination, follow_symlinks=False)
            item['backup'] = str(destination)
        entries.append(item)
    manifest.write_text(json.dumps(entries, indent=2), encoding='utf-8')

def restore():
    if not manifest.exists():
        print('No hay respaldo previo de los temas descargados.')
        return
    entries = json.loads(manifest.read_text(encoding='utf-8'))
    for item in entries:
        target = Path(item['path'])
        if target.is_dir() and not target.is_symlink():
            shutil.rmtree(target)
        else:
            target.unlink(missing_ok=True)
        if item['present']:
            source = Path(item['backup'])
            target.parent.mkdir(parents=True, exist_ok=True)
            if source.is_dir():
                shutil.copytree(source, target, symlinks=True)
            else:
                shutil.copy2(source, target, follow_symlinks=False)
    print('Se restauraron los archivos de tema que existían antes de la instalación.')

if len(sys.argv) != 2 or sys.argv[1] not in {'snapshot', 'restore'}:
    raise SystemExit('Uso: theme-assets.py snapshot|restore')
snapshot() if sys.argv[1] == 'snapshot' else restore()
