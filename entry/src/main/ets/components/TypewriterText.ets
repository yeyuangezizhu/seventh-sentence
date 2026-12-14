/*
 * 逐字浮现文本组件
 * 用 index 递增 + substring 渲染，掉帧不丢字；点击一次即整段显示。
 */
import { Theme } from '../common/Theme';

@Component
export struct TypewriterText {
  @Prop @Watch('onContentChange') content: string = '';
  @Prop fontSize: number = Theme.BODY;
  @Prop lineGap: number = 16;
  @Prop dim: boolean = false;
  @State shown: number = 0;
  private timerId: number = -1;

  onContentChange(): void {
    this.start();
  }

  aboutToAppear(): void {
    this.start();
  }

  aboutToDisappear(): void {
    this.stopTimer();
  }

  private start(): void {
    this.stopTimer();
    this.shown = 0;
    const total: number = this.content.length;
    this.timerId = setInterval(() => {
      if (this.shown >= total) {
        this.stopTimer();
        return;
      }
      this.shown = Math.min(total, this.shown + 2);
    }, Theme.TYPE_SPEED * 2);
  }

  private stopTimer(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  /** 点击跳过：直接把 index 推到末尾 */
  skip(): void {
    this.stopTimer();
    this.shown = this.content.length;
  }

  build() {
    Text(this.content.substring(0, this.shown))
      .fontSize(this.fontSize)
      .lineHeight(this.fontSize * 1.9)
      .fontColor(this.dim ? Theme.PAPER_DIM : Theme.PAPER)
      .width('100%')
      .textAlign(TextAlign.Start)
      .onClick(() => {
        this.skip();
      })
  }
}
