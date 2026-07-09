-- ============================================================
-- 몽글이 프로젝트 · Supabase 초기 세팅 스크립트
-- Supabase 대시보드 → SQL Editor → New query 에
-- 이 파일 내용을 통째로 붙여넣고 Run 누르면 끝.
-- ============================================================

-- 1) 우리 반 진행 상황을 담는 테이블 (반마다 한 줄)
create table if not exists class_progress (
  class_id    text primary key,
  total_count integer not null default 0,
  goal        integer not null default 100,
  updated_at  timestamptz not null default now()
);

-- 2) 하루 1회 체크인을 기록하는 테이블 (중복 체크인을 DB 단에서도 차단)
create table if not exists checkins (
  id            bigint generated always as identity primary key,
  class_id      text not null,
  device_id     text not null,
  checkin_date  date not null default (now() at time zone 'Asia/Seoul')::date,
  created_at    timestamptz not null default now(),
  unique (class_id, device_id, checkin_date)
);

-- 3) 3학년 1반 초기 행 생성 (goal 100 = 몽글이 완성 단계 목표치. 필요하면 숫자만 바꿔도 됨)
insert into class_progress (class_id, total_count, goal)
values ('3-1', 0, 100)
on conflict (class_id) do nothing;

-- 4) 체크인 처리 함수 (증가만 가능, 중복 방지, 원자적 처리)
--    RLS를 우회하는 SECURITY DEFINER로 만들어서
--    학생 기기(anon 권한)는 이 함수를 통해서만 카운트를 올릴 수 있게 함.
create or replace function checkin_and_increment(p_class_id text, p_device_id text)
returns table(inserted boolean, total_count integer, goal integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_inserted boolean := false;
  v_total integer;
  v_goal integer;
begin
  insert into checkins (class_id, device_id)
  values (p_class_id, p_device_id)
  on conflict (class_id, device_id, checkin_date) do nothing;

  if found then
    v_inserted := true;
  end if;

  if v_inserted then
    update class_progress
      set total_count = total_count + 1,
          updated_at = now()
      where class_id = p_class_id
      returning class_progress.total_count, class_progress.goal
      into v_total, v_goal;
  else
    select class_progress.total_count, class_progress.goal
      into v_total, v_goal
      from class_progress
      where class_id = p_class_id;
  end if;

  return query select v_inserted, v_total, v_goal;
end;
$$;

-- 5) 오늘 참여 인원 수를 세는 함수
create or replace function get_today_participants(p_class_id text)
returns integer
language sql
security definer
set search_path = public
as $$
  select count(distinct device_id)::integer
  from checkins
  where class_id = p_class_id
    and checkin_date = (now() at time zone 'Asia/Seoul')::date;
$$;

-- 6) 보안 규칙(RLS) 활성화
alter table class_progress enable row level security;
alter table checkins enable row level security;

-- class_progress: 누구나 읽기만 가능. 직접 쓰기는 막고 함수로만 변경.
drop policy if exists "class_progress_select" on class_progress;
create policy "class_progress_select" on class_progress
  for select using (true);

-- checkins: 직접 읽기/쓰기 모두 막음 (함수를 통해서만 접근)
-- (정책을 아예 만들지 않으면 RLS가 기본적으로 전부 차단함)

-- 7) 학생 기기(anon)가 함수를 실행할 수 있도록 권한 부여
grant execute on function checkin_and_increment(text, text) to anon;
grant execute on function get_today_participants(text) to anon;

-- ============================================================
-- 방명록 (guestbook)
-- ============================================================

-- 8) 방명록 테이블
create table if not exists guestbook (
  id          bigint generated always as identity primary key,
  class_id    text not null,
  device_id   text not null,
  nickname    text,
  message     text not null,
  created_at  timestamptz not null default now()
);

alter table guestbook enable row level security;

-- 누구나 읽기는 가능 (다 같이 보는 게 방명록의 목적이니까)
drop policy if exists "guestbook_select" on guestbook;
create policy "guestbook_select" on guestbook
  for select using (true);

-- 직접 쓰기는 막고, 아래 함수를 통해서만 작성 가능
-- (글자수 제한 80자 + 기기당 하루 3개 제한을 서버에서도 강제)
create or replace function add_guestbook_message(
  p_class_id text,
  p_device_id text,
  p_nickname text,
  p_message text
)
returns table(success boolean, reason text)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer;
  v_message text;
  v_nickname text;
begin
  v_message := trim(p_message);
  v_nickname := nullif(trim(coalesce(p_nickname, '')), '');

  if v_message = '' then
    return query select false, 'empty';
    return;
  end if;

  if length(v_message) > 80 then
    v_message := left(v_message, 80);
  end if;

  select count(*) into v_count
  from guestbook
  where class_id = p_class_id
    and device_id = p_device_id
    and created_at::date = (now() at time zone 'Asia/Seoul')::date;

  if v_count >= 3 then
    return query select false, 'rate_limited';
    return;
  end if;

  insert into guestbook (class_id, device_id, nickname, message)
  values (p_class_id, p_device_id, v_nickname, v_message);

  return query select true, 'ok';
end;
$$;

grant execute on function add_guestbook_message(text, text, text, text) to anon;

-- ============================================================
-- ⚠️ 참고: 방명록은 자동 욕설/비속어 필터가 없어. 학생들이 자유롭게
-- 쓰는 공간이니, Table Editor에서 guestbook 테이블을 가끔 들여다보고
-- 부적절한 글은 그 행을 직접 삭제해주면 돼.
-- ============================================================

-- ============================================================
-- 여기까지 실행하면 끝.
-- 확인 1: Table Editor에서 class_progress 테이블에
--        3-1 / total_count 0 / goal 100 행이 보이면 성공.
-- 확인 2: Table Editor에서 guestbook 테이블이 생성되어 있으면 성공.
-- ============================================================
