# -*- coding: utf-8 -*-
"""由 story.py 导出 ArkTS 剧情数据，保证文档与代码逐字一致。"""
import os
import story

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
ETS = os.path.join(ROOT, 'entry', 'src', 'main', 'ets')


def q(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"


def arr(items, indent):
    if not items:
        return '[]'
    inner = ', '.join(q(x) for x in items)
    return '[' + inner + ']'


lines = []
lines.append('/*')
lines.append(' * 剧情数据：由 _build/story.py 自动导出，请勿手工修改')
lines.append(' * 共 %d 个节点、%d 个选项、%d 个结局' % (
    len(story.NODES),
    sum(len(n['choices']) for n in story.NODES.values()),
    len(story.ENDINGS)))
lines.append(' */')
lines.append("import { Choice, StoryNode, Ending } from './StoryTypes';")
lines.append('')
lines.append('export const START_NODE: string = %s;' % q('n1_entry'))
lines.append('')
lines.append('export const NODES: StoryNode[] = [')

for nid, n in story.NODES.items():
    lines.append('  {')
    lines.append('    id: %s,' % q(nid))
    lines.append('    night: %d,' % n['night'])
    lines.append('    title: %s,' % q(n['title']))
    lines.append('    place: %s,' % q(n['place']))
    lines.append('    chapter: %s,' % ('true' if n.get('chapter') else 'false'))
    lines.append('    nightEnd: %s,' % ('true' if n.get('night_end') else 'false'))
    lines.append('    lines: [')
    for ln in n['lines']:
        lines.append('      %s,' % q(ln))
    lines.append('    ],')
    lines.append('    choices: [')
    for i, c in enumerate(n['choices']):
        lines.append('      {')
        lines.append('        id: %s,' % q('%s_c%d' % (nid, i + 1)))
        lines.append('        label: %s,' % q(c['label']))
        lines.append('        detail: %s,' % q(c['detail']))
        lines.append('        next: %s,' % q(c['next']))
        lines.append('        effects: %s,' % arr(c['eff'], 8))
        lines.append('        req: %s' % q(c['req'] or ''))
        lines.append('      },')
    lines.append('    ]')
    lines.append('  },')
lines.append('];')
lines.append('')
lines.append('export const ENDINGS: Ending[] = [')
for eid in story.ENDING_ORDER:
    e = story.ENDINGS[eid]
    lines.append('  {')
    lines.append('    id: %s,' % q(eid))
    lines.append('    grade: %s,' % q(e['grade']))
    lines.append('    title: %s,' % q(e['title']))
    lines.append('    subtitle: %s,' % q(e['subtitle']))
    lines.append('    lines: [')
    for ln in e['lines']:
        lines.append('      %s,' % q(ln))
    lines.append('    ],')
    lines.append('    epilogue: %s' % q(e['epilogue']))
    lines.append('  },')
lines.append('];')
lines.append('')
lines.append('export const ENDING_ORDER: string[] = [%s];' % ', '.join(q(x) for x in story.ENDING_ORDER))
lines.append('')
lines.append('export function findNode(id: string): StoryNode | undefined {')
lines.append('  for (const n of NODES) {')
lines.append('    if (n.id === id) {')
lines.append('      return n;')
lines.append('    }')
lines.append('  }')
lines.append('  return undefined;')
lines.append('}')
lines.append('')
lines.append('export function findEnding(id: string): Ending | undefined {')
lines.append('  for (const e of ENDINGS) {')
lines.append('    if (e.id === id) {')
lines.append('      return e;')
lines.append('    }')
lines.append('  }')
lines.append('  return undefined;')
lines.append('}')
lines.append('')

out = os.path.join(ETS, 'model', 'StoryData.ets')
with open(out, 'w', encoding='utf-8') as f:
    f.write('\n'.join(lines))

# ---- 证据名表
ev = []
ev.append('/* 证据键 → 中文名，由 _build/story.py 导出 */')
ev.append('')
ev.append('const TABLE: Map<string, string> = new Map<string, string>([')
for k, v in story.EVIDENCE_NAMES.items():
    ev.append('  [%s, %s],' % (q(k), q(v)))
ev.append(']);')
ev.append('')
ev.append('export function evidenceName(key: string): string {')
ev.append("  const v: string | undefined = TABLE.get(key);")
ev.append("  return v === undefined ? key : v;")
ev.append('}')
ev.append('')
out2 = os.path.join(ETS, 'common', 'EvidenceNames.ets')
with open(out2, 'w', encoding='utf-8') as f:
    f.write('\n'.join(ev))

print('StoryData.ets: %d lines' % len(lines))
print('EvidenceNames.ets: %d evidence keys' % len(story.EVIDENCE_NAMES))
