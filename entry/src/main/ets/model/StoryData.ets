/*
 * 剧情数据：由 _build/story.py 自动导出，请勿手工修改
 * 共 29 个节点、79 个选项、6 个结局
 */
import { Choice, StoryNode, Ending } from './StoryTypes';

export const START_NODE: string = 'n1_entry';

export const NODES: StoryNode[] = [
  {
    id: 'n1_entry',
    night: 1,
    title: '第一句 · 灯管在闪',
    place: '派出所笔录室',
    chapter: true,
    nightEnd: false,
    lines: [
      '笔录室没有窗。日光灯管坏了一支，每隔四秒闪一下，闪的时候，顾警官的脸会白一下。',
      '你把手放在桌面上，掌心朝上。这是手语翻译进场后的第一个动作，表示「我在，你可以开始」。工牌上写着你的名字：林晚。',
      '对面坐着一个二十二岁的女孩，短发，指甲剪得很短，剪到肉边。她看你一眼，又看你的手，然后抬起来——她不是在打招呼，她是在检查你会不会。',
      '顾警官说：开始吧。问她那天晚上看见了什么。',
    ],
    choices: [
      {
        id: 'n1_entry_c1',
        label: '一字一字地翻',
        detail: '她要的是准确，不是好听',
        next: 'n1_a',
        effects: [],
        req: ''
      },
      {
        id: 'n1_entry_c2',
        label: '先告诉她：我父母也是聋人',
        detail: '让她知道你不是外人',
        next: 'n1_b',
        effects: ['trust.tang:+2'],
        req: ''
      },
      {
        id: 'n1_entry_c3',
        label: '把问题问得软一点',
        detail: '快点拿到笔录，快点结案',
        next: 'n1_c',
        effects: ['silence:+1', 'credit:+3'],
        req: ''
      },
    ]
  },
  {
    id: 'n1_a',
    night: 1,
    title: '第一个手势',
    place: '笔录室',
    chapter: false,
    nightEnd: false,
    lines: [
      '她打得很慢，像在给你时间跟上来。',
      '「那天晚上，冲压机停了。我听见——」',
      '她停住。手指收回去，换了个动作：我看见。',
      '聋人不说「听见」。刚才那个手势是错的，是听人教给她的说法。她改口，是因为她知道坐在对面的人在等什么词。',
    ],
    choices: [
      {
        id: 'n1_a_c1',
        label: '照原样翻：她说她听见了',
        detail: '让他自己去琢磨这句话为什么别扭',
        next: 'n1_end',
        effects: ['evidence:heard'],
        req: ''
      },
      {
        id: 'n1_a_c2',
        label: '替她改成「看见」，不解释',
        detail: '省一个麻烦，少一次追问',
        next: 'n1_end',
        effects: ['silence:+1', 'flag:corrected'],
        req: ''
      },
      {
        id: 'n1_a_c3',
        label: '停下，问她为什么改',
        detail: '她改口的那半秒，比整段笔录都值钱',
        next: 'n1_end',
        effects: ['trust.tang:+1', 'evidence:slip'],
        req: ''
      },
    ]
  },
  {
    id: 'n1_b',
    night: 1,
    title: '同类',
    place: '笔录室',
    chapter: false,
    nightEnd: false,
    lines: [
      '你告诉她，你爸妈都是聋人。你六岁开始替他们打电话、跟房东吵架、在医院替他们解释哪里疼。',
      '她笑了，很快收住。她打：那你一定改过很多话。',
      '你没答。她的手指在桌面上敲了两下——聋人之间很轻的一种催促，意思是「我在等」。',
    ],
    choices: [
      {
        id: 'n1_b_c1',
        label: '承认：改过，很多',
        detail: '真话换来的信任最结实',
        next: 'n1_end',
        effects: ['trust.tang:+2', 'silence:+1'],
        req: ''
      },
      {
        id: 'n1_b_c2',
        label: '说：这次不会',
        detail: '一句你能兑现多久的承诺',
        next: 'n1_end',
        effects: ['trust.tang:+1', 'flag:promise'],
        req: ''
      },
      {
        id: 'n1_b_c3',
        label: '反问：你被改过吗',
        detail: '把球踢回去，看她怎么答',
        next: 'n1_end',
        effects: ['evidence:rewritten', 'trust.tang:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n1_c',
    night: 1,
    title: '软一点',
    place: '笔录室',
    chapter: false,
    nightEnd: false,
    lines: [
      '你把「那天晚上你看见了什么」翻成了「那天晚上，你还好吗」。',
      '阿棠看了你三秒。她读唇，读得比谁都准。她知道你改了。',
      '她还是答了，答得很短：不好。',
      '顾警官在本子上写：情绪不稳，表述不清。',
    ],
    choices: [
      {
        id: 'n1_c_c1',
        label: '继续软着问下去',
        detail: '笔录会很好看',
        next: 'n1_end',
        effects: ['silence:+2', 'credit:+4'],
        req: ''
      },
      {
        id: 'n1_c_c2',
        label: '改回来，重新问一遍',
        detail: '他会不高兴，她会记得',
        next: 'n1_end',
        effects: ['trust.tang:+1', 'credit:-3'],
        req: ''
      },
    ]
  },
  {
    id: 'n1_end',
    night: 1,
    title: '第一句 · 她的手指在抖',
    place: '派出所走廊',
    chapter: false,
    nightEnd: true,
    lines: [
      '笔录做完，顾警官合上本子，语气很松：「这案子没什么，就是工伤赔偿没谈拢。」',
      '阿棠没走。她站在走廊尽头等你，手里捏着一张纸，是印刷厂四月的排班表。',
      '四个名字被划掉了。划的笔迹很重，纸都戳破了。',
    ],
    choices: [
      {
        id: 'n1_end_c1',
        label: '收下那张排班表',
        detail: '这是第一份不写在笔录里的证词',
        next: 'n2_entry',
        effects: ['evidence:roster'],
        req: ''
      },
      {
        id: 'n1_end_c2',
        label: '让她自己留着',
        detail: '她已经被人拿走过太多东西',
        next: 'n2_entry',
        effects: ['trust.tang:-1', 'credit:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n2_entry',
    night: 2,
    title: '第二句 · 油墨味',
    place: '城西印刷厂',
    chapter: true,
    nightEnd: false,
    lines: [
      '厂子在城西，三层，招牌掉了两个字。车间里味道很重：油墨、机油，还有一种更甜的、说不清的东西。',
      '老雷四十八岁，手很大，指节上有洗不掉的黑。他见你进门就笑：「林老师是吧？我这人手语不太行，凑合。」',
      '他确实会一点。那点本事是三十年前跟一个聋人妻子学的。她走了以后，厂里就只剩他一个听人。',
    ],
    choices: [
      {
        id: 'n2_entry_c1',
        label: '让他带你看冲压机',
        detail: '出过事的地方，痕迹不会自己消失',
        next: 'n2_a',
        effects: ['evidence:press'],
        req: ''
      },
      {
        id: 'n2_entry_c2',
        label: '先问那四个被划掉的名字',
        detail: '排班表在他手里，他得解释',
        next: 'n2_b',
        effects: [],
        req: ''
      },
      {
        id: 'n2_entry_c3',
        label: '问他妻子',
        detail: '他手语的来处，就是他的话的破绽',
        next: 'n2_c',
        effects: ['trust.lei:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n2_a',
    night: 2,
    title: '冲压机',
    place: '车间',
    chapter: false,
    nightEnd: false,
    lines: [
      '机器是九十年代的，脚踏式，两只手同时按才会落模。防护栏上有一根钢筋被锯断过，焊口很新，新到还能闻见铁味。',
      '「去年修过。」老雷说。',
      '你蹲下去看那道焊缝。焊得歪，是外行焊的。地上有一小片暗色，被拖把擦过，但砖缝里还留着一线。',
    ],
    choices: [
      {
        id: 'n2_a_c1',
        label: '拍照存证',
        detail: '照片比人可靠',
        next: 'n2_end',
        effects: ['evidence:weld', 'credit:-2'],
        req: ''
      },
      {
        id: 'n2_a_c2',
        label: '问他：谁修的',
        detail: '四十多人的厂，谁会电焊',
        next: 'n2_end',
        effects: ['evidence:repair', 'trust.lei:-1'],
        req: ''
      },
      {
        id: 'n2_a_c3',
        label: '什么都不问，把焊口位置记在心里',
        detail: '他还没准备好回答',
        next: 'n2_end',
        effects: ['evidence:weld'],
        req: ''
      },
    ]
  },
  {
    id: 'n2_b',
    night: 2,
    title: '四个名字',
    place: '车间办公室',
    chapter: false,
    nightEnd: false,
    lines: [
      '他说得很快：「四个都是自己走的，都签了自愿离职。」',
      '四张纸推到你面前。签名的笔迹是同一个——但那个笔迹不是四个人的，是唐棠母亲的。她不识字，只会照着自己名字的样子画。',
      '一个人，替四个人，签了四份「自愿」。',
    ],
    choices: [
      {
        id: 'n2_b_c1',
        label: '指出签名不是本人的',
        detail: '一句话就能把四份纸变成证据',
        next: 'n2_end',
        effects: ['evidence:signature', 'trust.lei:-2', 'credit:+2'],
        req: ''
      },
      {
        id: 'n2_b_c2',
        label: '把四张纸收进包里',
        detail: '先拿到手，再谈真假',
        next: 'n2_end',
        effects: ['evidence:signature'],
        req: ''
      },
      {
        id: 'n2_b_c3',
        label: '替他圆过去，说这是家属代签',
        detail: '代签两个字，能盖住很多事',
        next: 'n2_end',
        effects: ['silence:+2', 'trust.lei:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n2_c',
    night: 2,
    title: '他的妻子',
    place: '车间办公室',
    chapter: false,
    nightEnd: false,
    lines: [
      '老雷把手在裤子上擦了两下。「她走了十一年了。」',
      '「走之前给我留了一张纸，写满了字。我一个字都看不懂。不是字的问题——那是她老家的手语，我学的不是那个。」',
      '他停很久。「我们吵了十年架。现在想想，其实一直在说两种话。」',
    ],
    choices: [
      {
        id: 'n2_c_c1',
        label: '请他找出那张纸',
        detail: '一张看不懂的纸，也许能看懂别的东西',
        next: 'n2_end',
        effects: ['evidence:paper', 'trust.lei:+1'],
        req: ''
      },
      {
        id: 'n2_c_c2',
        label: '问：那四个人，是不是也「两种话」',
        detail: '把话挑明，看他接不接得住',
        next: 'n2_end',
        effects: ['trust.lei:-1', 'silence:+1'],
        req: ''
      },
      {
        id: 'n2_c_c3',
        label: '沉默，把手放回膝上',
        detail: '有些话让他自己说完',
        next: 'n2_end',
        effects: ['trust.lei:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n2_end',
    night: 2,
    title: '第二句 · 别那么准',
    place: '厂门口',
    chapter: false,
    nightEnd: true,
    lines: [
      '送到门口，老雷忽然说：「林老师，你翻译的时候，能不能……别那么准。」',
      '他说完自己愣了一下，像被自己吓到，赶紧补了一句：「我瞎说的。」',
      '车间的冲压机在他身后响了一下，很沉。',
    ],
    choices: [
      {
        id: 'n2_end_c1',
        label: '答应他',
        detail: '他会松一口气，也会更依赖你',
        next: 'n3_entry',
        effects: ['silence:+2', 'trust.lei:+2'],
        req: ''
      },
      {
        id: 'n2_end_c2',
        label: '拒绝',
        detail: '你是翻译，不是他的嘴',
        next: 'n3_entry',
        effects: ['credit:+3', 'trust.lei:-1'],
        req: ''
      },
      {
        id: 'n2_end_c3',
        label: '反问：为什么',
        detail: '看他能不能说出口',
        next: 'n3_entry',
        effects: ['evidence:why', 'trust.lei:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n3_entry',
    night: 3,
    title: '第三句 · 拍手',
    place: '唐家',
    chapter: true,
    nightEnd: false,
    lines: [
      '唐家在老楼四层，楼道灯是声控的——但唐家没有声音。母女俩靠拍手让灯亮：一下是「我回来了」，两下是「开灯」。',
      '阿棠的母亲开门，先看你的嘴，再看你的手，然后把你拉进屋。她比阿棠矮一头，眼睛很亮，亮得让人不敢撒谎。',
      '她打：你是那个翻译。然后停顿了一下：你会不会改我们的话。',
    ],
    choices: [
      {
        id: 'n3_entry_c1',
        label: '会。但今天不改',
        detail: '半句真话，也是半句承诺',
        next: 'n3_a',
        effects: ['trust.home:+2', 'flag:promise2'],
        req: ''
      },
      {
        id: 'n3_entry_c2',
        label: '不会',
        detail: '这句你能一直做到吗',
        next: 'n3_a',
        effects: ['trust.home:+2'],
        req: ''
      },
      {
        id: 'n3_entry_c3',
        label: '我不知道',
        detail: '实话最省力，也最伤人',
        next: 'n3_b',
        effects: ['trust.home:+1', 'silence:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n3_a',
    night: 3,
    title: '她的房间',
    place: '阿棠的卧室',
    chapter: false,
    nightEnd: false,
    lines: [
      '房间很小，床头贴着一张厂里的合影。四个人站在冲压机前，都笑着，都把手举着——那是聋人的「一起」。',
      '抽屉里有一叠信。寄件地址都是「临水康复中心」，收件人是那四个名字。每一封都被拆开过，里面是空的。',
      '四封信，四个空信封。有人看过，又原样放回去。',
    ],
    choices: [
      {
        id: 'n3_a_c1',
        label: '拿走一封',
        detail: '空信封也是证据，前提是能说清它为什么是空的',
        next: 'n3_end',
        effects: ['evidence:letter', 'credit:-3'],
        req: ''
      },
      {
        id: 'n3_a_c2',
        label: '拿去问母亲',
        detail: '她知道谁是寄件人',
        next: 'n3_end',
        effects: ['evidence:letter', 'trust.home:-1'],
        req: ''
      },
      {
        id: 'n3_a_c3',
        label: '数一数被拆开的封口',
        detail: '拆得整齐，是同一个人的手',
        next: 'n3_end',
        effects: ['evidence:letter'],
        req: ''
      },
    ]
  },
  {
    id: 'n3_b',
    night: 3,
    title: '母亲的手',
    place: '客厅',
    chapter: false,
    nightEnd: false,
    lines: [
      '母亲说：「她们去治病了。治好了就回来。」',
      '她打「治病」的时候，用的是很旧的一个手势——掌心向下压，压两下。那是三十年前的说法，现在已经没人这么用了。',
      '一个不识字的聋人，从哪儿学来一个三十年前的手势？',
    ],
    choices: [
      {
        id: 'n3_b_c1',
        label: '追问那个手势',
        detail: '她会被问住，或者被问哭',
        next: 'n3_end',
        effects: ['evidence:old_sign', 'trust.home:-1'],
        req: ''
      },
      {
        id: 'n3_b_c2',
        label: '不追问，握住她的手',
        detail: '先让她知道你不是来抢人的',
        next: 'n3_end',
        effects: ['trust.home:+2'],
        req: ''
      },
      {
        id: 'n3_b_c3',
        label: '打开手机录音',
        detail: '录下她自己说的话，将来能救她',
        next: 'n3_end',
        effects: ['evidence:record', 'silence:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n3_end',
    night: 3,
    title: '第三句 · 黑暗里的钥匙',
    place: '楼道',
    chapter: false,
    nightEnd: true,
    lines: [
      '下楼时声控灯没亮。母亲在黑暗里拉住你的手腕，把一样东西塞进你掌心：一枚钥匙，很小，铜的，磨得很亮。',
      '她打：厂的。后门。',
      '然后她放开手，拍了一下掌。灯亮了。她的脸上什么都没有。',
    ],
    choices: [
      {
        id: 'n3_end_c1',
        label: '收下钥匙',
        detail: '她把自己的退路交给了你',
        next: 'n4_entry',
        effects: ['evidence:key'],
        req: ''
      },
      {
        id: 'n3_end_c2',
        label: '还给她',
        detail: '她已经没有别的东西可给了',
        next: 'n4_entry',
        effects: ['trust.home:+1', 'credit:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n4_entry',
    night: 4,
    title: '第四句 · 六十七万',
    place: '市二院档案室',
    chapter: true,
    nightEnd: false,
    lines: [
      '四份工伤记录，日期集中在去年三月到五月。伤情一栏写着：右手三指离断、左耳鼓膜穿孔、腰椎压缩性骨折、抑郁状态。',
      '但职业一栏全是「无」。缴费方式那一栏，也全是「自费」。',
      '顾警官在旁边说：「这些都是旧账，跟失踪没关系。」',
    ],
    choices: [
      {
        id: 'n4_entry_c1',
        label: '查这四份是谁交的钱',
        detail: '账目比口供老实',
        next: 'n4_a',
        effects: ['evidence:payer'],
        req: ''
      },
      {
        id: 'n4_entry_c2',
        label: '查她们出院以后去了哪',
        detail: '出院记录最后一行一定有地址',
        next: 'n4_b',
        effects: ['evidence:address'],
        req: ''
      },
      {
        id: 'n4_entry_c3',
        label: '背着顾警官，把四份全部复印',
        detail: '从这一刻起，你不再只是翻译',
        next: 'n4_c',
        effects: ['evidence:copies', 'credit:-3'],
        req: ''
      },
    ]
  },
  {
    id: 'n4_a',
    night: 4,
    title: '缴费人',
    place: '档案室',
    chapter: false,
    nightEnd: false,
    lines: [
      '缴费人签名：雷建国。四份，全是他。',
      '金额加起来六十七万。一个三层小厂，一年的利润，大概就是这个数。',
      '你想起他说「别那么准」时的表情。他不是在求你放过他，他是在求你放过一个已经快撑不住的人。',
    ],
    choices: [
      {
        id: 'n4_a_c1',
        label: '把账单收好',
        detail: '钱能解释很多事，但解释不了四封信',
        next: 'n4_end',
        effects: ['evidence:bill'],
        req: ''
      },
      {
        id: 'n4_a_c2',
        label: '算一下厂子还剩多少',
        detail: '把善心和算术放在一张纸上',
        next: 'n4_end',
        effects: ['evidence:math', 'silence:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n4_b',
    night: 4,
    title: '出院去向',
    place: '档案室',
    chapter: false,
    nightEnd: false,
    lines: [
      '四份出院记录，最后一行统一写着：「转临水康复中心继续治疗。」',
      '临水在同省，两小时车程。你查了地图——那个地址在一片工业园里，门牌号是空的。',
      '你打过去，接线员说：「探视需要家属同意，也需要预约。」',
    ],
    choices: [
      {
        id: 'n4_b_c1',
        label: '记下地址和电话',
        detail: '先去一趟，比打十个电话有用',
        next: 'n4_end',
        effects: ['evidence:address'],
        req: ''
      },
      {
        id: 'n4_b_c2',
        label: '追问：她们现在叫什么名字',
        detail: '一个名字，就能证明她还活着',
        next: 'n4_end',
        effects: ['evidence:name', 'credit:-1'],
        req: ''
      },
    ]
  },
  {
    id: 'n4_c',
    night: 4,
    title: '复印机',
    place: '走廊',
    chapter: false,
    nightEnd: false,
    lines: [
      '复印机在走廊尽头，灯一闪一闪。顾警官在打电话，声音很大，说「这案子结了结了」。',
      '纸出来的时候是热的。你把它塞进包里，手在抖——不是怕，是知道从这一刻起，你说的话不再是别人的话了。',
    ],
    choices: [
      {
        id: 'n4_c_c1',
        label: '把四月的排班表也复印一张',
        detail: '两份纸放在一起，缺口就露出来了',
        next: 'n4_end',
        effects: ['evidence:roster2'],
        req: ''
      },
      {
        id: 'n4_c_c2',
        label: '停手，把纸放回去',
        detail: '还来得及只当一个翻译',
        next: 'n4_end',
        effects: ['credit:+3', 'flag:backed_off'],
        req: ''
      },
    ]
  },
  {
    id: 'n4_end',
    night: 4,
    title: '第四句 · 横着排的数',
    place: '医院门口',
    chapter: false,
    nightEnd: true,
    lines: [
      '六十七万。一个厂一年的利润。四个人。',
      '你把这几个数写在纸上，横着排开。它们中间不需要任何解释，谁看都懂。',
      '懂的那一刻，你同时懂了另一件事：她们不是被谁杀掉的，是被算掉的。',
    ],
    choices: [
      {
        id: 'n4_end_c1',
        label: '坐两小时车，去临水',
        detail: '去看一眼，哪怕只看一眼',
        next: 'n5_entry',
        effects: ['flag:go_lin'],
        req: ''
      },
      {
        id: 'n4_end_c2',
        label: '回派出所，跟顾警官摊牌',
        detail: '先让办案的人知道',
        next: 'n5_entry',
        effects: ['credit:+2', 'flag:told_police'],
        req: ''
      },
    ]
  },
  {
    id: 'n5_entry',
    night: 5,
    title: '第五句 · 白墙',
    place: '临水康复中心',
    chapter: true,
    nightEnd: false,
    lines: [
      '楼是新的，白墙，铁门，门口挂一块牌子：「临水康复中心 · 语言功能重建科」。',
      '接待你的赵主任很客气，说话像在念稿：「探视需要家属同意，也需要预约。」',
      '你说你是翻译，代表家属。他问：「哪一位家属？」',
      '这个问题问得很轻，但它决定了你接下来能看见什么。',
    ],
    choices: [
      {
        id: 'n5_entry_c1',
        label: '说是唐棠的姐姐',
        detail: '一个假身份，换一次见面',
        next: 'n5_a',
        effects: ['silence:+1', 'credit:-2'],
        req: ''
      },
      {
        id: 'n5_entry_c2',
        label: '把那四封空信放在桌上',
        detail: '空信封比任何身份都难解释',
        next: 'n5_b',
        effects: ['evidence:letters', 'credit:+2'],
        req: ''
      },
      {
        id: 'n5_entry_c3',
        label: '直接问：那四个人还活着吗',
        detail: '把话挑到最硬的地方',
        next: 'n5_a',
        effects: ['credit:-3', 'evidence:alive'],
        req: ''
      },
    ]
  },
  {
    id: 'n5_a',
    night: 5,
    title: '玻璃后面',
    place: '会谈室',
    chapter: false,
    nightEnd: false,
    lines: [
      '他终于让你进了一间会谈室。玻璃后面坐着一个人——第四个名字，姓周，四十岁上下，短发，穿统一的浅灰衣服。',
      '她看见你，眼睛动了一下，把手抬起来。不是打招呼，是打手语。很快，很急：',
      '「她们不让我们——」',
      '旁边的护工上前一步，把她的手按下去。赵主任说：「她状态不稳定，别刺激她。」',
    ],
    choices: [
      {
        id: 'n5_a_c1',
        label: '逐字翻给赵主任听',
        detail: '让在场所有人都听见她说了一半的那句',
        next: 'n5_end',
        effects: ['evidence:testimony', 'credit:-2'],
        req: ''
      },
      {
        id: 'n5_a_c2',
        label: '只看，把她打的每个动作记住',
        detail: '有些证词不需要观众',
        next: 'n5_end',
        effects: ['evidence:testimony', 'silence:+1'],
        req: ''
      },
      {
        id: 'n5_a_c3',
        label: '打断她，只问：你还好吗',
        detail: '她需要的不一定是记者',
        next: 'n5_end',
        effects: ['trust.zhou:+1', 'credit:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n5_b',
    night: 5,
    title: '一份协议',
    place: '办公室',
    chapter: false,
    nightEnd: false,
    lines: [
      '赵主任的桌上摊着一份《委托照护协议》。甲方雷建国，乙方本中心，附一张四人名单。',
      '监护关系一栏写着「家属同意」。四个签名，还是那个笔迹——唐棠母亲照着自己的名字，一笔一笔画出来的。',
      '协议第三页有一行小字：「服务期内，家属不再行使探视权。」',
    ],
    choices: [
      {
        id: 'n5_b_c1',
        label: '拍下协议第三页',
        detail: '那一行小字，是全案最短的一句话',
        next: 'n5_end',
        effects: ['evidence:agreement'],
        req: ''
      },
      {
        id: 'n5_b_c2',
        label: '问他：家属真的同意了吗',
        detail: '他答得越顺，越不像真的',
        next: 'n5_end',
        effects: ['evidence:agreement', 'credit:-1'],
        req: ''
      },
      {
        id: 'n5_b_c3',
        label: '问他：这样的协议，你一年签几份',
        detail: '一个人的生意，还是一群人的',
        next: 'n5_end',
        effects: ['evidence:industry', 'silence:+2'],
        req: ''
      },
    ]
  },
  {
    id: 'n5_end',
    night: 5,
    title: '第五句 · 别告诉我妈',
    place: '门口',
    chapter: false,
    nightEnd: true,
    lines: [
      '你要走的时候，周姐在玻璃后面又打了一遍。这次很慢，怕你看不清：',
      '「别告诉他们。我妈还以为我在治病。」',
      '她的手放下去，很轻。像放下一件怕摔的东西。',
    ],
    choices: [
      {
        id: 'n5_end_c1',
        label: '答应她',
        detail: '这一句，你会替她译一辈子',
        next: 'n6_entry',
        effects: ['silence:+2', 'trust.zhou:+2', 'flag:promised_zhou'],
        req: ''
      },
      {
        id: 'n5_end_c2',
        label: '不答应',
        detail: '不答应，才有机会把她带出来',
        next: 'n6_entry',
        effects: ['credit:+2', 'trust.zhou:-1'],
        req: ''
      },
    ]
  },
  {
    id: 'n6_entry',
    night: 6,
    title: '第六句 · 两份笔录',
    place: '派出所',
    chapter: true,
    nightEnd: false,
    lines: [
      '顾警官把卷宗摊开，指着阿棠的笔录：「她说的和老板说的，差得太远。你是翻译，你告诉我，谁在撒谎。」',
      '桌上并排放着两份文件：一份是阿棠那天晚上的原话，一份是你翻给他的版本。',
      '他问完就低头翻页，没看你。他知道这两份东西不一样，他只是想听你怎么说。',
    ],
    choices: [
      {
        id: 'n6_entry_c1',
        label: '承认：我改过一句',
        detail: '一句话，换一个还能继续站在证人边上的资格',
        next: 'n6_a',
        effects: ['credit:+3', 'flag:confessed'],
        req: ''
      },
      {
        id: 'n6_entry_c2',
        label: '否认',
        detail: '没人能证明，除了那台录音机',
        next: 'n6_b',
        effects: ['credit:-4', 'silence:+2'],
        req: ''
      },
      {
        id: 'n6_entry_c3',
        label: '反问他：四个人以外，你问过谁',
        detail: '把问题掉个头',
        next: 'n6_c',
        effects: ['credit:+1', 'evidence:witness'],
        req: ''
      },
    ]
  },
  {
    id: 'n6_a',
    night: 6,
    title: '第三行',
    place: '派出所',
    chapter: false,
    nightEnd: false,
    lines: [
      '你指出第三行。原文是「他们把周姐带走了」，你翻成了「周姐自己走了」。',
      '顾警官看了很久，把笔放下：「为什么。」',
      '笔尖在纸上留了一个很小的墨点，慢慢洇开。',
    ],
    choices: [
      {
        id: 'n6_a_c1',
        label: '因为当时我想快点结案',
        detail: '实话，但不好听',
        next: 'n6_end',
        effects: ['credit:+3'],
        req: ''
      },
      {
        id: 'n6_a_c2',
        label: '因为她母亲就在门外',
        detail: '实话，更难听',
        next: 'n6_end',
        effects: ['credit:+2', 'trust.home:+1'],
        req: ''
      },
      {
        id: 'n6_a_c3',
        label: '因为我习惯了',
        detail: '二十年，替人圆了太多句话',
        next: 'n6_end',
        effects: ['silence:+1', 'credit:+4'],
        req: ''
      },
    ]
  },
  {
    id: 'n6_b',
    night: 6,
    title: '录音',
    place: '派出所',
    chapter: false,
    nightEnd: false,
    lines: [
      '「我没改过。」你说。',
      '顾警官没说话，把一台录音笔推到桌子中间，按下播放。',
      '里面是你的声音，很轻，很清楚：「周姐自己走了。」',
      '房间里安静得能听见电流声。他看着你，等你自己把自己说破。',
    ],
    choices: [
      {
        id: 'n6_b_c1',
        label: '改口，承认',
        detail: '晚一步的诚实，还值多少',
        next: 'n6_end',
        effects: ['credit:+1', 'flag:late_confess'],
        req: ''
      },
      {
        id: 'n6_b_c2',
        label: '说那是她本人的意思，我只是顺着说',
        detail: '一个听人替聋人「顺着说」，说了二十年',
        next: 'n6_end',
        effects: ['silence:+3', 'credit:-2'],
        req: ''
      },
    ]
  },
  {
    id: 'n6_c',
    night: 6,
    title: '没问过的人',
    place: '派出所',
    chapter: false,
    nightEnd: false,
    lines: [
      '「四个人以外，你问过谁？」你说，「她们的父母、同车间的工人、写协议的赵主任。」',
      '他沉默了一会儿：「这个案子，本来是走程序的。」',
      '「走程序的人，也需要一个能听懂的人。」你说。',
      '他没接话。他把卷宗合上，又打开，又合上。',
    ],
    choices: [
      {
        id: 'n6_c_c1',
        label: '告诉他周姐还活着',
        detail: '一句话，能把案子从「失踪」改成「非法拘禁」',
        next: 'n6_end',
        effects: ['evidence:alive2', 'credit:+2'],
        req: ''
      },
      {
        id: 'n6_c_c2',
        label: '告诉他：四十多个人会失业',
        detail: '这是他的顾虑，也是你的',
        next: 'n6_end',
        effects: ['flag:jobs', 'credit:+1'],
        req: ''
      },
    ]
  },
  {
    id: 'n6_end',
    night: 6,
    title: '第六句 · 七句话',
    place: '派出所门口',
    chapter: false,
    nightEnd: true,
    lines: [
      '预审定在周五。阿棠一共要说七句话，七句都要你翻。',
      '顾警官送你到门口，最后说：「林老师，这案子要是翻过来，厂子就完了。四十多个人，全是聋的，除了这厂，没人要他们。」',
      '他说的是实话。这大概是整件事里最难翻的一句。',
    ],
    choices: [
      {
        id: 'n6_end_c1',
        label: '说：那也是她们要的真相',
        detail: '把这句话原样翻回去',
        next: 'n7_entry',
        effects: ['credit:+2', 'flag:firm'],
        req: ''
      },
      {
        id: 'n6_end_c2',
        label: '沉默',
        detail: '沉默在翻译里也是一种译文',
        next: 'n7_entry',
        effects: ['silence:+2'],
        req: ''
      },
      {
        id: 'n6_end_c3',
        label: '问：那四个人，谁问过她们要什么',
        detail: '把最难的句子交还给他',
        next: 'n7_entry',
        effects: ['credit:+3', 'evidence:last'],
        req: ''
      },
    ]
  },
  {
    id: 'n7_entry',
    night: 7,
    title: '第七句 · 掌心朝上',
    place: '法庭',
    chapter: true,
    nightEnd: false,
    lines: [
      '法庭很小。旁听席坐着十一个人：四个家庭，厂里的工人，老雷，赵主任，还有阿棠的母亲。',
      '阿棠坐在证人席上，把手放在桌面上，掌心朝上。那是「我准备好了」。',
      '你站在她侧面，站得比平时近半步。庭上安静下来，所有人的眼睛都在你的手上。',
      '第七句还没开始。你已经知道它是什么了。',
    ],
    choices: [
      {
        id: 'n7_entry_c1',
        label: '一字不差，把七句全部翻完',
        detail: '不再改一个字，包括那句会毁掉一个厂的',
        next: 'e1',
        effects: [],
        req: 'credit>=45'
      },
      {
        id: 'n7_entry_c2',
        label: '在第七句，把「方言」这件事翻出来',
        detail: '把翻译本身变成证据',
        next: 'e2',
        effects: [],
        req: 'evidence:slip'
      },
      {
        id: 'n7_entry_c3',
        label: '替阿棠把第七句改回来，保住厂子',
        detail: '一句谎，四十个饭碗',
        next: 'e3',
        effects: [],
        req: ''
      },
      {
        id: 'n7_entry_c4',
        label: '把全部材料交给顾警官，然后离场',
        detail: '把判断交还给制度',
        next: 'e4',
        effects: [],
        req: ''
      },
      {
        id: 'n7_entry_c5',
        label: '站起来，说「我翻译不了」',
        detail: '这是你唯一能说的真话',
        next: 'e5',
        effects: [],
        req: ''
      },
    ]
  },
];

export const ENDINGS: Ending[] = [
  {
    id: 'e1',
    grade: 'S',
    title: '一字不差',
    subtitle: '结局一 · 把七句话原样交出去',
    lines: [
      '你把七句话一句一句翻完，中间没有停过。第七句是：「他们把周姐带走了，我看见了，我没有拦住。」',
      '庭上安静了很久。旁听席上，阿棠的母亲把手放在胸口，一下一下地按——那是她自己的手语，没有人替她翻译，也不需要。',
      '判决下来：四人系被非法限制人身自由，责令立即返乡。厂子被罚了三十七万，停业整顿。',
      '老雷在厂门口坐了一夜。第二天早上，他把那道焊口重新焊了一遍，焊得很正。',
      '四十多个工人，有一半走了。走之前，他们在车间拍了一张合影，都把手举着。',
      '阿棠最后对你打了一句「谢谢」。你没翻。你哭了，说不出话。',
      '那天晚上你回家，母亲问你今天怎么样。你打：我没事。这一次，是真的。',
    ],
    epilogue: '「一字不差」结局：真相全部交出，代价由一个厂和四十个人承担。评级最高，但它并不轻松——这是全作里唯一一个「你什么都没改」的结局。'
  },
  {
    id: 'e2',
    grade: 'S',
    title: '手语有方言',
    subtitle: '结局二 · 把翻译本身变成证据',
    lines: [
      '第七句开始之前，你向法庭申请补充陈述。',
      '你说：本地手语里，「走」和「被带走」是同一个手势，只差一个方向——掌心向外是走，掌心向内是被带走。',
      '你说：第一场笔录里，阿棠打的是掌心向内。我翻成了「走」。我改的不是一个词，是一个方向。',
      '法庭请了省特教学校的老师当庭演示。两个手势，一内一外，差了不到十厘米，差了四个人七个月。',
      '案子翻了。不仅如此——判决书里多了一条建议：涉及聋人的笔录，必须有两名翻译交叉核对，并全程录像。',
      '这条建议后来写进了市里的办案规范。你们管它叫「第七句规则」。',
      '阿棠在法庭门口等你。她打：以后他们改不了我们的话了。',
      '你打：改不了。你打得很慢，很准。',
    ],
    epilogue: '「手语有方言」结局：唯一一个把制度改掉的结局。你没有替任何人伸张正义，你只是证明了一件事——翻译也会说谎，而谎言可以被量出来。'
  },
  {
    id: 'e3',
    grade: 'A',
    title: '第八个翻译',
    subtitle: '结局三 · 一句谎，四十个饭碗',
    lines: [
      '第七句，你把「他们带走了她」翻成了「她自己走的」。',
      '和阿棠那天晚上说的一模一样的意思，只是换了方向。庭上没有一个人怀疑。',
      '案子按「自愿离职」结了。厂子保住了，四十多个人的饭碗保住了。四个人还在临水，还在「治疗」。',
      '三个月后，厂里招了一个新的手语翻译，二十二岁，刚从特教学校毕业。老雷让她坐在你原来的位置上。',
      '你带她熟悉车间。她站在冲压机前，把手举起来，问：「这台机器，安全吗？」',
      '你说：安全。',
      '她信了。她把手放下去，开始记笔记。你看着她，想起自己第一次举手的样子。',
    ],
    epilogue: '「第八个翻译」结局：你成了这条链条上最新的一环。没有受害者，没有凶手，只有一个人替下一个人把话说圆。'
  },
  {
    id: 'e4',
    grade: 'B',
    title: '静默卷宗',
    subtitle: '结局四 · 编号 07-4',
    lines: [
      '开庭前一天，你把四个档案袋交给顾警官：工伤记录、缴费单、排班表、照护协议。',
      '然后你申请退出本案，理由是「与证人存在私人关系，可能影响翻译中立」。这个理由是真的，只是不完整。',
      '案子后来怎么判的，你没有去听。',
      '卷宗封存，编号 07-4。你在另一个城市继续做翻译。法庭、医院、派出所，一天三场，按小时收费。',
      '四年后，有个听人法官问你：「你确定她说的就是这个意思吗？」',
      '你说：确定。',
      '你说得很稳。你已经很久没有手抖过了。',
    ],
    epilogue: '「静默卷宗」结局：你把判断交给制度，制度把它放进柜子。你保住了职业，也保住了那份「确定」的口气。'
  },
  {
    id: 'e5',
    grade: 'C',
    title: '我没事',
    subtitle: '结局五 · 我翻译不了',
    lines: [
      '你站起来，说了三个字：我翻译不了。',
      '法庭延期。阿棠没有被采信，四个人的案子重新变成「失踪」。',
      '她被母亲领回家。走到门口，她回头看你，把手抬起来，又放下了。她什么都没打。',
      '你回到家。母亲坐在灯下等你，问你今天怎么样。',
      '你打：我没事。',
      '你打得很准。二十年来，你替她译过无数次这三个字，这一次，你替自己译。',
    ],
    epilogue: '「我没事」结局：你退出了。这个结局里没有坏人得逞，只有一个年轻人发现，自己一直用来安慰别人的那句话，原来也可以用来骗自己。'
  },
  {
    id: 'e6',
    grade: 'C',
    title: '失语',
    subtitle: '失败结局 · 可信度归零',
    lines: [
      '没人再让你翻东西了。',
      '预审换了翻译，是个四十多岁的男人，翻得又快又顺，顾警官很满意。',
      '你坐在派出所走廊的塑料椅上，看他把阿棠的手势一句句念出来，每一句都比原话短一点，圆一点。',
      '阿棠忽然抬头，隔着玻璃看见你。她把手抬起来，打了一个很慢的动作——',
      '「你也改过。」',
      '你点点头。你连点头都觉得是在翻译。',
    ],
    epilogue: '「失语」结局：可信度跌到零时触发。你被取消资格，而这个世界并不缺翻译——它缺的是肯把话说全的人。'
  },
];

export const ENDING_ORDER: string[] = ['e1', 'e2', 'e3', 'e4', 'e5', 'e6'];

export function findNode(id: string): StoryNode | undefined {
  for (const n of NODES) {
    if (n.id === id) {
      return n;
    }
  }
  return undefined;
}

export function findEnding(id: string): Ending | undefined {
  for (const e of ENDINGS) {
    if (e.id === id) {
      return e;
    }
  }
  return undefined;
}
