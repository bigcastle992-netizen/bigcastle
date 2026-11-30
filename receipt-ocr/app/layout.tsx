import "./globals.css";
import type { ReactNode } from "react";

export const metadata = { title: "인수증 OCR 매핑" };

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="ko">
      <body>{children}</body>
    </html>
  );
}
