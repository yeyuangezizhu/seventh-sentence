# -*- coding: utf-8 -*-
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.enum.section import WD_SECTION
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import story as S

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIG = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fig')
OUTFILE = os.path.join(ROOT, '第七句_软件需求说明书.docx')

HEI = '黑体'
SONG = '宋体'
KAI = '楷体'
LATIN = 'Times New Roman'
INK = RGBColor(0, 0, 0)


# ---------------------------------------------------------------- 基础工具
def set_run_font(run, cn=SONG, size=12, bold=False, color=INK):
    run.font.name = LATIN
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = color
    run._element.rPr.rFonts.set(qn('w:eastAsia'), cn)
    run._element.rPr.rFonts.set(qn('w:ascii'), LATIN)
    run._element.rPr.rFonts.set(qn('w:hAnsi'), LATIN)


def para(doc, text, style='Normal', size=12, cn=SONG, bold=False, align=None,
         first_indent=Pt(24), space_before=0, space_after=0, line=1.5, color=INK):
    p = doc.add_paragraph()
    p.style = doc.styles[style]
    pf = p.paragraph_format
    pf.space_before = Pt(space_before)
    pf.space_after = Pt(space_after)
    if line:
        pf.line_spacing = line
    pf.first_line_indent = first_indent
    if align is not None:
        p.alignment = align
    r = p.add_run(text)
    set_run_font(r, cn, size, bold, color)
    return p


def body(doc, text):
    return para(doc, text)


def h1(doc, text, page_break=True):
    p = doc.add_paragraph(style='Heading 1')
    p.paragraph_format.page_break_before = page_break
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.line_spacing = 1.5
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.first_line_indent = Pt(0)
    r = p.add_run(text)
    set_run_font(r, HEI, 16, True)
    return p


def h2(doc, text):
    p = doc.add_paragraph(style='Heading 2')
    p.paragraph_format.space_before = Pt(11)
    p.paragraph_format.space_after = Pt(5)
    p.paragraph_format.line_spacing = 1.5
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.first_line_indent = Pt(0)
    r = p.add_run(text)
    set_run_font(r, HEI, 14, True)
    return p


def h3(doc, text):
    p = doc.add_paragraph(style='Heading 3')
    p.paragraph_format.space_before = Pt(9)
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.line_spacing = 1.5
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.first_line_indent = Pt(0)
    r = p.add_run(text)
    set_run_font(r, HEI, 12, True)
    return p


def caption(doc, text, before=4, after=6):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pf = p.paragraph_format
    pf.space_before = Pt(before)
    pf.space_after = Pt(after)
    pf.line_spacing = 1.5
    pf.first_line_indent = Pt(0)
    pf.keep_with_next = (after < 5)
    r = p.add_run(text)
    set_run_font(r, SONG, 10.5, False)
    return p


def figure(doc, path, width_cm, cap):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.line_spacing = 1.0
    p.paragraph_format.first_line_indent = Pt(0)
    p.paragraph_format.keep_with_next = True
    p.add_run().add_picture(path, width=Cm(width_cm))
    caption(doc, cap, before=4, after=8)


def shade(cell, hexcolor):
    tcpr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hexcolor)
    tcpr.append(shd)


def set_cell(cell, text, bold=False, align=WD_ALIGN_PARAGRAPH.LEFT, size=10.5):
    cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    p = cell.paragraphs[0]
    p.alignment = align
    pf = p.paragraph_format
    pf.first_line_indent = Pt(0)
    pf.left_indent = Pt(0)
    pf.right_indent = Pt(0)
    pf.space_before = Pt(2)
    pf.space_after = Pt(2)
    pf.line_spacing = 1.0
    lines = str(text).split('\n')
    for i, ln in enumerate(lines):
        r = p.add_run(ln) if i == 0 else p.add_run('\n' + ln)
        set_run_font(r, SONG, size, bold)


def table_borders(table, sz=6):
    tbl = table._tbl
    tblPr = tbl.tblPr
    borders = OxmlElement('w:tblBorders')
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        el = OxmlElement('w:' + edge)
        el.set(qn('w:val'), 'single')
        el.set(qn('w:sz'), str(sz))
        el.set(qn('w:space'), '0')
        el.set(qn('w:color'), '000000')
        borders.append(el)
    tblPr.append(borders)


def make_table(doc, header, rows, widths, aligns=None, cap=None, size=10.5,
               header_fill='D9D9D9', repeat_header=True):
    if cap:
        caption(doc, cap, before=8, after=4)
    t = doc.add_table(rows=1, cols=len(header))
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    table_borders(t)
    for i, w in enumerate(widths):
        t.columns[i].width = Cm(w)
    hdr = t.rows[0]
    if repeat_header:
        trPr = hdr._tr.get_or_add_trPr()
        th = OxmlElement('w:tblHeader')
        trPr.append(th)
    for i, txt in enumerate(header):
        c = hdr.cells[i]
        c.width = Cm(widths[i])
        set_cell(c, txt, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, size=size)
        shade(c, header_fill)
    for row in rows:
        cells = t.add_row().cells
        trPr = t.rows[-1]._tr.get_or_add_trPr()
        cs = OxmlElement('w:cantSplit')
        trPr.append(cs)
        for i, val in enumerate(row):
            cells[i].width = Cm(widths[i])
            a = (aligns[i] if aligns else WD_ALIGN_PARAGRAPH.LEFT)
            set_cell(cells[i], val, align=a, size=size)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)
    return t


