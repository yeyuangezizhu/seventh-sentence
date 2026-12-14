# -*- coding: utf-8 -*-
"""生成说明书插图与桌面图标：架构图 / 分支图 / 界面设计稿 / 应用图标"""
import os
import sys
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Rectangle, Circle
from matplotlib import font_manager as fm
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
FIG = os.path.join(HERE, 'fig')
os.makedirs(FIG, exist_ok=True)
sys.path.insert(0, HERE)
import story

# 中文字体
FONT = 'Microsoft YaHei'
plt.rcParams['font.sans-serif'] = [FONT]
plt.rcParams['axes.unicode_minus'] = False

INK = '#1B2429'
GREY = '#5C6B72'
LINE = '#C9D1D6'
ACC = '#B08A46'
BG = '#FBFAF7'


def box(ax, x, y, w, h, text, sub='', fc='#FFFFFF', ec=LINE, fs=11, subfs=8.4, lw=1.0):
    p = FancyBboxPatch((x, y), w, h, boxstyle='round,pad=0.02,rounding_size=0.08',
                       linewidth=lw, edgecolor=ec, facecolor=fc)
    ax.add_patch(p)
    if sub:
        ax.text(x + w / 2, y + h / 2 + 0.055, text, ha='center', va='center',
                fontsize=fs, color=INK, weight='bold')
        ax.text(x + w / 2, y + h / 2 - 0.10, sub, ha='center', va='center',
                fontsize=subfs, color=GREY)
    else:
        ax.text(x + w / 2, y + h / 2, text, ha='center', va='center',
                fontsize=fs, color=INK)


def arrow(ax, x1, y1, x2, y2, color=GREY, style='-|>', lw=1.0, ls='-'):
    a = FancyArrowPatch((x1, y1), (x2, y2), arrowstyle=style, mutation_scale=10,
                        linewidth=lw, color=color, linestyle=ls)
    ax.add_patch(a)


# ---------------- 图 1：系统架构
def fig_arch():
    fig, ax = plt.subplots(figsize=(9.4, 6.8), dpi=200)
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 7.7)
    ax.axis('off')
    fig.patch.set_facecolor(BG)
    ax.set_facecolor(BG)

    ax.text(5, 7.62, '《第七句》系统整体架构', ha='center', va='top',
            fontsize=15, color=INK, weight='bold')
    ax.text(5, 7.24, '四层结构：表现层只画界面，业务层只管状态，数据层只存事实',
            ha='center', va='top', fontsize=8.6, color=GREY)

    layers = [
        (5.55, '表现层\nArkUI 页面', 4),
        (4.15, '组件层\n可复用交互', 3),
        (2.75, '服务层\n纯逻辑', 3),
        (1.30, '数据层\n状态与持久化', 3),
    ]
    names = [
        [('Index', '首页/四入口'), ('GamePage', '叙事与决策'), ('ArchivePage', '档案室'), ('GalleryPage', '结局图鉴')],
        [('TypewriterText', '逐字显现'), ('ChoiceCard', '选项卡/锁定'), ('StatusBar', '可信度')],
        [('StoryEngine', '跳转/结局判定'), ('EffectResolver', '效果与条件'), ('SaveService', '伪原子存档')],
        [('StoryData.ets', '29 节点/79 选项'), ('GameState.ets', '可序列化状态'), ('Preferences', 'store 五个键')],
    ]
    fcs = ['#FFFFFF', '#FFFFFF', '#FDF9EF', '#FFFFFF']
    for li, (y, tag, n) in enumerate(layers):
        ax.add_patch(Rectangle((0.9, y), 8.6, 1.12, facecolor='none', edgecolor=LINE,
                               linewidth=0.9, linestyle=(0, (4, 3))))
        ax.text(0.72, y + 0.56, tag, ha='right', va='center', fontsize=8.6,
                color=GREY, linespacing=1.5)
        w = 1.85 if n == 4 else 2.55
        gap = (8.2 - w * n) / (n + 1)
        for i, (nm, sb) in enumerate(names[li]):
            x = 1.08 + gap * (i + 1) + w * i
            box(ax, x, y + 0.16, w, 0.80, nm, sb, fc=fcs[li], fs=9.6, subfs=7.6)

    for y in (4.15 + 1.12, 2.75 + 1.12, 1.30 + 1.12):
        arrow(ax, 5.2, y + 0.12, 5.2, y - 0.02, color=ACC)

    ax.text(5, 0.72, '调用方向自上而下；反向只有一条——状态变化经 @State 回推界面',
            ha='center', va='center', fontsize=8.4, color=GREY)
    fig.savefig(os.path.join(FIG, 'fig1_arch.png'), dpi=200, bbox_inches='tight',
                facecolor=BG)
    plt.close(fig)


