#!/usr/bin/env python3

import re, sys
from pathlib import Path

PHRASES = [
  'delve',
  'load-bearing',
  'in service of',
  'quietly',
  "here's the thing",
  "here's the kicker",
  'let that sink in',
  'under the hood',
  'worth knowing',
  'the argument for',
  'it turns out',
  'needless to say',
  'at the end of the day',
  'best of both worlds',
  'peace of mind',
]

PERSONIFIED = re.compile(
  r'\b(wants?|knows?|refuses?|insists?|happily|loves?|hates?|has never heard|had opinions|complains?)\b',
  re.IGNORECASE,
)

def strip(text):
  text = re.sub(r'\A---\n.*?\n---\n', '', text, flags=re.DOTALL)
  return re.sub(r'```.*?```', '', text, flags=re.DOTALL)

def sentences(paragraph):
  return [s for s in re.split(r'(?<=[.!?])\s+', paragraph) if s]

if __name__ == '__main__':
  path = Path(sys.argv[1])
  text = path.read_text()
  prose = strip(text)

  paragraphs = [
    ' '.join(p.split())
    for p in re.split(r'\n\s*\n', prose)
    if p.strip() and not p.lstrip().startswith('#')
  ]

  print(f'words: {len(prose.split())}')
  print(f'headings: {len(re.findall(r"^#+ ", prose, flags=re.MULTILINE))}')

  for p in paragraphs:
    count = len(p.split())
    if count > 65:
      print(f'long paragraph ({count} words): {p[:60]}...')

  fenced = False
  for number, line in enumerate(text.splitlines(), 1):
    if line.startswith('```'):
      fenced = not fenced
      continue
    if fenced:
      continue
    if len(line) > 80 and '](' not in line:
      print(f'{number}: line over 80 columns')
    if line.count('`') % 2:
      print(f'{number}: code span broken across lines')

  print(f'em dashes: {prose.count(chr(8212))}')
  print(f'semicolons: {prose.count(";")}')

  for phrase in PHRASES:
    for match in re.finditer(re.escape(phrase), prose, flags=re.IGNORECASE):
      print(f'phrase: {phrase}')

  all_sentences = [s for p in paragraphs for s in sentences(p)]

  for s in all_sentences:
    if PERSONIFIED.search(s) and not re.match(r"(I|We|My)\b", s):
      print(f'check for a personified tool: {s[:80]}')
    if s.endswith('?'):
      print(f'question: {s[:80]}')
    if re.match(r"^(\w+ ){0,2}\w+: [a-z]", s):
      print(f'short opener before a colon: {s[:80]}')
    if len(s.split()) <= 4:
      print(f'very short sentence: {s}')

  openers = sum(1 for s in all_sentences if re.match(r'(It|This|That|Those)\b', s))
  print(f'sentences: {len(all_sentences)}, opening with It/This/That/Those: {openers}')
