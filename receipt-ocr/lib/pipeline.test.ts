import { it, expect, vi } from "vitest";
import { processText } from "./pipeline";
import type { YlisOrder } from "./match";

const order = (orderNo: string): YlisOrder => ({ orderNo, shipperName: "한국팜비오", receivedDate: "2026-10-21", consigneeName: "x" });
const TEXT = "납품년월일 : 2026년10월21일 증 빙 번 호: 202610210101 총 계 594,000";

it("auto when exactly one candidate", async () => {
  const search = vi.fn(async () => [order("YM-202610210101-A"), order("OTHER")]);
  const r = await processText("a.pdf", TEXT, { search, shipper: "한국팜비오" });
  expect(r.match.status).toBe("auto");
  expect(search).toHaveBeenCalledWith({ shipper: "한국팜비오", dateFrom: "2026-10-14", dateTo: "2026-10-24" });
});
it("failed without calling ylis when voucher invalid", async () => {
  const search = vi.fn(async () => []);
  const r = await processText("a.pdf", "2026년10월21일 증빙번호: 202610220101", { search, shipper: "x" });
  expect(r.match.status).toBe("failed");
  expect(search).not.toHaveBeenCalled();
});
it("failed on empty OCR", async () => {
  const r = await processText("a.pdf", "", { search: vi.fn(async () => []), shipper: "x" });
  expect(r.match.status).toBe("failed");
});
it("ambiguous with two candidates", async () => {
  const r = await processText("a.pdf", TEXT, { search: async () => [order("A202610210101"), order("B202610210101")], shipper: "x" });
  expect(r.match.status).toBe("ambiguous");
  expect(r.match.candidates).toHaveLength(2);
});
