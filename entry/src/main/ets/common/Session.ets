/*
 * 会话级单例：引擎、图鉴缓存、当前存档键
 * 页面之间通过它共享状态，避免反复压栈与重复初始化。
 */
import { StoryEngine } from '../service/StoryEngine';

export class Session {
  static engine: StoryEngine = new StoryEngine();
  static gallery: string[] = [];
  static pendingLoad: string = '';   // 首页 → 剧情页：要读取的存档键

  /** 阿拉伯数字转中文，用于「第 X 句」 */
  static cnNum(n: number): string {
    const map: string[] = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九', '十'];
    if (n >= 0 && n <= 10) {
      return map[n];
    }
    return n.toString();
  }
}
