/*
 * 选项卡组件
 * 主文案 + 一行风险小字；未满足条件时整块压暗并可提示原因。
 */
import { Theme } from '../common/Theme';

@Component
export struct ChoiceCard {
  @Prop label: string = '';
  @Prop detail: string = '';
  @Prop isEnabled: boolean = true;
  @Prop lockedHint: string = '';
  @Prop highlight: boolean = false;
  onPick: () => void = () => {
  };
  onLocked: (hint: string) => void = (hint: string) => {
  };

  build() {
    Column({ space: 6 }) {
      Text(this.label)
        .fontSize(17)
        .fontColor(this.isEnabled ? Theme.PAPER : '#7A8A92')
        .width('100%')
        .textAlign(TextAlign.Start)
      Text(this.isEnabled ? this.detail : this.lockedHint)
        .fontSize(Theme.SMALL)
        .fontColor(this.isEnabled ? Theme.FOG : '#6C7C84')
        .width('100%')
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .backgroundColor(this.highlight ? Theme.LAMP : Theme.BG_CARD)
    .borderRadius(Theme.CARD_RADIUS)
    .opacity(this.isEnabled ? 1 : 0.5)
    .onClick(() => {
      if (this.isEnabled) {
        this.onPick();
      } else {
        this.onLocked(this.lockedHint);
      }
    })
  }
}
