# 컴포넌트 (shadcn 방식 + Tailwind + 토큰)

`briefing-dashboard.html`의 카드·태그·등락 표시를 React 컴포넌트로 옮긴 예시입니다. 색·간격·반지름은 `../tokens/tokens.css`의 CSS 변수를 그대로 씁니다.

| 파일 | 역할 |
|---|---|
| `ui/card.tsx` | `Card`, `CardHeader`, `CardTitle`, `CardContent` (카드 토큰 사용) |
| `ui/badge.tsx` | `Badge` (`holding`, `candidate`) |
| `change-indicator.tsx` | `ChangeIndicator`: 상승·하락·보합. 색과 함께 기호(▲▼■)와 글자를 항상 표시 |
| `holding-card.tsx` | `StockCard`: 위 셋을 조합한 보유 종목·후보 카드 |
| `tailwind-preset.cjs` | 토큰 변수를 `bg-card`, `text-up` 같은 유틸리티로 연결 |
| `lib/utils.ts` | `cn()` (clsx + tailwind-merge) |
| `preview.html` | 단일 HTML 미리보기(Tailwind CDN). 실제 컴포넌트를 서버 렌더링해 생성 |
| `build-preview.mjs` | `preview.html` 생성 스크립트 |

## 쓰는 법

1. `tokens.css`를 앱의 전역 CSS에 가져옵니다.
2. Tailwind 설정에 `presets: [require("./design/components/tailwind-preset.cjs")]`를 추가합니다.
3. 컴포넌트 폴더를 복사합니다. 필요한 패키지: `class-variance-authority`, `clsx`, `tailwind-merge`.

다크 모드는 `dark:` 변형이 필요 없습니다. 토큰 변수 자체가 바뀝니다(OS 설정 또는 `data-theme`).

## 미리보기 다시 만들기

```bash
npm i -D react react-dom class-variance-authority clsx tailwind-merge esbuild
node design/components/build-preview.mjs
```

## 알아둘 점

- 변수 색에는 `bg-card/50` 같은 투명도 접미사를 쓸 수 없습니다.
- `preview.html`은 `tokens.css`를 안에 복사해 넣습니다. 토큰을 고치면 위 명령으로 다시 만드세요.
- Tailwind v3 기준입니다(v4는 `@theme`로 매핑하는 방식이 달라서 프리셋을 그대로 쓸 수 없습니다).
