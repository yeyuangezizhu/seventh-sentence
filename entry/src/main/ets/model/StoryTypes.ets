/*
 * 数据结构定义：剧情节点、选项、结局
 * 与《软件需求说明书》表 4-3 一致
 */

/** 一个选项 */
export interface Choice {
  id: string;
  label: string;      // 主文案：这一次，你怎么翻
  detail: string;     // 小字：代价或理由
  next: string;       // 后继节点 id
  effects: string[];  // 效果串，如 'credit:-8' / 'evidence:slip' / 'trust.tang:+1' / 'silence:+1'
  req: string;        // 条件串，空字符串表示无条件
}

/** 一个剧情节点 */
export interface StoryNode {
  id: string;
  night: number;      // 第几场（对应第 N 句证词）
  title: string;
  place: string;
  chapter: boolean;   // 是否为某一场的开场
  nightEnd: boolean;  // 是否为场末节点
  lines: string[];
  choices: Choice[];
}

/** 一个结局 */
export interface Ending {
  id: string;
  grade: string;
  title: string;
  subtitle: string;
  epilogue: string;
  lines: string[];
}

/** 存档快照：只存「状态」，不存台词 */
export interface SaveSnapshot {
  nodeId: string;
  night: number;
  credit: number;
  silence: number;
  evidence: string[];
  flags: string[];
  trustTang: number;
  trustLei: number;
  trustHome: number;
  visited: string[];
}

/** 存档位元信息 */
export interface SaveSlotInfo {
  slot: string;
  nodeTitle: string;
  night: number;
  credit: number;
  time: string;
}
