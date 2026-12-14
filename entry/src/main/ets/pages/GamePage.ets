/*
 * 剧情主界面：状态栏 / 正文 / 选项区 / 结局卡 / 手译本
 */
import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Theme } from '../common/Theme';
import { Session } from '../common/Session';
import { evidenceName } from '../common/EvidenceNames';
import { StoryNode, Choice } from '../model/StoryTypes';
import { SaveService, KEY_AUTO } from '../service/SaveService';
import { TypewriterText } from '../components/TypewriterText';
import { ChoiceCard } from '../components/ChoiceCard';
import { StatusBar } from '../components/StatusBar';

interface GameRouteParams {
  mode: string;   // new / continue / load
  key?: string;   // mode=load 时的存档键
}

@Entry
@Component
struct GamePage {
  @State night: number = 1;
  @State credit: number = Theme.CREDIT_START;
  @State place: string = '';
  @State linesText: string = '';
  @State choices: Choice[] = [];
  @State locked: boolean[] = [];
  @State sceneKey: number = 0;
  @State transitioning: boolean = false;
  @State fogOpacity: number = 0;

  @State showEnding: boolean = false;
  @State endGrade: string = '';
  @State endTitle: string = '';
  @State endSub: string = '';
  @State endText: string = '';
  @State endEpilogue: string = '';

  @State showNotebook: boolean = false;
  @State evidenceList: string[] = [];
  @State trustText: string = '';

