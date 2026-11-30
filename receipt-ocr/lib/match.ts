export type YlisOrder = {
  orderNo: string;
  shipperName: string;
  receivedDate: string; // YYYY-MM-DD
  consigneeName: string;
};

export type MatchResult = { status: "auto" | "ambiguous" | "none"; candidates: YlisOrder[] };

export function matchOrders(voucherNo: string, orders: YlisOrder[]): MatchResult {
  const candidates = orders.filter((o) => o.orderNo.includes(voucherNo));
  const status = candidates.length === 1 ? "auto" : candidates.length === 0 ? "none" : "ambiguous";
  return { status, candidates };
}
