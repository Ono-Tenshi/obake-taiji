-- 遊び心（オバケ退治）デモ版クリア特典：「作ってほしいキャラ」のお願いを受け取るテーブル。
-- Supabase の SQL Editor にこのファイルをまるごとはりつけて Run する（1回だけ）。
--
-- ・テーブルは RLS をオンにして、ポリシーは作らない → ブラウザから直接は読めないし、書けない。
-- ・送るときは send_char_request()、読むときは list_char_requests() を使う。
-- ・list_char_requests() はテスト用パスワードが合っているときだけ一覧を返す
--   （パスワードそのものは書かず、SHA-256 のハッシュだけをくらべる）。

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.char_requests (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),
  user_name   text not null check (char_length(user_name) between 1 and 20),
  idea        text not null check (char_length(idea) between 1 and 400),
  clear_diff  text not null check (clear_diff in ('easy', 'normal', 'hard', 'mil'))
);

alter table public.char_requests enable row level security;
revoke all on table public.char_requests from anon, authenticated;

-- お願いを送る（だれでも呼べる。1分間に30件までにしておく）
create or replace function public.send_char_request(p_name text, p_idea text, p_diff text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  n text := left(btrim(coalesce(p_name, '')), 20);
  i text := left(btrim(coalesce(p_idea, '')), 400);
begin
  if n = '' or i = '' then raise exception 'empty'; end if;
  if p_diff not in ('easy', 'normal', 'hard', 'mil') then raise exception 'bad diff'; end if;
  if (select count(*) from public.char_requests where created_at > now() - interval '1 minute') >= 30 then
    raise exception 'busy';
  end if;
  insert into public.char_requests (user_name, idea, clear_diff) values (n, i, p_diff);
end;
$$;

-- 届いたお願いを見る（テスト用パスワードが合っているときだけ）
create or replace function public.list_char_requests(p_pw text)
returns setof public.char_requests
language plpgsql
security definer
set search_path = public, extensions
as $$
begin
  if encode(digest(coalesce(p_pw, ''), 'sha256'), 'hex') <> '9748e1f447b623731a8723833a02a38a379386463fdedf6f129c70deb07d32ec' then
    raise exception 'forbidden';
  end if;
  return query select * from public.char_requests order by created_at desc limit 300;
end;
$$;

revoke all on function public.send_char_request(text, text, text) from public;
revoke all on function public.list_char_requests(text) from public;
grant execute on function public.send_char_request(text, text, text) to anon, authenticated;
grant execute on function public.list_char_requests(text) to anon, authenticated;
