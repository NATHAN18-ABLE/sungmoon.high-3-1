# 몽글이 세팅 가이드 (Phase 0)

이 문서대로만 따라오면 "우리 반 실시간 공유 카운터"가 진짜로 작동해.
전부 클릭 위주라 코딩 지식 없어도 돼. 순서를 건너뛰지 마.

막히는 부분이 생기면 캡처해서 Claude한테 그대로 보여줘 — 그 자리에서 같이 고칠 수 있어.

---

## 지금 이 상태로도 미리보기는 가능해

`js/supabase-config.js`를 아직 안 건드렸어도 페이지는 열려. 자동으로
**"혼자 테스트 모드"**로 돌아가서 이 기기 안에서만 숫자가 쌓여.
디자인·애니메이션·체크인 흐름을 먼저 확인하고 싶으면 지금 index.html을
더블클릭해서 열어봐도 돼. (단, 이 모드에선 반 전체 공유가 안 됨 — 그래서 아래 세팅이 필요해.)

---

## STEP 1. Supabase 계정 & 프로젝트 만들기 (5분)

1. https://supabase.com 접속 → **Start your project** → GitHub 계정으로 로그인 (네가 쓰는 NATHAN18-ABLE 계정으로).
2. **New project** 클릭.
   - Name: `monggeuri` (아무 이름이나 OK)
   - Database Password: 아무거나 정해서 메모장에 저장해둬 (나중에 안 씀, 그냥 보관용)
   - Region: `Northeast Asia (Seoul)` 선택 (없으면 가까운 아시아 리전)
3. **Create new project** 누르고 1~2분 대기 (초기화 중).

## STEP 2. 테이블 & 함수 만들기 (SQL 붙여넣기 한 번)

1. 왼쪽 메뉴에서 **SQL Editor** 클릭 → **New query**.
2. 이 프로젝트 폴더의 `sql/setup.sql` 파일을 열어서 **전체 내용을 복사**.
3. SQL Editor에 붙여넣고 오른쪽 아래 **Run** 클릭.
4. "Success. No rows returned" 같은 메시지가 뜨면 성공.

**확인하기**: 왼쪽 메뉴 **Table Editor** → `class_progress` 테이블 클릭 →
`class_id = 3-1`, `total_count = 0`, `goal = 100` 행이 보이면 정상이야.
같은 화면에서 `checkins`, `guestbook` 테이블도 함께 생성되어 있어야 해.

## STEP 3. URL / anon key 복사하기

1. 왼쪽 메뉴 아래쪽 **Project Settings**(톱니바퀴) → **API**.
2. **Project URL** 복사 → 예: `https://abcdefgh.supabase.co`
3. **Project API keys** 항목에서 **anon / public** 키 복사 → `eyJ...`로 시작하는 긴 문자열.

> ⚠️ `service_role` 키는 절대 쓰지 마 (강력 권한이라 노출되면 위험함). 꼭 **anon** 키만.

## STEP 4. 코드에 붙여넣기

1. `js/supabase-config.js` 파일을 열어.
2. 이렇게 채워:

```js
window.MONGGEURI_CONFIG = {
  SUPABASE_URL: "여기에 Project URL 붙여넣기",
  SUPABASE_ANON_KEY: "여기에 anon key 붙여넣기",
  CLASS_ID: "3-1",
};
```

3. 저장.

## STEP 5. 연결 검증 (스모크 테스트) — 절대 건너뛰지 말 것

기능을 더 만들기 전에, **딱 이것부터 확인**해:

1. `index.html`을 브라우저(iPad Safari든 크롬이든)로 열어.
2. 화면 하단 "오늘 체크인 하기" 버튼을 눌러.
3. **성장 수조 숫자가 0 → 1로 올라가고**, 축하 팝업이 뜨면 성공.
4. Supabase 대시보드 **Table Editor → class_progress**로 가서 새로고침 →
   `total_count`가 1로 바뀌어 있으면, **실시간 공유 연결이 진짜 작동하는 것**.
5. (선택) 다른 기기(네 폰 vs 아이패드)로 같은 페이지를 열고 체크인 →
   두 기기 모두에서 숫자가 함께 올라가는지 확인.

여기서 안 되면 → 브라우저 콘솔(F12 또는 Safari 개발자 도구)에 뜨는 에러 메시지를
캡처해서 Claude한테 보여줘. `js/app.js`는 연결 실패 시 자동으로 "데모 모드" 경고를
콘솔에 남기게 만들어놨어서 원인 파악이 쉬워.

---

## STEP 6. GitHub에 올리기

1. GitHub(NATHAN18-ABLE)에서 새 레포지토리 생성 (예: `monggeuri-3-1`).
2. 이 프로젝트 폴더 전체를 업로드 (기존 eco-campaign 프로젝트 올릴 때 했던 방식 그대로).

## STEP 7. Netlify 배포

1. https://netlify.com → GitHub 계정으로 로그인.
2. **Add new site → Import an existing project** → 방금 만든 레포 선택.
3. Build command는 비워두고, Publish directory는 `/` (루트) 그대로 두고 **Deploy**.
4. 배포된 URL(예: `monggeuri-3-1.netlify.app`)로 접속해서 STEP 5 검증을 **배포된 실제 주소에서도 한 번 더** 해봐. (로컬에서 되던 게 배포 후 안 되는 경우가 가끔 있어서 꼭 재확인!)

## STEP 8. QR 코드 만들기

1. 아무 QR 생성 사이트(예: qr-code-generator.com)에서 Netlify 배포 URL을 입력해 QR 생성.
2. 다운로드 → 인쇄해서 **3학년 1반 수거함 옆**에 부착.

---

## 자주 막히는 부분

- **콘솔에 "데모 모드로 실행 중" 로그가 계속 뜬다** → `supabase-config.js`의 URL/KEY가 아직 placeholder이거나 오타. STEP 4 다시 확인.
- **Table Editor에서 숫자가 안 올라간다** → STEP 2 SQL이 에러 없이 끝까지 실행됐는지 SQL Editor 히스토리 확인.
- **CORS/네트워크 에러가 뜬다** → Project URL을 잘못 복사했을 가능성 (끝에 슬래시 `/` 붙었는지 확인, 없어야 함).
- **하루 지나야 하는데 스트릭이 안 올라간다** → 정상이야. 스트릭은 "어제 체크인 + 오늘 체크인"일 때만 올라가게 설계되어 있어서, 테스트하려면 기기 날짜를 하루 앞당겨서 확인하거나 그냥 다음날 실제로 확인해줘.

---

막히는 부분 생기면 언제든 다시 물어봐 — 다음 지시 기다릴게.
