# 스킬 학습 가이드

`.claude/skills/`에 설치된 스킬을 하나씩 써보며 익히기 위한 실습 목록입니다.
각 줄의 프롬프트를 Claude Code에 그대로 붙여넣으면 됩니다. 스킬은 `/스킬이름`으로 직접 부르거나, 설명에 맞는 말을 하면 자동으로 켜집니다.

체크박스는 직접 써본 뒤 표시하세요.

## 1단계 · 바로 해볼 수 있는 것 (이 저장소만 있으면 됨)

- [ ] **grill-me** — `/grill-me 주식 브리핑 예약 작업을 어떻게 개선할지 나를 인터뷰해줘`
- [ ] **ponytail** — `/ponytail stock-briefing/prompt.md에서 중복되는 문장을 줄여줘` 그다음 `/ponytail ultra`와 `/ponytail off`로 강도 차이를 비교
- [ ] **humanizer** — `/humanizer` 뒤에 AI가 쓴 것 같은 영어 문단을 붙여넣기
- [ ] **humanize-scan** — `/humanize-scan` 뒤에 한글 문단 붙여넣기 (점수와 표본 윤문만 보여주는 가벼운 진단)
- [ ] **humanize-korean** (`/humanize`) — scan에서 손볼 게 많다고 나온 글을 전체 윤문
- [ ] **humanize-redo** — 윤문 결과 중 마음에 안 드는 부분만 다시
- [ ] **archify** — `/archify 이 저장소의 구조를 아키텍처 다이어그램으로 그려줘`
- [ ] **archify-pr** — 브랜치를 만든 뒤 `/archify-pr 현재 브랜치 변경사항을 설명해줘`

## 2단계 · 디자인 (UI UX Pro Max 묶음)

- [ ] **ui-ux-pro-max** — `/ui-ux-pro-max 주식 브리핑을 보여주는 대시보드 페이지 디자인을 제안해줘`
- [ ] **design-system** — `/design-system 위 대시보드의 색상·타이포·간격 토큰을 정리해줘`
- [ ] **ui-styling** — `/ui-styling shadcn/ui와 Tailwind로 카드 컴포넌트 만들어줘`
- [ ] **brand** — `/brand 이 프로젝트의 브랜드 톤과 메시지 프레임워크를 잡아줘`
- [ ] **banner-design** — `/banner-design 유튜브 채널 배너 시안 3가지`
- [ ] **slides** — `/slides 이 저장소 소개 발표자료를 HTML로`
- [ ] **design** — 로고, CIP 등 종합 디자인 (일부 기능은 이미지 생성 API 키가 필요)

## 3단계 · 마케팅 (제품이 정해져 있어야 효과가 큼)

먼저 **product-marketing**으로 제품 맥락 문서를 만들면 나머지 스킬이 그 문서를 참고합니다.

- [ ] **product-marketing** — `/product-marketing 내 제품의 포지셔닝과 ICP 문서를 만들어줘`
- 글과 페이지: **copywriting**, **copy-editing**, **cro**, **signup**, **onboarding**, **popups**, **paywalls**
- 검색과 콘텐츠: **seo-audit**, **ai-seo**, **schema**, **programmatic-seo**, **site-architecture**, **content-strategy**, **link-building**
- 광고와 측정: **ads**, **ad-creative**, **analytics**, **conversion-tracking**, **attribution**, **ab-testing**
- 이메일과 아웃바운드: **emails**, **cold-email**, **sms**, **prospecting**, **sales-enablement**, **revops**
- 성장: **launch**, **referrals**, **community-marketing**, **influencer-marketing**, **co-marketing**, **public-relations**, **events**, **directory-submissions**
- 전략과 리서치: **marketing-plan**, **marketing-ideas**, **marketing-council**, **marketing-loops**, **marketing-psychology**, **pricing**, **offers**, **competitors**, **competitor-profiling**, **reverse-engineer-marketing**, **customer-research**
- 기타: **aso**, **churn-prevention**, **free-tools**, **lead-magnets**, **image**, **video**, **social**

추천 시작 프롬프트 예시: `/copywriting 내 제품 랜딩페이지 헤드라인 5안`, `/marketing-council 가격을 올려야 할까?`

## 4단계 · 영상 (HyperFrames)

Node와 ffmpeg 등 렌더링 도구가 필요하고, 일부 소재(음성, 아바타)는 외부 서비스가 필요합니다.

- [ ] **hyperframes** — 먼저 읽는 기본 스킬. `/hyperframes 10초짜리 제목 카드 영상을 만들어줘`
- [ ] **hyperframes-cli** — 프로젝트 생성, 미리보기, 렌더
- [ ] **hyperframes-registry** — 완성된 블록(자막, 전환, 차트) 가져다 쓰기
- [ ] **media-use** — 음악, 효과음, 이미지, 음성 준비
- [ ] **slideshow** — 발표용 슬라이드를 라이브로
- [ ] **style-sampling**, **reverse-any-video**, **remotion-to-hyperframes**, **figma** — 심화

## 학습 요령

1. 한 스킬을 쓸 때 `.claude/skills/<이름>/SKILL.md`를 먼저 읽어보면 스킬이 무엇을 시키는지 배울 수 있습니다.
2. 같은 작업을 스킬 없이 한 번, 스킬과 함께 한 번 시켜서 결과를 비교하세요.
3. `ponytail`처럼 모드가 있는 스킬은 켠 채로 다른 스킬과 함께 써보면 차이가 잘 드러납니다.
