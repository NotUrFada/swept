# Supabase setup for SwapCloset

1. Create a project at [supabase.com](https://supabase.com).
2. In **Settings → API** copy your **Project URL** and **anon public** key into `SupabaseConfig.swift` (replace `YOUR_PROJECT_REF` and `YOUR_ANON_KEY`), or set env vars `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
3. In the **SQL Editor**, run the following.

## SQL: tables

```sql
-- Profiles (one per auth user)
create table if not exists public.profiles (
  user_id text primary key,
  username text not null,
  display_name text not null,
  email text,
  avatar_color text not null default 'gray',
  avatar_url text,
  location text,
  has_completed_onboarding boolean default false,
  created_at timestamptz not null default now()
);

-- Closet items (per user)
create table if not exists public.closet_items (
  user_id text not null,
  item_id text not null,
  title text not null,
  brand text,
  size text,
  condition text not null,
  category text not null,
  estimated_value double precision not null,
  image_url text,
  description text,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (user_id, item_id)
);

-- Trades
create table if not exists public.trades (
  trade_id text primary key,
  trade_number text not null,
  from_user_id text not null,
  to_user_id text not null,
  item_ids_from_me text[] not null,
  item_ids_from_them text[] not null,
  status text not null,
  created_at timestamptz not null default now()
);

-- Optional: enable RLS and add policies (adjust as needed)
alter table public.profiles enable row level security;
alter table public.closet_items enable row level security;
alter table public.trades enable row level security;

-- Profiles: users can read all (discover), update/read own
create policy "Profiles read all" on public.profiles for select using (true);
create policy "Profiles insert own" on public.profiles for insert with check (auth.uid()::text = user_id);
create policy "Profiles update own" on public.profiles for update using (auth.uid()::text = user_id);

-- Closet: users can read all, insert/update/delete own
create policy "Closet read all" on public.closet_items for select using (true);
create policy "Closet insert own" on public.closet_items for insert with check (auth.uid()::text = user_id);
create policy "Closet update own" on public.closet_items for update using (auth.uid()::text = user_id);
create policy "Closet delete own" on public.closet_items for delete using (auth.uid()::text = user_id);

-- Trades: users can read/write their own trades (simplified)
create policy "Trades read own" on public.trades for select using (auth.uid()::text = from_user_id or auth.uid()::text = to_user_id);
create policy "Trades insert" on public.trades for insert with check (auth.uid()::text = from_user_id);
create policy "Trades update own" on public.trades for update using (auth.uid()::text = from_user_id or auth.uid()::text = to_user_id);
```

## Storage buckets

In **Storage** in the Supabase dashboard:

1. Create a bucket named **profiles** (public).
2. Create a bucket named **closet** (public).

Or via SQL:

```sql
insert into storage.buckets (id, name, public) values ('profiles', 'profiles', true), ('closet', 'closet', true);
-- Allow authenticated uploads (optional: add RLS policies on storage.objects)
```

## Auth

- In **Authentication → Providers** enable **Email** (and optionally **Confirm email** off for quick testing).
- No need for GoogleService-Info.plist; you can remove it from the Xcode target if you like.
