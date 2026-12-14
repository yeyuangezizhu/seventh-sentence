/*
 * 结局图鉴：已解锁显示全文，未解锁显示剪影
 * 图鉴独立存储，重置进度不清空。
 */
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Theme } from '../common/Theme';
import { Session } from '../common/Session';
import { Ending } from '../model/StoryTypes';
import { ENDINGS } from '../model/StoryData';
import { SaveService } from '../service/SaveService';

@Entry
@Component
struct GalleryPage {
  @State unlocked: string[] = [];
  @State expanded: string = '';
  private abilityCtx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    await SaveService.init(this.abilityCtx);
    this.unlocked = await SaveService.loadGallery();
    Session.gallery = this.unlocked;
  }

  private isUnlocked(id: string): boolean {
    return this.unlocked.indexOf(id) >= 0;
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
        Text('结 局 图 鉴').fontSize(17).fontColor(Theme.PAPER).letterSpacing(3)
        Blank()
        Text(this.unlocked.length + ' / 6')
          .fontSize(Theme.SMALL)
          .fontColor(Theme.LAMP)
      }
      .width('100%')
      .height(52)
      .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING })

      Scroll() {
        Column({ space: 12 }) {
          ForEach(ENDINGS, (e: Ending) => {
            Column({ space: 10 }) {
              Row() {
                Text(e.grade)
                  .fontSize(Theme.SMALL)
                  .fontColor(this.isUnlocked(e.id) ? '#1A1A1A' : '#4A5C66')
                  .backgroundColor(this.isUnlocked(e.id) ? Theme.LAMP : '#202C33')
                  .borderRadius(4)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                Text(this.isUnlocked(e.id) ? e.title : '未 解 锁')
                  .fontSize(16)
                  .fontColor(this.isUnlocked(e.id) ? Theme.PAPER : '#3F5058')
                  .margin({ left: 10 })
                Blank()
                Text(this.isUnlocked(e.id) ? (this.expanded === e.id ? '收起' : '展开') : '—')
                  .fontSize(Theme.MICRO)
                  .fontColor(Theme.FOG)
              }
              .width('100%')

              Text(this.isUnlocked(e.id) ? e.subtitle : '这一页还没写下')
                .fontSize(Theme.SMALL)
                .fontColor(this.isUnlocked(e.id) ? Theme.FOG : '#3F5058')
                .width('100%')

              if (this.isUnlocked(e.id) && this.expanded === e.id) {
                Text(e.lines.join('\n\n'))
                  .fontSize(15)
                  .lineHeight(27)
                  .fontColor(Theme.PAPER)
                  .width('100%')
                Text(e.epilogue)
                  .fontSize(Theme.SMALL)
                  .lineHeight(22)
                  .fontColor(Theme.LAMP)
                  .width('100%')
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.isUnlocked(e.id) ? Theme.BG_CARD : '#0F1A20')
            .borderRadius(Theme.CARD_RADIUS)
            .onClick(() => {
              if (!this.isUnlocked(e.id)) {
                return;
              }
              this.expanded = this.expanded === e.id ? '' : e.id;
            })
          }, (e: Ending) => e.id)

          Text('提示：结局一旦解锁即永久保留，重置进度不会清空图鉴。')
            .fontSize(Theme.MICRO)
            .fontColor('#4A5C66')
            .lineHeight(20)
            .width('100%')
            .margin({ top: 8, bottom: 34 })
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
