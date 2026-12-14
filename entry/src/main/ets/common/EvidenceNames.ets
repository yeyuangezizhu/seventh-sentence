/* 证据键 → 中文名，由 _build/story.py 导出 */

const TABLE: Map<string, string> = new Map<string, string>([
  ['heard', '她说「听见」'],
  ['slip', '改口的半秒'],
  ['rewritten', '被改过的话'],
  ['roster', '四月的排班表'],
  ['press', '冲压机'],
  ['weld', '新焊的防护栏'],
  ['repair', '外行焊的缝'],
  ['signature', '同一个笔迹的签名'],
  ['paper', '妻子留下的纸'],
  ['why', '「别那么准」'],
  ['letter', '四封空信'],
  ['old_sign', '三十年前的手势'],
  ['record', '母亲的录音'],
  ['key', '后门钥匙'],
  ['payer', '缴费人'],
  ['address', '临水的地址'],
  ['copies', '四份复印件'],
  ['bill', '六十七万'],
  ['math', '厂子的账'],
  ['name', '一个名字'],
  ['roster2', '排班表复印件'],
  ['letters', '空信封'],
  ['alive', '她们还活着'],
  ['testimony', '玻璃后的一句话'],
  ['agreement', '协议第三页'],
  ['industry', '一年签几份'],
  ['witness', '没问过的人'],
  ['alive2', '周姐还活着'],
  ['last', '谁问过她们'],
]);

export function evidenceName(key: string): string {
  const v: string | undefined = TABLE.get(key);
  return v === undefined ? key : v;
}