# ---------------- 图 2：分支结构
def fig_branch():
    counts = {}
    for n in story.NODES.values():
        counts.setdefault(n['night'], [0, 0])
        counts[n['night']][0] += 1
        counts[n['night']][1] += len(n['choices'])

    fig, ax = plt.subplots(figsize=(9.6, 7.2), dpi=200)
    ax.set_xlim(0, 10)
    ax.set_ylim(0, 8.0)
    ax.axis('off')
    fig.patch.set_facecolor(BG)
    ax.set_facecolor(BG)

    ax.text(5, 7.78, '七场作证的分支结构与结局收敛', ha='center', va='top',
            fontsize=15, color=INK, weight='bold')
    ax.text(5, 7.42, '每场 2～3 个切入口，场末两条出口；第七句按条件收敛到六个结局',
            ha='center', va='top', fontsize=8.6, color=GREY)

    unit_names = ['第一句 · 笔录室', '第二句 · 车间', '第三句 · 唐家', '第四句 · 医院',
                  '第五句 · 临水', '第六句 · 预审', '第七句 · 法庭']
    top = 6.85
    step = 0.86
    xs = 0.55
    for i in range(7):
        y = top - step * i
        c = counts.get(i + 1, [0, 0])
        fc = '#FDF3DC' if i == 6 else '#FFFFFF'
        box(ax, xs, y - 0.30, 2.05, 0.62, unit_names[i],
            '%d 节点 / %d 选项' % (c[0], c[1]), fc=fc, fs=8.8, subfs=7.4)
        if i < 6:
            arrow(ax, xs + 1.02, y - 0.32, xs + 1.02, y - step + 0.34, color=ACC, lw=0.9)

    # 中间判定脊
    ax.add_patch(FancyBboxPatch((3.9, 1.05), 1.55, 2.9,
                                boxstyle='round,pad=0.02,rounding_size=0.10',
                                facecolor='#F4F1E8', edgecolor=ACC, linewidth=1.1))
    ax.text(4.68, 3.72, '出口判定', ha='center', va='center', fontsize=9.4,
            color=INK, weight='bold')
    ax.text(4.68, 2.95, 'decideEnding()', ha='center', va='center', fontsize=8.2, color=GREY)
    ax.text(4.68, 2.45, '先尊重所选\n不成立则按\n固定顺序回退', ha='center', va='center',
            fontsize=7.8, color=GREY, linespacing=1.7)
    ax.text(4.68, 1.45, '可信度 ≤ 0\n直接判失语', ha='center', va='center',
            fontsize=7.6, color='#A9614F', linespacing=1.7)

    arrow(ax, 2.62, 1.06, 3.88, 2.10, color=ACC, lw=1.1)

    # 右侧结局扇
    grades = {'e1': 'S', 'e2': 'S', 'e3': 'A', 'e4': 'B', 'e5': 'C', 'e6': 'C'}
    ey = [6.35, 5.55, 4.75, 3.95, 3.15, 2.25]
    for i, eid in enumerate(story.ENDING_ORDER):
        e = story.ENDINGS[eid]
        y = ey[i]
        fc = '#FDF3DC' if grades[eid] == 'S' else '#FFFFFF'
        box(ax, 6.45, y - 0.26, 2.95, 0.56, e['title'],
            '%s 级 · %s' % (grades[eid], '失败结局' if eid == 'e6' else e['subtitle'].split('· ')[-1]),
            fc=fc, fs=9.0, subfs=7.2)
        arrow(ax, 5.50, 2.55, 6.42, y, color='#9AA7AD', lw=0.7, style='-|>')

    ax.text(0.55, 0.42, '说明：结局 e1（一字不差）需可信度 ≥ 45；e2（手语有方言）需持有「改口的半秒」或「三十年前的手势」任一证据。',
            ha='left', va='center', fontsize=7.6, color=GREY)
    fig.savefig(os.path.join(FIG, 'fig2_branch.png'), dpi=200, bbox_inches='tight', facecolor=BG)
    plt.close(fig)