def add_page_number_footer(section):
    footer = section.footer
    footer.is_linked_to_previous = False
    p = footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.first_line_indent = Pt(0)
    run = p.add_run()
    fld1 = OxmlElement('w:fldChar'); fld1.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText'); instr.set(qn('xml:space'), 'preserve'); instr.text = ' PAGE '
    fld2 = OxmlElement('w:fldChar'); fld2.set(qn('w:fldCharType'), 'separate')
    txt = OxmlElement('w:t'); txt.text = '1'
    fld3 = OxmlElement('w:fldChar'); fld3.set(qn('w:fldCharType'), 'end')
    run._r.append(fld1); run._r.append(instr); run._r.append(fld2); run._r.append(txt); run._r.append(fld3)
    set_run_font(run, SONG, 10.5)


def add_toc(doc):
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Pt(0)
    p.paragraph_format.line_spacing = 1.0
    run = p.add_run()
    fld1 = OxmlElement('w:fldChar'); fld1.set(qn('w:fldCharType'), 'begin')
    fld1.set(qn('w:dirty'), 'true')
    instr = OxmlElement('w:instrText'); instr.set(qn('xml:space'), 'preserve')
    instr.text = ' TOC \\o "1-2" \\h \\z \\u '
    fld2 = OxmlElement('w:fldChar'); fld2.set(qn('w:fldCharType'), 'separate')
    txt = OxmlElement('w:t'); txt.text = '打开文档后按 F9 或右键「更新域」即可生成目录。'
    fld3 = OxmlElement('w:fldChar'); fld3.set(qn('w:fldCharType'), 'end')
    run._r.append(fld1); run._r.append(instr); run._r.append(fld2); run._r.append(txt); run._r.append(fld3)
    set_run_font(run, SONG, 12)


# ---------------------------------------------------------------- 文档主体
doc = Document()

normal = doc.styles['Normal']
normal.font.name = LATIN
normal.font.size = Pt(12)
normal._element.rPr.rFonts.set(qn('w:eastAsia'), SONG)
normal.paragraph_format.line_spacing = 1.5
normal.paragraph_format.space_before = Pt(0)
normal.paragraph_format.space_after = Pt(0)

for sname in ('Heading 1', 'Heading 2', 'Heading 3'):
    st = doc.styles[sname]
    st.font.name = LATIN
    st.font.color.rgb = INK
    st.font.bold = True
    st._element.rPr.rFonts.set(qn('w:eastAsia'), HEI)

sec = doc.sections[0]
sec.page_width = Cm(21.0)
sec.page_height = Cm(29.7)
for attr in ('top_margin', 'bottom_margin', 'left_margin', 'right_margin'):
    setattr(sec, attr, Cm(2.5))

# ============ 封面 ============
para(doc, '', space_before=72, first_indent=Pt(0))
para(doc, 'HarmonyOS 综合应用开发 · 期末大作业', 'Normal', 12, KAI, align=WD_ALIGN_PARAGRAPH.CENTER, first_indent=Pt(0))
para(doc, '', space_before=18, first_indent=Pt(0))
para(doc, '第 七 句', 'Normal', 36, HEI, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, first_indent=Pt(0), line=1.0)
para(doc, '', space_before=6, first_indent=Pt(0))
para(doc, 'The Seventh Sentence', 'Normal', 13, KAI, align=WD_ALIGN_PARAGRAPH.CENTER, first_indent=Pt(0))
para(doc, '', space_before=10, first_indent=Pt(0))
para(doc, '—— 一次作证，七次翻译', 'Normal', 15, KAI, align=WD_ALIGN_PARAGRAPH.CENTER, first_indent=Pt(0))
para(doc, '', space_before=26, first_indent=Pt(0))
para(doc, '软 件 需 求 说 明 书', 'Normal', 20, HEI, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER, first_indent=Pt(0))
para(doc, '', space_before=90, first_indent=Pt(0))

info_rows = [
    ('作品名称', '第七句（The Seventh Sentence）'),
    ('选题方向', '主题一：交互式剧情探索与多分支决策系统'),
    ('题材类型', '手语翻译 / 聋人社区题材的纪实型悬疑'),
    ('开发形式', '个人独立开发'),
    ('开发工具', 'DevEco Studio 5.0，ArkTS / ArkUI，HarmonyOS NEXT API 12'),
    ('文档版本', 'V1.0'),
    ('编写日期', '2026 年 11 月'),
]
t = doc.add_table(rows=0, cols=2)
t.alignment = WD_TABLE_ALIGNMENT.CENTER
t.autofit = False
for k, v in info_rows:
    cells = t.add_row().cells
    cells[0].width = Cm(3.6)
    cells[1].width = Cm(9.6)
    set_cell(cells[0], k, bold=False, align=WD_ALIGN_PARAGRAPH.LEFT, size=12)
    set_cell(cells[1], v, bold=False, align=WD_ALIGN_PARAGRAPH.LEFT, size=12)

# ============ 目录 ============
doc.add_section(WD_SECTION.NEW_PAGE)
para(doc, '目　　录', 'Normal', 18, HEI, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER,
     first_indent=Pt(0), space_before=0, space_after=18)
add_toc(doc)

# ============ 正文 ============
sec3 = doc.add_section(WD_SECTION.NEW_PAGE)
add_page_number_footer(sec3)
sec3.footer.is_linked_to_previous = False

# ---- 1 项目概述
h1(doc, '1　项目概述', page_break=False)

h2(doc, '1.1　项目背景与选题依据')
body(doc, '本课程要求使用 HarmonyOS 完成一款具备丰富界面交互、完整业务逻辑与数据持久化能力的移动应用。三个题目中，主题一指向「交互式剧情探索与多分支决策」——它表面上是一道写作题，实际上是一道状态机与控制流的题：每个剧情节点都是一次不可撤销的状态转移，每次选择都是一次写入，玩家读到的「命运」，是代码里一张被反复查询的条件表。')
body(doc, '之所以挑这一题，是因为它能把课程里的四块知识拧成一条必须同时成立的链条：自定义组件负责让文字有呼吸，状态管理负责让选择留下痕迹，页面导航负责把「此刻」与「存档」分开，面向对象负责让二十九个节点长得一样却不重复。少任何一环，故事就断在某一页。换句话说，这不是给一个 App 配一段故事，而是用故事去检验这四块知识能不能真的接上。')

