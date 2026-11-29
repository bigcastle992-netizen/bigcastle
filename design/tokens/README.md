# 디자인 토큰

`briefing-dashboard.html`의 색·글꼴·간격을 3계층(primitive → semantic → component)으로 정리한 토큰입니다.

| 파일 | 역할 |
|---|---|
| `tokens.json` | 원본(W3C DTCG 형식). 여기만 고칩니다. |
| `build-css.cjs` | `tokens.json`에서 `tokens.css`를 만드는 빌드 스크립트 |
| `tokens.css` | 생성 결과. 직접 고치지 않습니다. |

```bash
node design/tokens/build-css.cjs
```

## 구조

- `--primitive-*`: 원시 값(색 스케일, 간격, 글자 크기, 반지름)
- `--color-*`, `--font-body`: 의미 토큰. 다크 모드는 이 층만 덮어씁니다.
- `--card-*`, `--note-*`, `--banner-*`, `--tag-*`, `--change-*`, `--list-row-*`: 컴포넌트 토큰

## 다크 모드

- 기본: OS 설정(`prefers-color-scheme`)을 따릅니다.
- 수동 전환: `<html data-theme="dark">` 또는 `.dark`. 라이트로 고정하려면 `data-theme="light"`.

## 스킬 기본 생성기를 쓰지 않은 이유

`design-system` 스킬의 `generate-tokens.cjs`는 참조를 값으로 풀어 버려 컴포넌트 토큰이 다크 모드에서 바뀌지 않고, 다크를 `.dark` 클래스로만 내보냅니다. 그래서 `var()` 참조를 유지하는 `build-css.cjs`를 따로 두었습니다.

## 대시보드와의 차이(알려진 사항)

- `briefing-dashboard.html`은 아직 자체 `:root` 값을 씁니다. 이 토큰을 가져다 쓰도록 바꾸지는 않았습니다.
- 간격 `10px`(`spacing-2-5`)와 `14px`(`spacing-3-5`), 글자 크기 `13px`(`meta`)와 `15px`(`label`)는 4px 격자에서 벗어난 값입니다. 현재 화면과 같게 두려고 토큰으로 남겼고, 정리하려면 가까운 단계(8·12·16px, 14·16px)로 맞춥니다.
