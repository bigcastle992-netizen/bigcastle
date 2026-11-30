import type { YlisOrder } from "../match";
import type { YlisAdapter } from "./adapter";

const DATA: YlisOrder[] = [
  { orderNo: "YM-202610210101-A", shipperName: "한국팜비오", receivedDate: "2026-10-21", consigneeName: "기영약품" },
  { orderNo: "YM-202608030348-A", shipperName: "한국팜비오", receivedDate: "2026-08-03", consigneeName: "수정약품-서울송도병원/중구" },
];

export class MockYlisAdapter implements YlisAdapter {
  async search(q: { shipper: string; dateFrom: string; dateTo: string }): Promise<YlisOrder[]> {
    return DATA.filter((o) => o.shipperName === q.shipper && o.receivedDate >= q.dateFrom && o.receivedDate <= q.dateTo);
  }
}
