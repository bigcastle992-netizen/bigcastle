import { it, expect } from "vitest";
import { dedupeByVoucher } from "./dedupe";
import type { Statement } from "./parse-statement";
const s = (voucherNo: string | null): Statement => ({ voucherNo, deliveryDate: null, buyerBizNo: null, buyerName: null, total: null, voucherValid: false });
it("merges same voucher", () => expect(dedupeByVoucher([s("1"), s("1")])).toHaveLength(1));
it("keeps nulls", () => expect(dedupeByVoucher([s(null), s(null)])).toHaveLength(2));
