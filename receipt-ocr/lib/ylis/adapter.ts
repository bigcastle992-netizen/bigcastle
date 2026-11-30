import type { YlisOrder } from "../match";

export interface YlisAdapter {
  search(q: { shipper: string; dateFrom: string; dateTo: string }): Promise<YlisOrder[]>;
}