  private abilityCtx: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    this.boot();
  }

  private async boot(): Promise<void> {
    await SaveService.init(this.abilityCtx);
    Session.gallery = await SaveService.loadGallery();

    let mode: string = 'new';
    let key: string = KEY_AUTO;
    try {
      const params = router.getParams() as GameRouteParams;
      if (params !== undefined && params.mode !== undefined) {
        mode = params.mode;
      }
      if (mode === 'load' && params.key !== undefined) {
        key = params.key;
      }
    } catch (e) {
      mode = 'new';
    }

    if (mode === 'new') {
      Session.engine.startNew();
    } else if (mode === 'resume') {
      // 由档案室读档后带入，引擎状态已就绪，直接同步
    } else {
      const gs = await SaveService.load(key);
      if (gs !== null) {
        Session.engine.restore(gs.nodeId, gs);
      } else {
        Session.engine.startNew();
        promptAction.showToast({ message: '没有找到存档，已从第一夜开始' });
      }
    }
    this.sync();
  }

  /** 把引擎状态映射到界面状态 */
  private sync(): void {
    const st = Session.engine.state;
    this.night = st.night;
    this.credit = st.credit;

    if (Session.engine.reachedEnding) {
      const e = Session.engine.currentEnding();
      if (e !== undefined) {
        this.endGrade = e.grade;
        this.endTitle = e.title;
        this.endSub = e.subtitle;
        this.endText = e.lines.join('\n\n');
        this.endEpilogue = e.epilogue;
        this.showEnding = true;
        SaveService.unlockEnding(e.id);
      }
      return;
    }

    const node: StoryNode = Session.engine.current();
    this.place = node.place === '' ? '第 ' + Session.cnNum(node.night) + ' 句' : node.place;
    this.linesText = node.lines.join('\n\n');
    this.choices = node.choices;

    const locks: boolean[] = [];
    for (const c of node.choices) {
      locks.push(!Session.engine.available(c));
    }
    this.locked = locks;
    this.sceneKey = this.sceneKey + 1;

    // 每次跳转写自动存档
    SaveService.save(KEY_AUTO, Session.engine.state);
  }

  /** 选一次：先压暗，再结算跳转，再淡出 */
  private pick(c: Choice): void {
    if (this.transitioning) {
      return;
    }
    this.transitioning = true;
    animateTo({ duration: 260, curve: Curve.EaseIn, onFinish: () => {
      Session.engine.select(c);
      this.sync();
      animateTo({ duration: 420, curve: Curve.EaseOut, onFinish: () => {
        this.transitioning = false;
      } }, () => {
        this.fogOpacity = 0;
      });
    } }, () => {
      this.fogOpacity = 1;
    });
  }

  private openNotebook(): void {
    const st = Session.engine.state;
    const list: string[] = [];
    for (const k of st.evidence) {
      list.push(evidenceName(k));
    }
    this.evidenceList = list;
    this.trustText = '阿棠 ' + st.trustTang + '　老雷 ' + st.trustLei + '　唐母 ' + st.trustHome
      + '\n改写次数 ' + st.silence + ' 次';
    this.showNotebook = true;
  }

  @Builder
  notebookPanel() {
    Column({ space: 14 }) {
      Row() {
        Text('手 译 本').fontSize(18).fontColor(Theme.PAPER)
        Blank()
        Text('关闭')
          .fontSize(Theme.SMALL)
          .fontColor(Theme.FOG)
          .onClick(() => {
            this.showNotebook = false;
          })
      }
      .width('100%')

      Text('已获证据 ' + this.evidenceList.length + ' 条')
        .fontSize(Theme.SMALL)
        .fontColor(Theme.FOG)
        .width('100%')

      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.evidenceList, (item: string, idx: number) => {
            Row({ space: 10 }) {
              Circle({ width: 5, height: 5 }).fill(Theme.LAMP)
              Text(item).fontSize(Theme.SMALL + 1).fontColor(Theme.PAPER)
            }
            .width('100%')
          }, (item: string, idx: number) => idx.toString())
        }
        .width('100%')
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)

      Divider().color('#2C3A42')
      Text('人物好感').fontSize(Theme.SMALL).fontColor(Theme.FOG).width('100%')
      Text(this.trustText).fontSize(Theme.SMALL + 1).fontColor(Theme.PAPER).width('100%')
    }
    .width('100%')
    .height('70%')
    .padding(24)
    .backgroundColor('#101B21')
    .borderRadius({ topLeft: 20, topRight: 20 })
    .position({ x: 0, y: '30%' })
    .shadow({ radius: 24, color: '#00000066', offsetY: -6 })
  }

  @Builder
  endingView() {
    Column() {
      Blank().height('12%')
      Text('结　局　·　' + this.endGrade).fontSize(Theme.MICRO).fontColor(Theme.FOG).letterSpacing(4)
      Text(this.endTitle)
        .fontSize(30)
        .fontColor(Theme.PAPER)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 14 })
      Text(this.endSub).fontSize(Theme.SMALL).fontColor(Theme.FOG).margin({ top: 10 })
      Divider().color('#2C3A42').width('60%').margin({ top: 22, bottom: 22 })

      Scroll() {
        Text(this.endText)
          .fontSize(16)
          .lineHeight(30)
          .fontColor(Theme.PAPER)
          .width('100%')
          .textAlign(TextAlign.Start)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING })

      Text(this.endEpilogue)
        .fontSize(Theme.SMALL + 1)
        .lineHeight(24)
        .fontColor(Theme.LAMP)
        .padding(Theme.PAGE_PADDING)
        .width('100%')

      Row({ space: 14 }) {
        Button('回到首页', { type: ButtonType.Normal })
          .layoutWeight(1)
          .height(46)
          .fontColor(Theme.PAPER)
          .backgroundColor('#2B3A42')
          .borderRadius(10)
          .onClick(() => {
            router.replaceUrl({ url: 'pages/Index' });
          })
        Button('结局图鉴', { type: ButtonType.Normal })
          .layoutWeight(1)
          .height(46)
          .fontColor('#1A1A1A')
          .backgroundColor(Theme.LAMP)
          .borderRadius(10)
          .onClick(() => {
            router.pushUrl({ url: 'pages/GalleryPage' });
          })
      }
      .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING, bottom: 30 })
    }
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      if (this.showEnding) {
        this.endingView()
      } else {
        Column() {
          StatusBar({ night: this.night, credit: this.credit })

          Row() {
            Text(this.place)
              .fontSize(Theme.MICRO)
              .fontColor(Theme.FOG)
              .letterSpacing(2)
            Blank()
            Text('手译本')
              .fontSize(Theme.MICRO)
              .fontColor(Theme.FOG)
              .onClick(() => {
                this.openNotebook();
              })
          }
          .width('100%')
          .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING, top: 10, bottom: 6 })

          Scroll() {
            Column({ space: 18 }) {
              TypewriterText({
                content: this.linesText,
                fontSize: 17,
                dim: this.credit <= Theme.CREDIT_DANGER
              })
            }
            .width('100%')
            .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING, top: 8, bottom: 18 })
          }
          .layoutWeight(1)
          .align(Alignment.Top)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)

          Column({ space: 10 }) {
            ForEach(this.choices, (c: Choice, idx: number) => {
              ChoiceCard({
                label: c.label,
                detail: c.detail,
                isEnabled: !this.locked[idx],
                lockedHint: this.locked[idx] ? Session.engine.lockedReason(c) : '',
                highlight: idx === 0 && this.locked[0] === false,
                onPick: () => {
                  this.pick(c);
                },
                onLocked: (hint: string) => {
                  promptAction.showToast({ message: hint });
                }
              })
            }, (c: Choice, idx: number) => c.id)
          }
          .width('100%')
          .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING, bottom: 26 })
        }
        .width('100%')
        .height('100%')
      }

      // 压暗层：换场过渡
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(Theme.FOG)
        .opacity(this.fogOpacity)
        .hitTestBehavior(HitTestMode.Transparent)

      if (this.showNotebook) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#00000088')
          .onClick(() => {
            this.showNotebook = false;
          })
        this.notebookPanel()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.BG)
  }
}
