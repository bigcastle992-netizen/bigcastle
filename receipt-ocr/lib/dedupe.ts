import type { Statement } from "./parse-statement";

export function dedupeByVoucher(items: Statement[]): Statement[] {
  const seen = new Set<string>();
  return items.filter((s) => {
    if (s.voucherNo === null) return true;
    if (seen.has(s.voucherNo)) return false;
    seen.add(s.voucherNo);
    return true;
  });
}