# ---------------- 图 3：界面设计稿
def phone(ax, x0, title, sub, lines, choices, ending=False):
    w, h = 2.70, 5.35
    ax.add_patch(FancyBboxPatch((x0, 0.75), w, h, boxstyle='round,pad=0.02,rounding_size=0.22',
                                facecolor='#121A1E', edgecolor='#2E3C42', linewidth=1.2))
    ax.text(x0 + w / 2, 5.78, title, ha='center', va='center', fontsize=10.5,
            color='#EDE8DE', weight='bold')
    ax.text(x0 + w / 2, 5.52, sub, ha='center', va='center', fontsize=6.8, color='#8C9AA0')

    # 状态栏
    ax.add_patch(Rectangle((x0 + 0.10, 5.22), w - 0.20, 0.20, facecolor='#111A1E', edgecolor='none'))
    ax.text(x0 + 0.16, 5.32, '第 五 句', ha='left', va='center', fontsize=6.0, color='#8C9AA0')
    ax.text(x0 + w - 0.16, 5.32, '可信度 68', ha='right', va='center', fontsize=6.0, color='#E8C87A')

    # 正文（设计稿：以灰条示意段落，按段落长度铺满文本区）
    yy = 5.02
    widths = [2.34, 1.92, 1.30, 2.10, 2.34, 1.05, 1.86, 2.20, 1.44]
    wi = 0
    while yy > 3.26:
        ax.add_patch(Rectangle((x0 + 0.18, yy), widths[wi % len(widths)], 0.055,
                               facecolor='#C9CFD2', edgecolor='none', alpha=0.55))
        wi += 1
        yy -= 0.125
        if wi % 3 == 0:
            yy -= 0.09

    # 选项
    cy = 3.00
    for i, (lab, det) in enumerate(choices):
        ax.add_patch(FancyBboxPatch((x0 + 0.14, cy - 0.30), w - 0.28, 0.50,
                                    boxstyle='round,pad=0.02,rounding_size=0.06',
                                    facecolor='#1E2A2F', edgecolor='#31424A', linewidth=0.8))
        ax.text(x0 + 0.24, cy + 0.06, lab, ha='left', va='center', fontsize=6.6, color='#EDE8DE')
        ax.text(x0 + 0.24, cy - 0.16, det, ha='left', va='center', fontsize=5.6, color='#7E8C93')
        cy -= 0.62

    ax.text(x0 + w / 2, 0.42, 'ArkUI 设计稿 · 1:1 像素还原', ha='center', va='center',
            fontsize=6.2, color=GREY)


