/*
 * 分支引擎：节点导航、选项过滤、结局判定
 * 规定：先结算效果，再跳转节点；该顺序不可调换。
 */
import { Choice, StoryNode, Ending } from '../model/StoryTypes';
import { GameState } from '../model/GameState';
import { EffectResolver } from './EffectResolver';
import { NODES, ENDINGS, ENDING_ORDER, START_NODE, findNode, findEnding } from '../model/StoryData';

export class StoryEngine {
  state: GameState = new GameState();
  /** 本次跳转是否进入了结局 */
  reachedEnding: boolean = false;
  endingId: string = '';

  startNew(): void {
    this.state.reset(START_NODE);
    this.reachedEnding = false;
    this.endingId = '';
    this.enterNode(START_NODE);
  }

  restore(nodeId: string, snapshot: GameState): void {
    this.state = snapshot;
    this.state.nodeId = nodeId;
    this.reachedEnding = findEnding(nodeId) !== undefined;
    this.endingId = this.reachedEnding ? nodeId : '';
  }

  current(): StoryNode {
    const n: StoryNode | undefined = findNode(this.state.nodeId);
    if (n === undefined) {
      // 数据异常时退回起点，保证不白屏
      const first: StoryNode | undefined = findNode(START_NODE);
      if (first !== undefined) {
        return first;
      }
      throw new Error('剧情数据缺失：' + this.state.nodeId);
    }
    return n;
  }

  /** 当前节点是否已被结局接管 */
  isEnding(): boolean {
    return findEnding(this.state.nodeId) !== undefined;
  }

  currentEnding(): Ending | undefined {
    return findEnding(this.state.nodeId);
  }

  /** 选项是否可选 */
  available(c: Choice): boolean {
    return EffectResolver.meet(c.req, this.state);
  }

  lockedReason(c: Choice): string {
    return EffectResolver.explain(c.req);
  }

  /** 处理一次选择，返回跳转后的节点 id */
  select(c: Choice): string {
    // 1. 先结算：场末节点读取的是结算后的值
    EffectResolver.applyAll(c.effects, this.state);

    // 2. 可信度归零即失去资格，优先于任何出口
    if (this.state.credit <= 0) {
      this.jump('e6');
      return this.state.nodeId;
    }

    // 3. 再跳转
    let next: string = c.next;
    if (StoryEngine.isEndingId(next)) {
      next = this.decideEnding(next);
    }
    this.jump(next);
    return this.state.nodeId;
  }

  static isEndingId(id: string): boolean {
    return ENDING_ORDER.indexOf(id) >= 0 || id === 'e6';
  }

  /**
   * 第七句出口判定：先尊重玩家所选，若该出口条件已不成立，
   * 则按固定顺序 e1 → e2 → e3 → e4 → e5 逐条判定，首个成立即生效。
   */
  decideEnding(target: string): string {
    if (this.endingAllowed(target)) {
      return target;
    }
    for (const id of ENDING_ORDER) {
      if (this.endingAllowed(id)) {
        return id;
      }
    }
    return 'e5';
  }

  endingAllowed(id: string): boolean {
    if (id === 'e1') {
      // 一字不差：需要法庭仍然肯听你的翻译
      return this.state.credit >= 45;
    }
    if (id === 'e2') {
      // 手语有方言：需要握住那条「方向」的证据
      return this.state.hasEvidence('slip') || this.state.hasEvidence('old_sign');
    }
    if (id === 'e3' || id === 'e4' || id === 'e5') {
      return true;
    }
    return false;
  }

  private jump(id: string): void {
    this.enterNode(id);
  }

  private enterNode(id: string): void {
    this.state.nodeId = id;
    const n: StoryNode | undefined = findNode(id);
    if (n !== undefined) {
      this.state.night = n.night;
      if (this.state.visited.indexOf(id) < 0) {
        this.state.visited.push(id);
      }
      this.reachedEnding = false;
      this.endingId = '';
      return;
    }
    if (findEnding(id) !== undefined) {
      this.reachedEnding = true;
      this.endingId = id;
      if (this.state.visited.indexOf(id) < 0) {
        this.state.visited.push(id);
      }
    }
  }

  /** 图鉴进度：已解锁结局数 */
  static unlockedCount(ids: string[]): number {
    let c: number = 0;
    for (const e of ENDINGS) {
      if (ids.indexOf(e.id) >= 0) {
        c++;
      }
    }
    return c;
  }
}
