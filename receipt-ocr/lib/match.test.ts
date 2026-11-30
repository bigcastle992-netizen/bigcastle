import { it, expect } from "vitest";
import { matchOrders, type YlisOrder } from "./match";
const o = (orderNo: string): YlisOrder => ({ orderNo, shipperName: "한국팜비오", receivedDate: "2026-10-21", consigneeName: "x" });
it("auto", () => expect(matchOrders("202610210101", [o("ORD-202610210101-01"), o("ZZ")]).status).toBe("auto"));
it("ambiguous", () => expect(matchOrders("202610210101", [o("A202610210101"), o("B202610210101")]).status).toBe("ambiguous"));
it("none", () => expect(matchOrders("202610210101", [o("ZZ")]).status).toBe("none"));
it("partial is not a match", () => expect(matchOrders("202610210101", [o("20261021010")]).status).toBe("none"));
