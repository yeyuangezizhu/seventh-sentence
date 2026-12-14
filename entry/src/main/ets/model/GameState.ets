/*
 * 运行时状态：一次翻译的全部可变数据
 * 不包含文本，可被完整序列化进存档
 */
import { SaveSnapshot } from './StoryTypes';
import { Theme } from '../common/Theme';

export class GameState {
  nodeId: string = 'n1_entry';
  night: number = 1;
  /** 可信度：法庭与警方对你的信任。归零即失去翻译资格 */
  credit: number = Theme.CREDIT_START;
  /** 改写次数：你替别人改过多少句话，只累计，不显示数值 */
  silence: number = 0;
  evidence: string[] = [];
  flags: string[] = [];
  trustTang: number = 0;
  trustLei: number = 0;
  trustHome: number = 0;
  visited: string[] = [];

  reset(startNode: string): void {
    this.nodeId = startNode;
    this.night = 1;
    this.credit = Theme.CREDIT_START;
    this.silence = 0;
    this.evidence = [];
    this.flags = [];
    this.trustTang = 0;
    this.trustLei = 0;
    this.trustHome = 0;
    this.visited = [];
  }

  hasEvidence(key: string): boolean {
    return this.evidence.indexOf(key) >= 0;
  }

  hasFlag(key: string): boolean {
    return this.flags.indexOf(key) >= 0;
  }

  addEvidence(key: string): void {
    if (!this.hasEvidence(key)) {
      this.evidence.push(key);
    }
  }

  addFlag(key: string): void {
    if (!this.hasFlag(key)) {
      this.flags.push(key);
    }
  }

  clampCredit(): void {
    if (this.credit > Theme.CREDIT_MAX) {
      this.credit = Theme.CREDIT_MAX;
    }
    if (this.credit < Theme.CREDIT_MIN) {
      this.credit = Theme.CREDIT_MIN;
    }
  }

  toSnapshot(): SaveSnapshot {
    let s: SaveSnapshot = {
      nodeId: this.nodeId,
      night: this.night,
      credit: this.credit,
      silence: this.silence,
      evidence: this.evidence.slice(),
      flags: this.flags.slice(),
      trustTang: this.trustTang,
      trustLei: this.trustLei,
      trustHome: this.trustHome,
      visited: this.visited.slice()
    };
    return s;
  }

  loadFrom(s: SaveSnapshot): void {
    this.nodeId = s.nodeId;
    this.night = s.night;
    this.credit = s.credit;
    this.silence = s.silence;
    this.evidence = s.evidence ? s.evidence.slice() : [];
    this.flags = s.flags ? s.flags.slice() : [];
    this.trustTang = s.trustTang;
    this.trustLei = s.trustLei;
    this.trustHome = s.trustHome;
    this.visited = s.visited ? s.visited.slice() : [];
    this.clampCredit();
  }
}
