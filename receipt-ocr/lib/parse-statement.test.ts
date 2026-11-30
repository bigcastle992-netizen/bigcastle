import { describe, it, expect } from "vitest";
import { parseStatement } from "./parse-statement";

describe("parseStatement", () => {
  it("sample 1", () => {
    const s = parseStatement("납품년월일 : 2026년10월21일 증 빙 번 호: 202610210101 등 록 번 호 220-81-08769 총 계 594,000");
    expect(s.voucherNo).toBe("202610210101");
    expect(s.deliveryDate).toBe("2026-10-21");
    expect(s.total).toBe(594000);
    expect(s.buyerBizNo).toBe("220-81-08769");
    expect(s.voucherValid).toBe(true);
  });
  it("sample 2", () => {
    const s = parseStatement("납품년월일 : 2026년08월03일\n증 빙 번 호: 202608030348\n총 계 3,755,560");
    expect(s.voucherNo).toBe("202608030348");
    expect(s.deliveryDate).toBe("2026-08-03");
    expect(s.total).toBe(3755560);
    expect(s.voucherValid).toBe(true);
  });
  it("tolerates spaces inside the number", () => {
    const s = parseStatement("2026년10월21일 증빙번호: 2026 1021 0101");
    expect(s.voucherNo).toBe("202610210101");
    expect(s.voucherValid).toBe(true);
  });
  it("flags date-prefix mismatch", () => {
    const s = parseStatement("2026년10월21일 증빙번호: 202610220101");
    expect(s.voucherNo).toBe("202610220101");
    expect(s.voucherValid).toBe(false);
  });
  it("empty input", () => {
    const s = parseStatement("");
    expect(s).toEqual({ voucherNo: null, deliveryDate: null, buyerBizNo: null, buyerName: null, total: null, voucherValid: false });
  });
});