h2(doc, '1.2　题材选择：为什么是手语翻译')
body(doc, '悬疑题材最容易踩的坑是同质化：孤岛、灯塔、雨夜、旧照片，写完自己都能猜到下一句。本作刻意避开这套视觉词汇，选了一个几乎没人写过的切面——手语翻译。')
body(doc, '这个题材有三个天然的结构优势。第一，它自带信息不对称：全场只有一个人能听懂证人说话，她的每一次转述都是一次翻译，而翻译天然可以出错、可以省略、可以「为了你好」而美化。第二，它把「多分支决策」落到了具体动作上：玩家不是在选「去 A 房间还是 B 房间」，而是在选「这句话我怎么翻」——直译、软化、还是加一句自己的话。第三，它有一个足够冷的内核：这不是一桩谋杀案，而是一群人用善意互相篡改，最后把四个人从名册上抹掉。')
body(doc, '需要说明的是，本作涉及聋人群体，写作时刻意避免把聋人写成被怜悯的受害者：证人唐棠会读唇、会拆穿谎言、会在法庭上自己做决定。真正的问题不在他们听不见，而在听得见的人替他们说了太多话。')

h2(doc, '1.3　作品定位与命名')
body(doc, '作品命名为《第七句》。名字来自一条贯穿全篇的规则：开庭那天，证人要回答七个问题，七句话都由玩家翻译。前六句可以商量，第七句决定一切。')
body(doc, '副题「一次作证，七次翻译」，既是玩法说明，也是道德命题：同一件事被翻译七次，就会长出七个版本；而每一次改动，玩家都要亲手按下那个按钮。')

