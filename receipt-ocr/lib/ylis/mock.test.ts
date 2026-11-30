import { it, expect } from "vitest";
import { MockYlisAdapter } from "./mock";
import { getYlisAdapter } from "./index";

it("returns orders in range for shipper", async () => {
  const r = await new MockYlisAdapter().search({ shipper: "한국팜비오", dateFrom: "2026-10-14", dateTo: "2026-10-24" });
  expect(r.map((o) => o.orderNo)).toEqual(["YM-202610210101-A"]);
});
it("empty outside range", async () => {
  expect(await new MockYlisAdapter().search({ shipper: "한국팜비오", dateFrom: "2026-01-01", dateTo: "2026-01-05" })).toEqual([]);
});
it("empty for other shipper", async () => {
  expect(await new MockYlisAdapter().search({ shipper: "다른화주", dateFrom: "2026-10-14", dateTo: "2026-10-24" })).toEqual([]);
});
it("non-mock mode is not implemented", () => {
  process.env.YLIS_MODE = "live";
  expect(() => getYlisAdapter()).toThrow(/not implemented/i);
  delete process.env.YLIS_MODE;
});
