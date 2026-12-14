/*
 * 状态栏：只显示「第几句」与「可信度」
 * 证据、好感、改写次数收进手账本侧栏，不打断叙事。
 */
import { Theme } from '../common/Theme';

@Component
export struct StatusBar {
  @Prop night: number = 1;
  @Prop credit: number = 70;

  private barColor(): string {
    if (this.credit <= Theme.CREDIT_DANGER) {
      return Theme.ALERT;
    }
    return Theme.LAMP;
  }

  build() {
    Row() {
      Text('第 ' + this.night + ' 句')
        .fontSize(Theme.SMALL)
        .fontColor(Theme.FOG)
      Blank()
      Row({ space: 8 }) {
        Text('可信度 ' + this.credit)
          .fontSize(Theme.SMALL)
          .fontColor(this.barColor())
        Row() {
          Row()
            .width(this.credit + '%')
            .height(3)
            .backgroundColor(this.barColor())
            .borderRadius(2)
        }
        .width(64)
        .height(3)
        .backgroundColor('#33424A')
        .borderRadius(2)
      }
    }
    .width('100%')
    .height(48)
    .padding({ left: Theme.PAGE_PADDING, right: Theme.PAGE_PADDING })
    .backgroundColor('#111A1E')
  }
}
