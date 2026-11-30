import * as React from "react"
import { renderToStaticMarkup } from "react-dom/server"
import { Card } from "./ui/card"
import { ChangeIndicator } from "./change-indicator"
import { StockCard } from "./holding-card"

// All data below is sample data for the preview.
function Page() {
  return (
    <main className="mx-auto max-w-[35rem] px-4 pb-10 pt-4">
      <h1 className="text-xl font-bold">컴포넌트 미리보기</h1>
      <p className="mt-1 text-[length:var(--banner-font-size)] text-muted-foreground">
        shadcn 방식 Card · Badge · ChangeIndicator + Tailwind + tokens.css
      </p>
      <p
        role="note"
        className="mt-3 rounded-[var(--banner-radius)] bg-[var(--banner-bg)] px-3 py-2 text-[length:var(--banner-font-size)] text-[var(--banner-fg)]"
      >
        모든 수치와 문장은 <strong>샘플</strong>입니다. 실제 시장 데이터가 아닙니다.
      </p>

      <div id="theme-switch" role="group" aria-label="테마" className="mt-4 flex gap-2">
        {[["system", "시스템"], ["light", "라이트"], ["dark", "다크"]].map(([v, l]) => (
          <button
            key={v}
            type="button"
            data-theme-value={v}
            aria-pressed={v === "system"}
            className="min-h-[var(--list-row-min-height)] flex-1 rounded-[var(--card-radius)] border border-border bg-card px-3 text-sm font-semibold aria-pressed:border-primary aria-pressed:bg-primary aria-pressed:text-primary-foreground focus-visible:outline focus-visible:outline-[3px] focus-visible:outline-offset-2 focus-visible:outline-ring"
          >
            {l}
          </button>
        ))}
      </div>

      <h2 className="mb-2.5 mt-7 text-[15px] font-semibold text-muted-foreground">등락 표시</h2>
      <Card>
        <ul className="divide-y divide-border">
          <li className="flex min-h-[var(--list-row-min-height)] items-center justify-between"><span className="text-sm text-muted-foreground">상승 예시</span><ChangeIndicator direction="up" value="0.00%" /></li>
          <li className="flex min-h-[var(--list-row-min-height)] items-center justify-between"><span className="text-sm text-muted-foreground">하락 예시</span><ChangeIndicator direction="down" value="0.00%" /></li>
          <li className="flex min-h-[var(--list-row-min-height)] items-center justify-between"><span className="text-sm text-muted-foreground">보합 예시</span><ChangeIndicator direction="flat" value="0.00%" /></li>
        </ul>
      </Card>

      <h2 className="mb-2.5 mt-7 text-[15px] font-semibold text-muted-foreground">내 보유 종목 점검</h2>
      <div className="space-y-2.5">
        <StockCard
          name="샘플 보유 종목 1" code="000000" kind="holding" tagLabel="보유"
          impact={{ direction: "up", text: "우호적 · 미국 시장 흐름 영향" }}
          sections={[{ title: "체크할 리스크", items: ["외국인 수급 방향 (샘플)", "다음 실적 발표 일정 (샘플)"] }]}
        />
        <StockCard
          name="샘플 보유 종목 2" code="000000" kind="holding" tagLabel="보유"
          impact={{ direction: "flat", text: "중립 · 뚜렷한 영향 없음" }}
          sections={[{ title: "체크할 리스크", items: ["보유 비중 변화 (샘플)"] }]}
        />
      </div>

      <h2 className="mb-2.5 mt-7 text-[15px] font-semibold text-muted-foreground">새 관심 후보</h2>
      <StockCard
        name="샘플 종목 A" code="000000" kind="candidate" tagLabel="보유와 다른 섹터"
        sections={[
          { title: "선정 이유", items: ["미국 시장 흐름과 연결된 이유 (샘플)"] },
          { title: "체크할 리스크", items: ["리스크 한 줄 (샘플)"] },
        ]}
      />
    </main>
  )
}

export const markup = () => renderToStaticMarkup(<Page />)
