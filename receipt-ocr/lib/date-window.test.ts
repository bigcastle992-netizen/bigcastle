import { it, expect } from "vitest";
import { searchWindow } from "./date-window";
it("default", () => expect(searchWindow("2026-10-21")).toEqual({ from: "2026-10-14", to: "2026-10-24" }));
it("year start", () => expect(searchWindow("2026-01-02").from).toBe("2025-12-26"));
it("year end", () => expect(searchWindow("2026-12-30").to).toBe("2027-01-02"));