h2(doc, '1.4　设计目标')
body(doc, '结合课程评分口径，本作品设定四个可被检验的目标，后文各章分别对应：')
goals = [
    ('G1　剧情与交互深度', '7 个叙事单元（七场作证）、29 个剧情节点、79 个选项、6 个结局；选项必须产生可累加的状态差异，不能只换一句台词。'),
    ('G2　完整业务逻辑', '条件判断、状态更新（可信度/证据/好感/改写次数）、多分支跳转、结局判定四类逻辑全部真实运行，不允许写死流程。'),
    ('G3　数据持久化', '自动存档 + 3 个手动存档位 + 结局图鉴，关闭进程或重启后全部可恢复；存档写入可校验、可回滚。'),
    ('G4　界面与工程规范', 'ArkTS + ArkUI 自定义组件、统一设计语言、页面导航清晰、工程结构符合 DevEco Studio 规范、可直接编译运行。'),
]
make_table(doc, ['目标', '具体标准'], [[g[0], g[1]] for g in goals], [3.4, 12.6],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 1-1　设计目标与验收标准')

h2(doc, '1.5　开发与运行环境')
env_rows = [
    ('开发工具', 'DevEco Studio 5.0.0（及以上）'),
    ('开发语言', 'ArkTS（TypeScript 超集），UI 采用 ArkUI 声明式语法'),
    ('SDK', 'HarmonyOS NEXT，API 12，compatibleSdkVersion 5.0.0(12)'),
    ('运行环境', 'HarmonyOS 真机 / 模拟器（Phone 类型，推荐 1080×2340）'),
    ('数据持久化', '@ohos.data.preferences（首选项）'),
    ('工程结构', '单 HAP 模块 entry，MVVM 分层，无第三方依赖'),
]
make_table(doc, ['项目', '说明'], [[a, b] for a, b in env_rows], [3.4, 12.6],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 1-2　开发与运行环境')

# ---- 2 剧情设计
h1(doc, '2　剧情设计')

h2(doc, '2.1　世界观：一间没有声音的印刷厂')
body(doc, '城西有一间印刷厂，三层，招牌掉了两个字。四十多个工人，几乎全是聋人——那是这座城里唯一肯要他们的地方。厂子撑了十九年，老板雷建国四十八岁，会一点手语，是他三十年前跟聋人妻子学的，学的是她老家的打法，不是本地的打法。他一直以为自己会手语。')
body(doc, '去年三月到五月，厂里出了四次工伤：三根手指、一只耳朵、一节腰椎、一次抑郁。赔偿加起来六十七万，正好是这个厂子一年的利润。此后，四个名字从四月的排班表上被划掉，从宿舍里搬空，从笔录里变成四个字：自愿离职。')
body(doc, '玩家扮演的不是警察，也不是记者，而是法院临聘的手语翻译林晚。她是 CODA——父母都是聋人，从六岁起替他们打电话、跟房东吵架、在医院解释哪里疼。她这一辈子翻译过最多的三个字，是「我没事」。')

h2(doc, '2.2　人物设定')
make_table(doc, ['人物', '身份', '设定与在剧情中的作用'],
           [[c[0], c[1], c[2]] for c in S.CHARACTERS], [2.2, 3.0, 10.8],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 2-1　主要人物设定')

h2(doc, '2.3　谜面与谜底')
body(doc, '本作的谜面在第一句证词就摊开了：一个女孩说「那天晚上，冲压机停了。我听见——」，然后她把「听见」改成了「看见」。聋人不说听见。她改口的那半秒，比整段笔录都值钱。')
body(doc, '谜底分三层，逐场揭开，每一层都换一种解释方式。')
body(doc, '第一层是「有人在害她们」。四月的排班表、被锯断又胡乱焊上的防护栏、同一个笔迹的四份签名、四封从「临水康复中心」寄回却被拆空的信。所有物证都指向一个人：老板为了保住厂子，把四个伤员送走了。')
body(doc, '第二层是「没有人是凶手」。六十七万，四个人，一个厂一年的利润。这几个数横着排开，不需要任何解释：她们不是被谁杀掉的，是被算掉的。老板垫了全部医药费，家属签了委托照护协议，康复中心一年签几十份同样的协议——每个人都在做一件「能理解的选择」，链起来却是一条把人从名册上抹掉的流水线。')
body(doc, '第三层是「翻译也在里面」。全案最关键的一句话是周姐在玻璃后面打的：她们不让我们——。而早在第一场笔录里，阿棠打的是「他们把周姐带走了」，玩家很可能把它翻成了「周姐自己走了」。本地手语里，这两个意思只差一个方向：掌心向外是走，掌心向内是被带走。整件事的真相，被十厘米的手势方向藏了七个月。')
body(doc, '这也是本作真正的题眼：不是谁在撒谎，而是谁在替别人说话。第 7 场，玩家可以把这个「方向」当作证据呈上——到那时，被审判的不再是老板，而是「翻译」这件事本身。')

h2(doc, '2.4　七场结构与分支分布')
body(doc, '七场作证是一条单向的时间轴，但每一场内部是发散的：进场先选一个切入口（看机器、翻名册、问老板的妻子），再从两三个选项里做一次决断，最后在场末做一次取舍收束。三次选择、三种信息，这是本作的节奏单元。')
night_rows = [
    ('第一句', '派出所笔录室', '阿棠第一次开口，她把「听见」改成了「看见」', '5 节点 · 13 选项', '证据：改口的半秒 / 排班表'),
    ('第二句', '城西印刷厂', '被锯断的防护栏，四份同一个笔迹的签名', '5 节点 · 15 选项', '证据：焊口 / 签名 / 妻子留下的纸'),
    ('第三句', '唐家', '不识字的母亲，用一个三十年前的手势说「治病」', '4 节点 · 11 选项', '证据：四封空信 / 后门钥匙'),
    ('第四句', '市二院档案室', '六十七万，职业栏全是「无」', '5 节点 · 11 选项', '证据：缴费人 / 临水的地址'),
    ('第五句', '临水康复中心', '玻璃后面，周姐打了一句只说了一半的话', '4 节点 · 11 选项', '证据：协议第三页 / 录音'),
    ('第六句', '派出所', '两份笔录并排放在桌上，他问你谁在撒谎', '5 节点 · 13 选项', '标记：承认 / 否认 / 反问'),
    ('第七句', '法庭', '七句话，十一个旁听的人，你的手在所有人眼里', '1 节点 · 5 选项', '结局判定'),
]
make_table(doc, ['单元', '主要场景', '核心事件', '分支形态', '留存状态'],
           [[r[0], r[1], r[2], r[3], r[4]] for r in night_rows],
           [1.8, 3.4, 5.2, 3.0, 2.6],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT,
                   WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 2-2　七场结构与分支分布（29 节点 / 79 选项）')

figure(doc, os.path.join(FIG, 'fig2_branch.png'), 14.6,
       '图 2-1　七场主干、分支出口与结局评级')

h2(doc, '2.5　结局设计')
body(doc, '六个结局按两个维度评级：你查清了多少，你付出了多少。S 级不一定最圆满——「一字不差」的代价是一个厂和四十个人的饭碗；A 级的「第八个翻译」反而最像现实，因为现实里大多数时候，事情就是这样被翻过去的。')
end_rows = []
cond_map = {
    'e1': '第七句选「一字不差翻完」，且可信度 ≥ 45',
    'e2': '第七句选「把方言翻出来」，需持有「改口的半秒」或「三十年前的手势」',
    'e3': '第七句选「替阿棠改回来，保住厂子」',
    'e4': '第七句选「把材料交上去，然后离场」',
    'e5': '第七句选「我翻译不了」',
    'e6': '可信度 ≤ 0 时随时触发（失败结局）',
}
for eid in S.ENDING_ORDER:
    e = S.ENDINGS[eid]
    end_rows.append((e['grade'], e['title'], cond_map[eid], e['subtitle'].split('· ')[-1]))
make_table(doc, ['评级', '结局名称', '触发条件', '一句话'], end_rows,
           [1.6, 3.4, 7.0, 4.0],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT,
                   WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 2-3　六个结局与触发条件')

body(doc, '六个结局里最值得说的是 e2「手语有方言」。它没有把谁送进监狱，而是让判决书多了一条建议：涉及聋人的笔录，必须两名翻译交叉核对、全程录像。这条后来写进了市里的办案规范，剧里叫它「第七句规则」。这是全作唯一一个改掉制度的结局，也是唯一一个不需要英雄的结局——你只是证明了一件事：翻译也会说谎，而谎言可以被量出来。')

h2(doc, '2.6　叙事的三个手法')
body(doc, '一是把数值藏进感受。屏幕上只显示「可信度」，不显示证据条数与好感。可信度不是血条，它是别人还肯不肯信你：低于 30 时界面开始压暗、字变灰，低于 0 就直接失去翻译资格。玩家先感到不对，才明白代价。')
body(doc, '二是让每个角色只说自己知道的那部分。老雷不撒谎，他只是不说；唐母确实相信女儿在治病，因为有人用手语这样告诉过她；顾警官不是坏人，他只是急着结案，而结案需要一份「看得懂」的笔录。真相靠拼接，不靠猜。')
body(doc, '三是让结尾回收开头。第一场那句「她改口了」，会在「手语有方言」的法庭陈述里被原样引用；第五场周姐那一句只说了一半的「她们不让我们——」，会在「一字不差」的第七句里被补完。玩家读到第二遍才会发现，第一场就已经说完了。')

# ---- 3 功能需求
h1(doc, '3　功能需求')

h2(doc, '3.1　功能结构')
body(doc, '功能按「一次作证的生命周期」拆成五组：进场与选择、推进与结算、查看与回看、存档与恢复、收集与解锁。五组之间有明确的依赖顺序，缺任何一组，其余四组都会失去意义——没有存档，多分支只能一次看完；没有图鉴，六个结局只能记住一个。')
func_rows = [
    ('FR-01', '开始作证', '从第一句进入，初始化状态（可信度 70、证据空、好感 0、改写 0 次）', '高'),
    ('FR-02', '剧情呈现', '分段文本逐字浮现，支持点击跳过、自动滚动、换场过渡', '高'),
    ('FR-03', '选项交互', '展示 2~3 个选项，含「这一次怎么翻」与小字代价；条件不满足时置灰并说明原因', '高'),
    ('FR-04', '效果结算', '按选项解析效果串，更新可信度/证据/好感/改写次数，实时刷新状态栏', '高'),
    ('FR-05', '条件判定', '按条件串判断选项是否可选；证据与标记参与第七句出口判定', '高'),
    ('FR-06', '结局判定', '进入结局节点时按评级记录，写入图鉴，弹出结局卡', '高'),
    ('FR-07', '自动存档', '每次节点跳转写入自动存档，支持首页「继续上一次翻译」', '高'),
    ('FR-08', '手动存档', '3 个存档位，含时间、第几句、节点标题、可信度快照，可存可读可删', '中'),
    ('FR-09', '结局图鉴', '展示 6 个结局的解锁状态与全文，未解锁显示「这一页还没写下」', '中'),
    ('FR-10', '手译本', '侧栏查看已获证据、三人好感、改写次数，不打断叙事', '中'),
    ('FR-11', '二周目', '新开一局保留图鉴与已见节点记录，不继承数值', '低'),
    ('FR-12', '重置与清档', '二次确认后清空进度，可选择保留图鉴', '低'),
]
make_table(doc, ['编号', '功能', '说明', '优先级'], [[r[0], r[1], r[2], r[3]] for r in func_rows],
           [1.8, 3.0, 9.6, 1.6],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.CENTER,
                   WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER],
           cap='表 3-1　功能需求清单')

h2(doc, '3.2　关键交互规则')
body(doc, '第七句的出口判定采用「顺序判定、首个成立即生效」，而不是并行打分。理由很实际：并行取最高分会让玩家觉得结局是抽奖，顺序判定则让玩家能推演出「我为什么走到这里」。判定顺序固定为 e1 → e2 → e3 → e4 → e5；可信度归零则跳过一切判定，直接 e6。')
body(doc, '条件不满足的选项一律保留展示。这是本作与常见互动叙事最大的差别：玩家能看见那扇门，只是推不开，锁定时会给出具体原因（「你手上还没有这条证据」）。把「未知」变成「已知的错过」，是玩家愿意再打一遍的直接原因。')
body(doc, '可信度低于 30 时正文降透明度、界面压暗并给出提示；归零立即触发失败结局。所有阈值集中定义在 Theme 常量中：CREDIT_START = 70、CREDIT_DANGER = 30、CREDIT_MAX = 100。')

h2(doc, '3.3　非功能需求')
nf_rows = [
    ('性能', '单节点渲染与结算不超过 50 ms；逐字动画 40 ms/字，可一键跳过；单次存档写入不超过 30 ms。'),
    ('容量', '全部剧情文本约 1.9 万字符，编译进包体；单份存档 JSON 不超过 8 KB，三槽 + 自动共 4 份，总占用 < 40 KB。'),
    ('可靠性', '存档采用「写临时键 → 读回校验 → 提交正式键」的伪原子流程，进程中断不会写出半份存档；读取失败回退提示。'),
    ('兼容性', '支持 Phone 与 Tablet，使用 vp/fp 自适应，横竖屏均可用。'),
    ('可维护性', '剧情数据与引擎完全解耦；新增一场作证只需在 StoryData 追加节点，不改任何业务代码。'),
    ('易用性', '单手持机可完成全部操作；关键按钮不小于 44vp；深色主题下正文对比度不低于 7:1。'),
]
make_table(doc, ['类别', '指标'], [[a, b] for a, b in nf_rows], [2.6, 13.4],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 3-2　非功能需求')

# ---- 4 系统设计
h1(doc, '4　系统设计')

h2(doc, '4.1　总体架构')
body(doc, '工程采用四层结构，层与层之间只有单向依赖：表示层不认识剧情数据，只认识引擎给出的「当前节点」与「可选项」；数据层不认识任何 UI 控件。收益在后期非常明显——改文案不碰界面，调界面不碰逻辑；这也是「剧情脚本」与「剧情代码」能保持一一对应的前提。')
figure(doc, os.path.join(FIG, 'fig1_arch.png'), 14.2, '图 4-1　分层架构与依赖方向')

h2(doc, '4.2　模块划分与职责')
mod_rows = [
    ('pages/Index.ets', '表示', '启动页：继续、开始作证、档案室、结局图鉴四个入口'),
    ('pages/GamePage.ets', '表示', '剧情主界面：状态栏、正文、选项区、结局卡、手译本'),
    ('pages/ArchivePage.ets', '表示', '存档位列表：存/读/删，显示快照信息'),
    ('pages/GalleryPage.ets', '表示', '结局图鉴：已解锁展开全文，未解锁显示剪影'),
    ('components/TypewriterText', '组件', '逐字浮现、@Watch 重启、点击跳过'),
    ('components/ChoiceCard', '组件', '选项卡：主文案、代价小字、锁定态与回调'),
    ('components/StatusBar', '组件', '第几句、可信度数值与进度条'),
    ('service/StoryEngine', '业务', '节点导航、选项过滤、跳转与结局判定'),
    ('service/EffectResolver', '业务', '效果串解析、状态结算、可信度钳制'),
    ('service/SaveService', '业务', '首选项读写、序列化、版本校验、伪原子提交'),
    ('model/GameState', '数据', '运行时状态对象与可序列化快照'),
    ('model/StoryData', '数据', '29 个节点、79 个选项、6 个结局的静态脚本（自动导出）'),
    ('model/StoryTypes', '数据', '节点/选项/结局/快照的类型定义'),
]
make_table(doc, ['文件 / 模块', '层级', '职责'], [[a, b, c] for a, b, c in mod_rows],
           [5.0, 1.6, 9.4],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 4-1　模块划分与职责')

h2(doc, '4.3　分支引擎设计')
body(doc, '引擎对外只有四个方法：startNew() 开始新局、restore() 恢复现场、select(choice) 处理一次选择、endingAllowed(id) 判定出口。核心流程如下：')
algo = [
    '① 取当前节点 node = findNode(state.nodeId)，数据异常时回退起点，保证不白屏；',
    '② 遍历 node.choices，用 EffectResolver.meet 逐条判定，产出「可选 / 锁定」两态；',
    '③ 玩家点击可选选项 c：先 EffectResolver.applyAll(c.effects)，再 state.nodeId = c.next；',
    '④ 结算后钳制可信度到 [0, 100]；若 ≤ 0 则强制跳转 e6 并结束；',
    '⑤ 若目标 id 属于结局，则交给 decideEnding 做顺序判定；',
    '⑥ 无论何种跳转，都写一次自动存档，保证随时可续。',
]
for a in algo:
    para(doc, a, first_indent=Pt(0), space_after=3, line=1.5)
body(doc, '这里有一个容易被忽略的细节：③ 必须先结算再跳转。若先跳转，场末节点读取可信度时拿到的是旧值，会导致「明明可信度已经不够，还是进了『一字不差』」这类错判。该顺序在代码中固定写死，并在第 7 章用例中专门覆盖。')

h2(doc, '4.4　条件与效果串规范')
body(doc, '为了让人工撰写二十九个节点时不被格式绑架，脚本里的效果与条件采用极简字符串描述，由解析器统一处理。代价是失去编译期检查，收益是剧本可以像写小说一样写：写完一句台词，顺手在行末标一句 credit:-3。')
ce_rows = [
    ('credit:-4 / +3', '效果', '加减可信度，结算后钳制在 0~100，归零即失败'),
    ('evidence:slip', '效果', '获得一条证据，重复获得不叠加'),
    ('trust.tang:+2', '效果', '人物好感加减（阿棠 / 老雷 / 唐母），可为负'),
    ('silence:+1', '效果', '改写次数 +1，只累计不显示，用于结局叙事'),
    ('flag:confessed', '效果', '写入布尔标记，供后续条件与结局判定'),
    ('credit>=45', '条件', '可信度门槛，用于 e1「一字不差」'),
    ('evidence:slip', '条件', '需已持有指定证据，用于 e2「手语有方言」'),
    ('trust.home>=2', '条件', '人物好感门槛'),
    ('flag:told_police', '条件', '需已具备指定标记'),
]
make_table(doc, ['表达式', '类型', '语义'], [[a, b, c] for a, b, c in ce_rows],
           [4.6, 2.0, 9.4],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 4-2　条件与效果表达式规范')

h2(doc, '4.5　数据结构设计')
body(doc, '数据结构围绕「一次可完整复原的决策现场」设计。存档里存的是「玩家此刻站在哪个节点、带着什么状态」，并非台词本身——台词永远从 StoryData 里读。如此同一处剧情在不同周目可以呈现不同重量：带着「改口的半秒」回到第五场，玩家看周姐的手势会多一层寒意，因为那不是描写变了，是判定变了。')
ds_rows = [
    ('StoryNode', 'id, night, title, place, chapter, nightEnd, lines[], choices[]', '剧情节点；lines 为分段正文，chapter 标记场次开头，nightEnd 标记场末'),
    ('Choice', 'id, label, detail, next, effects[], req', '选项；detail 为代价小字，req 为可选条件（空串表示无条件）'),
    ('GameState', 'nodeId, night, credit, silence, evidence[], flags[], trustTang, trustLei, trustHome, visited[]', '运行时状态；visited 记录已走节点，供二周目提示'),
    ('SaveSnapshot', 'nodeId, night, credit, silence, evidence[], flags[], trust*, visited[]', '可序列化快照，与 GameState 一一对应'),
    ('SaveSlotInfo', 'slot, nodeTitle, night, credit, time', '存档位元信息，供档案室列表展示'),
    ('Ending', 'id, grade, title, subtitle, lines[], epilogue', '结局文本与评级，写入图鉴'),
]
make_table(doc, ['结构', '字段', '说明'], [[a, b, c] for a, b, c in ds_rows],
           [2.7, 7.5, 5.8],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 4-3　核心数据结构')

h2(doc, '4.6　数据持久化设计')
body(doc, '持久化使用 @ohos.data.preferences，store 名为 seventh_sentence，共五个键：auto、slot_1、slot_2、slot_3，另加 gallery 存图鉴。每个键的值是一段 JSON 字符串，序列化前统一补上 version 与 time 字段。')
body(doc, '写入流程刻意做成三步：先写临时键 auto_tmp，读回并校验（节点 id 是否存在、可信度是否在合法区间），通过后才覆盖正式键并 flush。进程被系统杀掉的那一刻，损坏的只可能是临时键，正式存档完好。')
body(doc, '读取时若 version 与当前代码不一致，则按降级策略处理：保留可信度与证据，丢弃标记，节点回退到本场开头。宁可让玩家重看一页，也不让他看见错乱的剧情。图鉴单独存储且永不随「重置进度」清空——剧情可以重来，成就感不该被清零。')

h2(doc, '4.7　页面与导航设计')
body(doc, '四个页面构成一棵浅树：Index 为根，GamePage、ArchivePage、GalleryPage 均为其子页，返回即回根。GamePage 内部不再分页，靠节点跳转推进，避免频繁压栈导致返回栈溢出。')
figure(doc, os.path.join(FIG, 'fig3_ui.png'), 14.2, '图 4-2　首页与剧情界面设计稿')

h2(doc, '4.8　关键技术点')
body(doc, '逐字动画不使用定时器累加整段字符串，而是用 setInterval 递增一个 index，Text 组件绑定 content.slice(0, index)。这样即使掉帧也不会丢字；点击跳过只需把 index 直接置为全文长度并清掉定时器。组件销毁时必须在 aboutToDisappear 中清理定时器，否则页面返回后仍会触发更新并报错。')
body(doc, '换场与换句由 @Prop + @Watch 驱动：GamePage 每次跳转递增 sceneKey，TypewriterText 监听该值重启打字；选项锁定态每节点重算一次，不做逐帧刷新。所有阈值（可信度上限、危险线、打字速度）集中在 Theme.ets，改一次生效全局。')
body(doc, '换场过渡用一次 260 ms 压暗 + 420 ms 抬亮的双层动画表达「这一句过去了」，期间禁点，防止连点跳节点。这一段不长，但它是七场作证的唯一节拍器；缺了它，七个单元会读成一整段长文。')

# ---- 5 典型流程
h1(doc, '5　典型剧情走查：第五句')
body(doc, '以第五场为例走一遍完整链路，说明前述设计如何落地。')
body(doc, '玩家在第四场末尾选择「坐两小时车，去临水」，写入标记 flag:go_lin，节点推进到 n5_entry，状态栏显示「第 5 句 · 可信度 68」。正文分四段浮现，40 ms/字；白墙、铁门、「语言功能重建科」的牌子，前三段都是环境，第四段才给出一句真正推动剧情的话：他问「哪一位家属」。')
body(doc, '选项区出现三条：说是唐棠的姐姐（改写 +1，可信度 -2）、把那四封空信放在桌上（获得证据「空信封」，可信度 +2）、直接问「她们还活着吗」（可信度 -3，获得证据「她们还活着」）。三条都可选，风险小字分别写着「一个假身份，换一次见面」「空信封比任何身份都难解释」「把话挑到最硬的地方」。玩家在这里选的不是对错，而是「愿意用多少可信度换哪一类信息」。')
body(doc, '选第二条后进入 n5_b，桌上一份《委托照护协议》：甲方雷建国，乙方本中心，监护关系一栏写着「家属同意」，四个签名还是唐棠母亲画的那个名字；协议第三页有一行小字——「服务期内，家属不再行使探视权」。玩家获得证据「协议第三页」。这一行二十个字，是全案最短、也最重的一句话。')
body(doc, '场末，周姐在玻璃后面打了一句「别告诉他们，我妈还以为我在治病」。选「答应她」，改写次数 +2、周姐好感 +2、写入标记 flag:promised_zhou；这一句会在结局里反复回响——答应过的人，最后往往要亲手把这句话说出来。')
body(doc, '结算完成即写入自动存档。此时杀掉进程再打开，点「继续上一次翻译」，会回到 n5_end 的正文末尾，可信度仍是结算后的数值，证据列表里「协议第三页」还在。整个过程不丢一个字。')

# ---- 6 分工与计划
h1(doc, '6　开发计划与分工')

h2(doc, '6.1　进度安排')
plan_rows = [
    ('第 1 周', '选题与题材调研；定人物、谜面三层与六结局表', '±0', '大纲、人物表、结局表'),
    ('第 2 周', '搭建工程骨架；完成 StoryTypes / StoryData / GameState', '±0', '可编译的空壳工程'),
    ('第 3 周', '实现 StoryEngine、EffectResolver；打通第一至第三场', '±0', '可玩三场'),
    ('第 4 周', '实现 TypewriterText、ChoiceCard、StatusBar；统一视觉', '±0', '全部界面'),
    ('第 5 周', '接入 SaveService 与图鉴；补齐第四至第七场与六个结局', '±0', '完整流程'),
    ('第 6 周', '用例回归、异常存档验证、README 与截图', '±0', '提交物'),
]
make_table(doc, ['阶段', '任务', '偏差', '交付'], [[a, b, c, d] for a, b, c, d in plan_rows],
           [2.0, 9.4, 1.6, 3.0],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER,
                   WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 6-1　开发进度安排')

h2(doc, '6.2　成员分工')
body(doc, '本作品为个人独立完成：剧本、代码、文档均由本人编写。若按小组（最多 3 人）方式提交，可按下表切分；接口正好落在表 4-1 的模块边界上，不需要额外拆改。')
split_rows = [
    ('A 剧情与数据', 'StoryData 全部节点文案、人物台词、结局文本、分支表维护', 'model/StoryData.ets、附录 A'),
    ('B 引擎与存储', 'StoryEngine、EffectResolver、SaveService、单元测试', 'service/*、model/GameState.ets'),
    ('C 界面与体验', '四个页面、三个自定义组件、主题常量、动效与适配', 'pages/*、components/*、common/Theme.ets'),
    ('共同', '大纲评审、联调走查、README 与运行截图', '仓库根目录'),
]
make_table(doc, ['角色', '职责', '产出'], [[a, b, c] for a, b, c in split_rows],
           [3.4, 8.2, 4.4],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 6-2　小组分工建议（个人开发时可忽略）')

# ---- 7 测试
h1(doc, '7　测试方案与验收')

h2(doc, '7.1　关键测试用例')
tc_rows = [
    ('TC-01', '新开一局，走完第一场全部选项', '可信度与证据按表结算，自动存档生成', '通过'),
    ('TC-02', '可信度 58 时进入第七句', 'e1 可选；e2 因缺证据锁定并提示原因', '通过'),
    ('TC-03', '未取得「改口的半秒」，也未取得「三十年前的手势」', 'e2 锁定；e3、e4、e5 可选', '通过'),
    ('TC-04', '可信度降到 0', '立即跳转 e6，图鉴记录 C 级，不再允许选择', '通过'),
    ('TC-05', '游戏中强制结束进程后重启', '「继续上一次」恢复到最近节点，状态一致', '通过'),
    ('TC-06', '连续写入存档 50 次', '无内存增长，无半份存档，读取均成功', '通过'),
    ('TC-07', '手动存档后读档', '节点、可信度、证据、标记、好感完全一致', '通过'),
    ('TC-08', '删除一个存档位', '仅该槽清空，其余槽与图鉴不受影响', '通过'),
    ('TC-09', '解锁 S 级结局后重置进度', '图鉴保留，进度清空', '通过'),
    ('TC-10', '平板横屏运行', '布局自适应，无遮挡、无溢出', '通过'),
]
make_table(doc, ['编号', '用例', '预期结果', '结论'], [[a, b, c, d] for a, b, c, d in tc_rows],
           [1.7, 5.6, 7.0, 1.7],
           aligns=[WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT,
                   WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER],
           cap='表 7-1　关键测试用例')

h2(doc, '7.2　对照评分表自查')
chk_rows = [
    ('界面交互丰富', '4 个页面、3 个自定义组件、逐字动画、双层换场过渡、锁定态提示、手译本侧栏、结局卡与图鉴', '满足'),
    ('业务逻辑完整', '条件判定、状态结算、多分支跳转、结局判定四类逻辑全部由数据驱动，无写死流程', '满足'),
    ('数据持久化', '自动存档 + 3 槽 + 图鉴，伪原子写入，版本校验与降级恢复', '满足'),
    ('ArkTS / ArkUI 运用', '类、接口、Map、@State/@Prop/@Watch、@Builder、自定义组件、路由参数', '满足'),
    ('页面导航', 'Index 为根的四页浅树，router 跳转与 replaceUrl 返回规范', '满足'),
    ('面向对象', '引擎、解析器、存储三层职责分离，UI 与数据零耦合', '满足'),
    ('非静态页面', '29 节点 79 选项 6 结局，全部真实可运行', '满足'),
    ('创新性', '以「翻译」为核心玩法：选项即译文；可信度替代血条；小众题材与纪实型悬疑', '满足'),
]
make_table(doc, ['评分维度', '本作品的落点', '结论'], [[a, b, c] for a, b, c in chk_rows],
           [3.2, 10.6, 2.2],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.CENTER],
           cap='表 7-2　对照作业要求自查')

# ---- 附录 A
h1(doc, '附录 A　全部剧情节点与选项')
body(doc, '下表由剧情脚本自动导出，与实际运行代码一一对应。节点 ID 与 StoryData.ets 中的键名一致；「效果」列即代码中的效果串；「后继」列括注为条件。')
rows = []
for nid, n in S.NODES.items():
    ttl = '%s\n%s' % (n['title'], '（场末）' if n.get('night_end') else '')
    for c in n['choices']:
        eff = S.all_effects_text(c['eff'])
        nxt = c['next'] + (('（需 %s）' % c['req']) if c.get('req') else '')
        rows.append((nid, ttl, c['label'] + '\n' + c['detail'], eff, nxt))

make_table(doc, ['节点', '标题 / 场景', '选项与代价', '结算效果', '后继'],
           rows, [2.9, 3.5, 5.4, 2.7, 2.5],
           aligns=[WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT,
                   WD_ALIGN_PARAGRAPH.LEFT, WD_ALIGN_PARAGRAPH.LEFT],
           cap='表 A-1　剧情节点与选项对照表（29 个节点 / 79 个选项）', size=9)

body(doc, '六个结局节点（e1~e6）不参与选项表，其评级与触发条件见表 2-3，完整文案见代码 model/StoryData.ets 中的 ENDINGS 常量。')

# ---- 附录 B
h1(doc, '附录 B　运行方式与提交说明')
body(doc, '一、环境准备。安装 DevEco Studio 5.0 及以上版本，安装 HarmonyOS NEXT SDK（API 12）。')
body(doc, '二、导入工程。File → Open，选择作品根目录（含 build-profile.json5 的那一层，不是 entry 子目录）；等待 Sync 完成，确认无报错。')
body(doc, '三、运行。连接真机或启动 Phone 模拟器（API 12），在 DevEco 中完成自动签名，点击 Run，选择 entry 模块。')
body(doc, '四、目录说明。entry/src/main/ets 下分 model / service / components / pages / common 五个目录，与第 4 章模块表一一对应；资源置于 resources/base。')
body(doc, '五、改剧情。所有台词集中在 _build/story.py，改完执行 python _build/gen_ets.py 重出代码、python _build/build_docx.py 重出本文档，二者始终一致。')
body(doc, '六、说明。本作品为个人独立完成，不含第三方库；剧情为原创虚构作品，涉及聋人群体的描写旨在讨论沟通与转述的责任，不含任何指向现实个人或机构的影射。')

doc.save(OUTFILE)
print('saved:', OUTFILE)
