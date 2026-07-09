# 몽글이 🐋 — 성문고 3-1 분리수거 캠페인

병 하나가 우리 반 마스코트 "몽글이"를 키우는 QR 기반 웹페이지.

## 파일 구조

```
monggeuri/
├── index.html              # 페이지 전체 구조
├── css/style.css           # 디자인 시스템 (색상·타이포·애니메이션)
├── js/
│   ├── supabase-config.js  # ⭐ 여기에 Supabase 키를 채워야 함
│   └── app.js               # 체크인/성장/도감/배지 로직
├── sql/setup.sql            # Supabase 테이블·함수 생성 스크립트
├── SETUP_GUIDE.md            # ⭐ 처음 세팅 시 이 문서부터 따라가기
└── README.md                 # 이 파일
```

## 지금 상태 (MVP)

- ✅ 히어로 + 몽글이(SVG, 5단계 진화, idle 애니메이션)
- ✅ 오늘의 체크인 (기기당 하루 1회)
- ✅ 우리 반 성장 수조 (실시간 공유 카운터 시각화)
- ✅ 개인 스트릭 · 배지 4종
- ✅ 몽글이 도감 (5단계 잠금/해제)
- ✅ 임팩트 환산 (나무·탄소, 추정치)
- ✅ 공유 카드 (이미지 저장)
- ✅ 방명록 (기기당 하루 3개 제한, XSS 방지 처리 완료)
- ✅ Supabase 연결 실패 시 자동 "데모 모드" 폴백 (localStorage)

## 다음에 바꿀 수 있는 것들 (Nathan 지시 대기)

- 진화 단계 기준 수치 (`js/app.js`의 `STAGE_THRESHOLDS`)
- 목표 병 개수 (`sql/setup.sql`의 `goal` 값, 또는 Supabase 대시보드에서 직접 수정)
- 팔레트 hex (`css/style.css`의 `:root` 변수)
- 상품 placeholder → 실제 정보
- 몽글이 이름 (반 투표로 정하기)

세팅은 `SETUP_GUIDE.md`부터 시작해줘.
