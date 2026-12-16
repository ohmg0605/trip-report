-- 생도 국외여행 보고서: Supabase 데이터베이스 설정
-- Supabase 대시보드 > SQL Editor > New query 에 이 파일 전체를 붙여 넣고 Run 을 누르세요.
-- 여러 번 실행해도 안전합니다.

create extension if not exists pgcrypto with schema extensions;

-- 생도 한 명당 한 줄. data 에 내 정보, 실적, 여행 카드가 통째로 들어갑니다.
create table if not exists public.cadets (
  id         text primary key check (id ~ '^\d{7}$'),   -- 교번
  name       text not null,                            -- 이름
  pw_hash    text not null,                            -- 비밀번호 (암호화되어 저장)
  data       jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 표는 바깥에서 직접 읽거나 쓸 수 없게 잠그고, 아래 두 함수로만 접근합니다.
alter table public.cadets enable row level security;
revoke all on public.cadets from anon, authenticated;

-- 들어가기: 처음이면 새로 만들고, 있으면 이름과 비밀번호를 확인한 뒤 저장된 내용을 돌려줍니다.
create or replace function public.cadet_login(p_id text, p_name text, p_pw text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  r public.cadets;
  nm text := btrim(coalesce(p_name, ''));
begin
  if coalesce(p_id, '') !~ '^\d{7}$' then raise exception '교번은 7자리 숫자로 넣어 주세요.'; end if;
  if nm = '' then raise exception '이름을 넣어 주세요.'; end if;
  if length(coalesce(p_pw, '')) < 4 then raise exception '비밀번호는 4자 이상으로 넣어 주세요.'; end if;

  insert into public.cadets (id, name, pw_hash)
  values (p_id, nm, crypt(p_pw, gen_salt('bf')))
  on conflict (id) do nothing;
  if found then
    return jsonb_build_object('created', true, 'data', '{}'::jsonb);
  end if;

  select * into r from public.cadets where id = p_id;
  if r.name <> nm then raise exception '이 교번에 저장된 이름과 달라요.'; end if;
  if r.pw_hash <> crypt(p_pw, r.pw_hash) then raise exception '비밀번호가 맞지 않아요.'; end if;
  return jsonb_build_object('created', false, 'data', r.data);
end;
$$;

-- 저장: 비밀번호가 맞을 때만 내 기록을 덮어씁니다.
create or replace function public.cadet_save(p_id text, p_pw text, p_data jsonb)
returns void
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  r public.cadets;
begin
  select * into r from public.cadets where id = p_id;
  if not found or r.pw_hash <> crypt(coalesce(p_pw, ''), r.pw_hash) then
    raise exception '다시 들어가 주세요. (교번이나 비밀번호 확인 실패)';
  end if;
  update public.cadets set data = coalesce(p_data, '{}'::jsonb), updated_at = now() where id = p_id;
end;
$$;

revoke all on function public.cadet_login(text, text, text) from public;
revoke all on function public.cadet_save(text, text, jsonb) from public;
grant execute on function public.cadet_login(text, text, text) to anon, authenticated;
grant execute on function public.cadet_save(text, text, jsonb) to anon, authenticated;
