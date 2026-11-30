export type Statement = {
  voucherNo: string | null;
  deliveryDate: string | null; // YYYY-MM-DD
  buyerBizNo: string | null;
  buyerName: string | null;
  total: number | null;
  voucherValid: boolean;
};

const pad = (n: string) => n.padStart(2, "0");

export function parseStatement(ocrText: string): Statement {
  const text = ocrText ?? "";

  const v = text.match(/증\s*빙\s*번\s*호\s*[:：]?\s*((?:\d\s*){12})/);
  const voucherNo = v ? v[1].replace(/\s+/g, "") : null;

  const d = text.match(/(\d{4})\s*년\s*(\d{1,2})\s*월\s*(\d{1,2})\s*일/);
  const deliveryDate = d ? `${d[1]}-${pad(d[2])}-${pad(d[3])}` : null;

  const b = text.match(/\d{3}-\d{2}-\d{5}/);
  const buyerBizNo = b ? b[0] : null;

  const n = text.match(/상\s*호\s*[:：]?\s*(\S+)/);
  const buyerName = n ? n[1] : null;

  const t = text.match(/총\s*계\s*[:：]?\s*([\d,]+)/);
  const total = t ? Number(t[1].replace(/,/g, "")) : null;

  const voucherValid =
    voucherNo !== null && deliveryDate !== null && voucherNo.slice(0, 8) === deliveryDate.replace(/-/g, "");

  return { voucherNo, deliveryDate, buyerBizNo, buyerName, total, voucherValid };
}
