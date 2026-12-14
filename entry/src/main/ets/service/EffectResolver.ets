/*
 * 效果结算与条件解析
 * 效果串：credit:+5 / credit:-8 / evidence:slip / trust.tang:+2 / silence:+1 / flag:promised
 * 条件串：credit>=45 / evidence:slip / flag:confessed / evidence>=3
 */
import { GameState } from '../model/GameState';
import { Theme } from '../common/Theme';

export class EffectResolver {

  static apply(effect: string, state: GameState): void {
    const parts: string[] = effect.split(':');
    const key: string = parts[0];

    if (key === 'credit') {
      // 形如 credit:-8
      const v: number = EffectResolver.toInt(parts[1]);
      state.credit = state.credit + v;
      state.clampCredit();
      return;
    }

    if (key === 'silence') {
      // 形如 silence:+1，只累计改写次数
      state.silence = state.silence + EffectResolver.toInt(parts[1]);
      return;
    }

    if (key === 'evidence') {
      state.addEvidence(parts[1]);
      return;
    }

    if (key.indexOf('trust.') === 0) {
      // 形如 trust.tang:+2
      const who: string = key.substring(6);
      const delta: number = EffectResolver.toInt(parts[1]);
      if (who === 'tang') {
        state.trustTang = state.trustTang + delta;
      } else if (who === 'lei') {
        state.trustLei = state.trustLei + delta;
      } else if (who === 'home') {
        state.trustHome = state.trustHome + delta;
      }
      return;
    }

    if (key === 'flag') {
      state.addFlag(parts[1]);
      return;
    }
  }

  static applyAll(effects: string[], state: GameState): void {
    for (const e of effects) {
      EffectResolver.apply(e, state);
    }
  }

  /** 判定条件是否成立；空串视为成立 */
  static meet(req: string, state: GameState): boolean {
    if (req === '') {
      return true;
    }

    if (req.indexOf('>=') > 0) {
      const left: string = req.substring(0, req.indexOf('>='));
      const need: number = EffectResolver.toInt(req.substring(req.indexOf('>=') + 2));
      if (left === 'credit') {
        return state.credit >= need;
      }
      if (left === 'silence') {
        return state.silence >= need;
      }
      if (left === 'trust.tang') {
        return state.trustTang >= need;
      }
      if (left === 'trust.lei') {
        return state.trustLei >= need;
      }
      if (left === 'trust.home') {
        return state.trustHome >= need;
      }
      if (left === 'evidence') {
        return state.evidence.length >= need;
      }
      return false;
    }

    if (req.indexOf('evidence:') === 0) {
      return state.hasEvidence(req.substring(9));
    }
    if (req.indexOf('flag:') === 0) {
      return state.hasFlag(req.substring(5));
    }
    return false;
  }

  /** 给玩家看的锁定原因 */
  static explain(req: string): string {
    if (req === '') {
      return '';
    }
    if (req.indexOf('credit>=') === 0) {
      return '你的可信度撑不到那一步';
    }
    if (req.indexOf('evidence:') === 0) {
      return '你手上还没有这条证据';
    }
    if (req.indexOf('flag:') === 0) {
      return '那一句话你还没说出口';
    }
    if (req.indexOf('trust.') === 0) {
      return '对方还不够信你';
    }
    if (req.indexOf('evidence>=') === 0) {
      return '你查到的东西还不够多';
    }
    return '条件未满足';
  }

  static toInt(s: string): number {
    let v: number = parseInt(s, 10);
    if (isNaN(v)) {
      v = 0;
    }
    return v;
  }
}
