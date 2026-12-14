/*
 * 首页：继续 / 新开 / 档案室 / 结局图鉴
 */
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Theme } from '../common/Theme';
import { Session } from '../common/Session';
import { SaveService, KEY_AUTO } from '../service/SaveService';
import { StoryEngine } from '../service/StoryEngine';

@Entry
@Component
struct Index {
  @State hasAuto: boolean = false;
  @State unlocked: number = 0;
  private abilityCtx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
  }

  async refresh(): Promise<void> {
    try {
      await SaveService.init(this.abilityCtx);
      this.hasAuto = await SaveService.hasSave(KEY_AUTO);
      Session.gallery = await SaveService.loadGallery();
      this.unlocked = StoryEngine.unlockedCount(Session.gallery);
    } catch (e) {
      this.hasAuto = false;
    }
  }

  private toGame(mode: string): void {
    router.pushUrl({
      url: 'pages/GamePage',
      params: { mode: mode }
    });
  }

  build() {
    Stack() {
      // 底纹：两圈很淡的色块，像台灯落在纸上的光
      Column() {
        Circle({ width: 520, height: 520 }).fill(Theme.LAMP).opacity(0.030)
        Circle({ width: 760, height: 760 }).fill(Theme.FOG).opacity(0.035)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      Column() {
        Blank().height('20%')

        Text('第 七 句')
          .fontSize(Theme.TITLE + 2)
          .fontColor(Theme.PAPER)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(8)
        Text('THE SEVENTH SENTENCE')
          .fontSize(Theme.MICRO)
          .fontColor('#6F7E85')
          .letterSpacing(3)
          .margin({ top: 8 })
        Text('一次作证 · 七次翻译')
          .fontSize(Theme.SMALL)
          .fontColor('#8C9AA0')
          .letterSpacing(2)
          .margin({ top: 10 })

        // 手：掌心朝上，四指并拢
        Column() {
          Row({ space: 5 }) {
            Column().width(9).height(34).backgroundColor(Theme.LAMP).opacity(0.75).borderRadius(4)
            Column().width(9).height(44).backgroundColor(Theme.LAMP).opacity(0.85).borderRadius(4)
            Column().width(9).height(48).backgroundColor(Theme.LAMP).opacity(0.9).borderRadius(4)
            Column().width(9).height(40).backgroundColor(Theme.LAMP).opacity(0.80).borderRadius(4)
          }
          Column()
            .width(52)
            .height(38)
            .backgroundColor('#1A2124')
            .borderRadius({ topLeft: 14, topRight: 14, bottomLeft: 8, bottomRight: 8 })
        }
        .margin({ top: 26, bottom: 30 })

        Column({ space: 10 }) {
          Button(this.hasAuto ? '继 续 上 一 次 翻 译' : '还 没 有 存 档', { type: ButtonType.Normal })
            .width('76%')
            .height(48)
            .fontSize(16)
            .fontColor(this.hasAuto ? '#141414' : '#5B6A70')
            .backgroundColor(this.hasAuto ? Theme.LAMP : '#1B2428')
            .borderRadius(10)
            .enabled(this.hasAuto)
            .onClick(() => {
              this.toGame('continue');
            })

          Button('开 始 一 次 作 证', { type: ButtonType.Normal })
            .width('76%')
            .height(48)
            .fontSize(16)
            .fontColor(Theme.PAPER)
            .backgroundColor('#28343A')
            .borderRadius(10)
            .onClick(() => {
              this.toGame('new');
            })

          Button('档 案 室', { type: ButtonType.Normal })
            .width('76%')
            .height(48)
            .fontSize(16)
            .fontColor('#9BA8AE')
            .backgroundColor('#202A2F')
            .borderRadius(10)
            .onClick(() => {
              router.pushUrl({ url: 'pages/ArchivePage', params: { mode: 'manage' } });
            })

          Button('结 局 图 鉴', { type: ButtonType.Normal })
            .width('76%')
            .height(48)
            .fontSize(16)
            .fontColor('#9BA8AE')
            .backgroundColor('#202A2F')
            .borderRadius(10)
            .onClick(() => {
              router.pushUrl({ url: 'pages/GalleryPage' });
            })
        }

        Blank()

        Text('已解锁结局 ' + this.unlocked + ' / 6')
          .fontSize(Theme.MICRO)
          .fontColor('#5B6A70')
          .margin({ bottom: 30 })

        Text('个人原创作品 · HarmonyOS ArkTS 课程项目')
          .fontSize(Theme.MICRO)
          .fontColor('#3E4C52')
          .margin({ bottom: 18 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.BG)
  }
}
