/*
 * 存档服务：首选项持久化 + 伪原子提交 + 版本校验
 * 键位：auto / slot_1 / slot_2 / slot_3 / gallery
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { SaveSnapshot, SaveSlotInfo } from '../model/StoryTypes';
import { GameState } from '../model/GameState';
import { findNode } from '../model/StoryData';

const STORE_NAME: string = 'seventh_sentence';
export const KEY_AUTO: string = 'auto';
export const KEY_GALLERY: string = 'gallery';
export const SLOTS: string[] = ['slot_1', 'slot_2', 'slot_3'];
const VERSION: string = '1.0';

interface RawSave {
  version: string;
  time: string;
  snapshot: SaveSnapshot;
}

export class SaveService {
  private static store: preferences.Preferences | null = null;

  static async init(context: common.UIAbilityContext): Promise<void> {
    if (SaveService.store === null) {
      SaveService.store = await preferences.getPreferences(context, STORE_NAME);
    }
  }

  private static async ensure(): Promise<preferences.Preferences> {
    if (SaveService.store === null) {
      throw new Error('SaveService 未初始化，请先在 EntryAbility.onCreate 中调用 init');
    }
    return SaveService.store;
  }

  private static now(): string {
    const d: Date = new Date();
    const mm: string = (d.getMonth() + 1).toString().padStart(2, '0');
    const dd: string = d.getDate().toString().padStart(2, '0');
    const hh: string = d.getHours().toString().padStart(2, '0');
    const mi: string = d.getMinutes().toString().padStart(2, '0');
    return mm + '-' + dd + ' ' + hh + ':' + mi;
  }

  /** 写存档：先写临时键 → 读回校验 → 提交正式键 → flush */
  static async save(key: string, state: GameState): Promise<boolean> {
    const store: preferences.Preferences = await SaveService.ensure();
    const raw: RawSave = {
      version: VERSION,
      time: SaveService.now(),
      snapshot: state.toSnapshot()
    };
    const text: string = JSON.stringify(raw);

    // 第一步：写临时键
    await store.put(key + '_tmp', text);
    await store.flush();

    // 第二步：读回校验
    const back: string = await store.get(key + '_tmp', '') as string;
    if (!SaveService.verify(back)) {
      await store.delete(key + '_tmp');
      return false;
    }

    // 第三步：提交
    await store.put(key, text);
    await store.delete(key + '_tmp');
    await store.flush();
    return true;
  }

  /** 校验：可解析、节点存在、可信度在合法区间 */
  static verify(text: string): boolean {
    if (text === '') {
      return false;
    }
    try {
      const raw: RawSave = JSON.parse(text) as RawSave;
      const s: SaveSnapshot = raw.snapshot;
      if (s === undefined || s.nodeId === undefined) {
        return false;
      }
      if (s.credit < 0 || s.credit > 100) {
        return false;
      }
      const n = findNode(s.nodeId);
      const isEnding: boolean = s.nodeId === 'e1' || s.nodeId === 'e2' || s.nodeId === 'e3'
        || s.nodeId === 'e4' || s.nodeId === 'e5' || s.nodeId === 'e6';
      if (n === undefined && !isEnding) {
        return false;
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static async load(key: string): Promise<GameState | null> {
    const store: preferences.Preferences = await SaveService.ensure();
    const text: string = await store.get(key, '') as string;
    if (!SaveService.verify(text)) {
      return null;
    }
    try {
      const raw: RawSave = JSON.parse(text) as RawSave;
      if (raw.version !== VERSION) {
        // 版本不一致：降级——保留可信度与证据，标记作废，节点回退到本句开头
        const gs: GameState = new GameState();
        gs.loadFrom(raw.snapshot);
        gs.flags = [];
        const n = findNode(raw.snapshot.nodeId);
        if (n !== undefined) {
          gs.nodeId = n.chapter ? n.id : raw.snapshot.nodeId;
        }
        return gs;
      }
      const gs2: GameState = new GameState();
      gs2.loadFrom(raw.snapshot);
      return gs2;
    } catch (e) {
      return null;
    }
  }

  static async info(key: string): Promise<SaveSlotInfo | null> {
    const store: preferences.Preferences = await SaveService.ensure();
    const text: string = await store.get(key, '') as string;
    if (!SaveService.verify(text)) {
      return null;
    }
    try {
      const raw: RawSave = JSON.parse(text) as RawSave;
      const n = findNode(raw.snapshot.nodeId);
      const info: SaveSlotInfo = {
        slot: key,
        nodeTitle: n === undefined ? '结局' : n.title,
        night: raw.snapshot.night,
        credit: raw.snapshot.credit,
        time: raw.time
      };
      return info;
    } catch (e) {
      return null;
    }
  }

  static async remove(key: string): Promise<void> {
    const store: preferences.Preferences = await SaveService.ensure();
    await store.delete(key);
    await store.flush();
  }

  static async hasSave(key: string): Promise<boolean> {
    const store: preferences.Preferences = await SaveService.ensure();
    const text: string = await store.get(key, '') as string;
    return SaveService.verify(text);
  }

  /* ---------------- 结局图鉴 ---------------- */

  static async loadGallery(): Promise<string[]> {
    const store: preferences.Preferences = await SaveService.ensure();
    const text: string = await store.get(KEY_GALLERY, '') as string;
    if (text === '') {
      return [];
    }
    try {
      const ids: string[] = JSON.parse(text) as string[];
      return ids;
    } catch (e) {
      return [];
    }
  }

  static async unlockEnding(id: string): Promise<void> {
    const ids: string[] = await SaveService.loadGallery();
    if (ids.indexOf(id) < 0) {
      ids.push(id);
      const store: preferences.Preferences = await SaveService.ensure();
      await store.put(KEY_GALLERY, JSON.stringify(ids));
      await store.flush();
    }
  }

  /** 清空全部进度，图鉴可选择性保留 */
  static async resetAll(keepGallery: boolean): Promise<void> {
    const store: preferences.Preferences = await SaveService.ensure();
    await store.delete(KEY_AUTO);
    for (const s of SLOTS) {
      await store.delete(s);
    }
    if (!keepGallery) {
      await store.delete(KEY_GALLERY);
    }
    await store.flush();
  }
}
