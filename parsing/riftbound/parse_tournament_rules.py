import json
import re
from pathlib import Path

filename = 'tournament-rules.txt'
with open(filename, 'r', encoding='utf8') as f:
    data = f.read()

pattern = r'^(\d+(?:\.(?:\d+)?\.?(?:\w+)?){0,5}) (.+)$'
matches = re.findall(pattern, data, flags=re.MULTILINE)
rules = []

for match in matches:
    number = match[0]
    text = match[1]
    print(f'{number}: {text}\n')
    rules.append({
        'number': number,
        'text': text.replace('”', '"')
    })

output = Path('../../lib/assets/tournament_rules.json')
output.write_text(json.dumps(rules, ensure_ascii=False), encoding='utf8')
