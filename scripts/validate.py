#!/usr/bin/env python3
from pathlib import Path
import re, sys
root=Path(__file__).resolve().parents[1]
errors=[]
for d in (root/'skills').iterdir():
    if not d.is_dir(): continue
    skill=d/'SKILL.md'
    if not skill.is_file(): errors.append(f'{d.name}: missing SKILL.md'); continue
    s=skill.read_text(encoding='utf-8')
    if not s.startswith('---\n') or s.count('---')<2: errors.append(f'{d.name}: invalid YAML frontmatter delimiters')
    for target in re.findall(r'\[[^]]+\]\(([^)]+)\)',s):
        if '://' not in target and not target.startswith('#') and not (d/target).exists(): errors.append(f'{d.name}: broken link {target}')
if errors:
    print('VALIDATION FAILED'); print('\n'.join(errors)); sys.exit(1)
print('VALIDATION PASSED')
print(f'Skills discovered: {sum(1 for d in (root/"skills").iterdir() if d.is_dir() and (d/"SKILL.md").exists())}')
