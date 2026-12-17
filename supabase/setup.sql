-- 遊び心（オバケ退治）のセーブ用のテーブル。
-- Supabase の SQL Editor にはりつけて Run する。
create table if not exists public.ghost_saves (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  username   text not null,
  hi         integer not null default 0,          -- ハイスコア
  clears     jsonb   not null default '{}'::jsonb, -- 50面をクリアしたキャラ
  unlocks    jsonb   not null default '{}'::jsonb, -- 解放したキャラ
  progress   jsonb,                                -- つづきから
  updated_at timestamptz not null default now()
);

-- 本人だけが自分のセーブを読み書きできる（RLS）
alter table public.ghost_saves enable row level security;

drop policy if exists "自分のセーブを見る" on public.ghost_saves;
drop policy if exists "自分のセーブを作る" on public.ghost_saves;
drop policy if exists "自分のセーブを更新" on public.ghost_saves;

create policy "自分のセーブを見る" on public.ghost_saves
  for select using (auth.uid() = user_id);
create policy "自分のセーブを作る" on public.ghost_saves
  for insert with check (auth.uid() = user_id);
create policy "自分のセーブを更新" on public.ghost_saves
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
