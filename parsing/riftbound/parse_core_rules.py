import json
import re
from pathlib import Path

filename = 'core-rules.txt'
with open(filename, 'r', encoding='utf8') as f:
    data = f.read()

pattern = r'^(\d{3,}(?:\.(?:\d+)?\.?(?:\w+)?){0,5}) (.+?)(?=^\d{3,}(?:\.(?:\d+)?\.?(?:\w+)?){0,5} |\Z)'
matches = re.findall(pattern, data, flags=re.DOTALL | re.MULTILINE)
rules = []

for match in matches:
    number = match[0]
    text = match[1]
    print(f'{number}: {text}')
    rules.append({
        'number': number,
        'text': text.replace('”', '"').rstrip()
    })

output = Path('../../lib/assets/core_rules.json')
output.write_text(json.dumps(rules, ensure_ascii=False), encoding='utf8')