def fig_ui():
    fig, ax = plt.subplots(figsize=(8.6, 6.4), dpi=200)
    ax.set_xlim(0, 8.6)
    ax.set_ylim(0, 6.6)
    ax.axis('off')
    fig.patch.set_facecolor('#EFEBE2')
    ax.set_facecolor('#EFEBE2')

    # 左：首页
    x0 = 0.9
    ax.add_patch(FancyBboxPatch((x0, 0.75), 2.70, 5.35, boxstyle='round,pad=0.02,rounding_size=0.22',
                                facecolor='#0E1214', edgecolor='#2E3C42', linewidth=1.2))
    ax.text(x0 + 1.35, 4.95, '第 七 句', ha='center', va='center', fontsize=16,
            color='#EDE8DE', weight='bold')
    ax.text(x0 + 1.35, 4.72, 'THE SEVENTH SENTENCE', ha='center', va='center',
            fontsize=4.6, color='#6F7E85')
    ax.text(x0 + 1.35, 4.52, '一次作证 · 七次翻译', ha='center', va='center',
            fontsize=5.4, color='#8C9AA0')
    # 手心图标
    for i, hh in enumerate([0.16, 0.22, 0.24, 0.20]):
        ax.add_patch(FancyBboxPatch((x0 + 1.09 + i * 0.125, 4.02), 0.085, hh,
                                    boxstyle='round,pad=0.0,rounding_size=0.04',
                                    facecolor='#E8C87A', edgecolor='none', alpha=0.85))
    ax.add_patch(FancyBboxPatch((x0 + 1.10, 3.86), 0.50, 0.20,
                                boxstyle='round,pad=0.0,rounding_size=0.07',
                                facecolor='#1A2124', edgecolor='#3B4A50', linewidth=0.8))
    btns = ['继 续 上 一 次 翻 译', '开 始 一 次 作 证', '档 案 室', '结 局 图 鉴']
    cb = 3.42
    for i, b in enumerate(btns):
        fc = '#E8C87A' if i == 0 else ('#28343A' if i == 1 else '#202A2F')
        tc = '#141414' if i == 0 else ('#EDE8DE' if i == 1 else '#9BA8AE')
        ax.add_patch(FancyBboxPatch((x0 + 0.34, cb), 2.02, 0.32,
                                    boxstyle='round,pad=0.02,rounding_size=0.06',
                                    facecolor=fc, edgecolor='none'))
        ax.text(x0 + 1.35, cb + 0.16, b, ha='center', va='center', fontsize=6.4, color=tc)
        cb -= 0.46
    ax.text(x0 + 1.35, 1.06, '已解锁结局 2 / 6', ha='center', va='center',
            fontsize=5.2, color='#5B6A70')

    # 右：剧情页
    phone(ax, 4.55, '临水康复中心', '第五句 · 白墙',
          [['楼是新的，白墙，铁门，门口挂一块牌子。', '接待你的赵主任很客气，说话像在念稿。'],
           ['你说你是翻译，代表家属。', '他问：哪一位家属？']],
          [('说是唐棠的姐姐', '一个假身份，换一次见面'),
           ('把那四封空信放在桌上', '空信封比任何身份都难解释'),
           ('直接问：她们还活着吗', '把话挑到最硬的地方')])

    # 标注
    notes = [
        '① 首页只有四个入口，' ,
        '② 「可信度」替代传统血条：',
        '    它不是生命值，是别人还肯不肯信你。',
        '③ 选项小字写代价，不做纯奖励描述。',
    ]
    ax.text(0.9, 0.26, '① 四入口；② 状态栏只显示「第几句 / 可信度」；③ 选项带代价小字，锁定项可点并给出原因。',
            ha='left', va='center', fontsize=6.2, color='#5C6B72')

    fig.savefig(os.path.join(FIG, 'fig3_ui.png'), dpi=200, bbox_inches='tight', facecolor='#EFEBE2')
    plt.close(fig)


# ---------------- 应用图标
def icon():
    S = 512
    img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, S - 1, S - 1], radius=110, fill='#0E1214')
    # 四个手指
    fx = 176
    for i, h in enumerate([150, 186, 176, 138]):
        d.rounded_rectangle([fx + i * 40, 320 - h, fx + i * 40 + 30, 320],
                            radius=15, fill='#E8C87A')
    # 掌心
    d.rounded_rectangle([162, 312, 344, 404], radius=34, fill='#2A3438')
    d.rounded_rectangle([162, 312, 344, 404], radius=34, outline='#E8C87A', width=8)
    # 一道「改向」的短线：掌心向外 / 向内
    d.line([210, 358, 296, 358], fill='#E8C87A', width=10)
    d.polygon([(296, 344), (296, 372), (318, 358)], fill='#E8C87A')
    img.save(os.path.join(FIG, 'app_icon.png'))
    img.resize((216, 216), Image.LANCZOS).save(os.path.join(FIG, 'app_icon_small.png'))
    print('icon ok')


if __name__ == '__main__':
    fig_arch()
    fig_branch()
    fig_ui()
    icon()
    print('figures done')
