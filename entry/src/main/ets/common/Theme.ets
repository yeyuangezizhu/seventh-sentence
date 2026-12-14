/*
 * 主题常量：颜色、字号、动效节奏、数值阈值
 * 所有「会调参」的东西集中在这里，改一次生效全局。
 */

export class Theme {
  // 颜色：证物室的冷灰 + 一盏台灯的暖
  static readonly BG: string = '#0E1214';
  static readonly BG_CARD: string = '#1A2124';
  static readonly PAPER: string = '#EDE8DE';
  static readonly PAPER_DIM: string = '#B6BEC1';
  static readonly LAMP: string = '#E8C87A';
  static readonly FOG: string = '#8C9AA0';
  static readonly ALERT: string = '#C08074';

  // 字号
  static readonly TITLE: number = 34;
  static readonly SUBTITLE: number = 13;
  static readonly BODY: number = 17;
  static readonly SMALL: number = 12;
  static readonly MICRO: number = 10;

  // 节奏
  static readonly TYPE_SPEED: number = 40;    // ms / 字
  static readonly FOG_FADE: number = 700;     // 换场过渡
  static readonly SCENE_FADE: number = 300;

  // 数值
  static readonly CREDIT_MAX: number = 100;
  static readonly CREDIT_START: number = 70;
  static readonly CREDIT_DANGER: number = 30;  // 低于此值界面压暗
  static readonly CREDIT_MIN: number = 0;

  // 布局
  static readonly PAGE_PADDING: number = 22;
  static readonly CARD_RADIUS: number = 12;
}
