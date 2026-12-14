/*
 * 档案室：自动存档 + 3 个手动存档位
 * 存 / 读 / 删均走 SaveService，写入采用伪原子提交。
 */
import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Theme } from '../common/Theme';
import { Session } from '../common/Session';
import { SaveSlotInfo } from '../model/StoryTypes';
import { SaveService, KEY_AUTO, SLOTS } from '../service/SaveService';

@Entry
@Component
struct ArchivePage {
  @State autoInfo: SaveSlotInfo | null = null;
  @State slotInfo: (SaveSlotInfo | null)[] = [null, null, null];
  @State hasProgress: boolean = false;
  private abilityCtx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    await SaveService.init(this.abilityCtx);
    this.autoInfo = await SaveService.info(KEY_AUTO);
    const list: (SaveSlotInfo | null)[] = [];
    for (const s of SLOTS) {
      list.push(await SaveService.info(s));
    }
    this.slotInfo = list;
    this.hasProgress = Session.engine.state.nodeId !== '';
  }

  private async readKey(key: string): Promise<void> {
    const gs = await SaveService.load(key);
    if (gs === null) {
      promptAction.showToast({ message: '这份存档读不出来' });
      return;
    }
    Session.engine.restore(gs.nodeId, gs);
    router.replaceUrl({ url: 'pages/GamePage', params: { mode: 'resume' } });
  }

  private async writeKey(key: string, index: number): Promise<void> {
    const ok: boolean = await SaveService.save(key, Session.engine.state);
    if (ok) {
      const arr: (SaveSlotInfo | null)[] = this.slotInfo.slice();
      arr[index] = await SaveService.info(key);
      this.slotInfo = arr;
      promptAction.showToast({ message: '已存入第 ' + (index + 1) + ' 格' });
    } else {
      promptAction.showToast({ message: '存档写入失败，请重试' });
    }
  }

  private async removeKey(key: string, index: number): Promise<void> {
    await SaveService.remove(key);
    const arr: (SaveSlotInfo | null)[] = this.slotInfo.slice();
    arr[index] = null;
    this.slotInfo = arr;
    promptAction.showToast({ message: '已删除' });
  }

  @Builder
  slotCard(info: SaveSlotInfo | null, index: number, key: string, title: string) {
    Column({ space: 8 }) {
      Row() {
        Text(title).fontSize(15).fontColor(Theme.PAPER)
        Blank()
        Text(info === null ? '空' : ('第 ' + info.night + ' 句 · 可信 ' + info.credit))
          .fontSize(Theme.MICRO)
          .fontColor(info === null ? '#5B6D76' : Theme.LAMP)
      }
      .width('100%')

      Text(info === null ? '这一格还是空的' : (info.nodeTitle + '　' + info.time))
        .fontSize(Theme.SMALL)
        .fontColor(info === null ? '#4A5C66' : Theme.FOG)
        .width('100%')

      Row({ space: 10 }) {
        Button('读取', { type: ButtonType.Normal })
          .layoutWeight(1)
          .height(36)
          .fontSize(13)
          .fontColor(info === null ? '#5B6D76' : Theme.PAPER)
          .backgroundColor('#2B3A42')
          .borderRadius(8)
          .enabled(info !== null)
          .onClick(() => {
            this.readKey(key);
          })
        Button('保存到此', { type: ButtonType.Normal })
          .layoutWeight(1)
          .height(36)
          .fontSize(13)
          .fontColor('#1A1A1A')
          .backgroundColor(Theme.LAMP)
          .borderRadius(8)
          .enabled(this.hasProgress)
          .onClick(() => {
            this.writeKey(key, index);
          })
        Button('删除', { type: ButtonType.Normal })
          .layoutWeight(1)
          .height(36)
          .fontSize(13)
          .fontColor('#C98A72')
          .backgroundColor('#202C33')
          .borderRadius(8)
          .enabled(info !== null)
          .onClick(() => {
            this.removeKey(key, index);
          })
      }
      .width('100%')
      .margin({ top: 6 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Theme.BG_CARD)
    .borderRadius(Theme.CARD_RADIUS)
  }

  build() {
    Column() {
      Row() {
        Text('‹ 返回')
          .fontSize(Theme.SMALL)
          .fontColor(Theme.FOG)
          .onClick(() => {
            router.back();
          })
        Blank()
        Text('档 案 室').fontSize(17).fontColor(Theme.PAPER).letterSpacing(3)
        Blank()
        Text('　').fontSize(Theme.SMALL)
      }
      .width('100%')
      .height(52)
      .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING })

      Scroll() {
        Column({ space: 14 }) {
          Text('自动存档')
            .fontSize(Theme.MICRO)
            .fontColor(Theme.FOG)
            .width('100%')
            .letterSpacing(2)
          this.slotCard(this.autoInfo, -1, KEY_AUTO, '最近一次作证')

          Text('手动存档')
            .fontSize(Theme.MICRO)
            .fontColor(Theme.FOG)
            .width('100%')
            .letterSpacing(2)
            .margin({ top: 8 })
          this.slotCard(this.slotInfo[0], 0, SLOTS[0], '第一格')
          this.slotCard(this.slotInfo[1], 1, SLOTS[1], '第二格')
          this.slotCard(this.slotInfo[2], 2, SLOTS[2], '第三格')

          Text('提示：自动存档在每一次跳转后覆盖，手动存档不会被自动覆盖。')
            .fontSize(Theme.MICRO)
            .fontColor('#4A5C66')
            .lineHeight(20)
            .width('100%')
            .margin({ top: 10, bottom: 30 })
        }
        .width('100%')
        .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING, top: 6 })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.BG)
  }
}
