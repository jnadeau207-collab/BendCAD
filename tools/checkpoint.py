import datetime
import json
import re
import subprocess
import sys

ident, evidence = sys.argv[1:3]
p = 'docs/checkpoints/state.json'
s = open(p, encoding='utf-8', newline='').read()
i = s.index(f'"id": "{ident}"')
j = s.index('\n', i)
row = s[i:j]
new = re.sub(r'"status": "[^"]*"', '"status": "done"', row, count=1)
new = re.sub(r'"evidence": (null|"(?:[^"\\]|\\.)*")', lambda m: '"evidence": ' + json.dumps(evidence), new, count=1)
s = s[:i] + new + s[j:]
rows = json.loads(s)['checkpoints']
left = [r['id'] for r in rows if r['status'] == 'pending' and r['id'] > ident] or [ident]
s = re.sub(r'"active_checkpoint": "[^"]*"', f'"active_checkpoint": "{left[0]}"', s)
s = re.sub(r'"active_phase": "[^"]*"', f'"active_phase": "Phase {left[0][3]}"', s)
s = re.sub(r'"updated_at": "[^"]*"', f'"updated_at": "{datetime.datetime.now().astimezone().isoformat(timespec="seconds")}"', s)
s = re.sub(r'"latest_measured_binary": "[^"]*"', '"latest_measured_binary": "/home/jesse/bc/bendcad-r177"', s)
json.loads(s)
open(p, 'w', encoding='utf-8', newline='').write(s)
r = open('ROADMAP.md', encoding='utf-8', newline='').read()
a = f'- [ ] **`{ident}`'
assert a in r
open('ROADMAP.md', 'w', encoding='utf-8', newline='').write(r.replace(a, f'- [x] **`{ident}`'))
