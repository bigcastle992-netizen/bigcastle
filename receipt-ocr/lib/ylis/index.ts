import type { YlisAdapter } from "./adapter";
import { MockYlisAdapter } from "./mock";

export function getYlisAdapter(): YlisAdapter {
  const mode = process.env.YLIS_MODE ?? "mock";
  if (mode === "mock") return new MockYlisAdapter();
  throw new Error(`YLIS_MODE=${mode} is not implemented yet`);
}
