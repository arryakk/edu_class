-- Jalankan SQL ini di Supabase SQL Editor untuk mengaktifkan:
-- 1. Forum Diskusi Kelas real-time antar HP (berdasarkan token/class_code yang sama)
-- 2. Materi Kuliah yang diunggah dosen agar bisa dilihat & di-download mahasiswa

create extension if not exists pgcrypto;

-- ============================================================================
-- 1. TABEL FORUM POSTS & FORUM REPLIES
-- ============================================================================
create table if not exists public.forum_posts (
  id uuid primary key default gen_random_uuid(),
  class_id text not null,
  class_code text not null,
  class_name text not null,
  author_id uuid references auth.users(id) on delete set null,
  author_name text not null,
  title text not null,
  content text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_forum_posts_class_code
  on public.forum_posts (class_code, created_at desc);

create table if not exists public.forum_replies (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.forum_posts(id) on delete cascade,
  author_id uuid references auth.users(id) on delete set null,
  author_name text not null,
  message text not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_forum_replies_post_id
  on public.forum_replies (post_id, created_at asc);

-- RLS Policies untuk Forum (pengguna login yang tergabung dapat membaca & menulis)
alter table public.forum_posts enable row level security;
alter table public.forum_replies enable row level security;

drop policy if exists "Authenticated users can read forum posts" on public.forum_posts;
create policy "Authenticated users can read forum posts"
  on public.forum_posts for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can create forum posts" on public.forum_posts;
create policy "Authenticated users can create forum posts"
  on public.forum_posts for insert
  to authenticated
  with check (auth.uid() is not null);

drop policy if exists "Authenticated users can read forum replies" on public.forum_replies;
create policy "Authenticated users can read forum replies"
  on public.forum_replies for select
  to authenticated
  using (true);

drop policy if exists "Authenticated users can create forum replies" on public.forum_replies;
create policy "Authenticated users can create forum replies"
  on public.forum_replies for insert
  to authenticated
  with check (auth.uid() is not null);

-- ============================================================================
-- 2. TABEL MATERIALS (OPSIONAL UNTUK MATERI YANG DIUNGGAH DOSEN)
-- ============================================================================
create table if not exists public.materials (
  id uuid primary key default gen_random_uuid(),
  class_id text not null,
  class_name text not null,
  title text not null,
  summary text not null default '',
  week_label text not null default 'Minggu 1',
  file_type text not null default 'PDF',
  duration_or_pages text not null default '-',
  file_name text,
  file_url text,
  content_body text,
  created_at timestamptz not null default now()
);

alter table public.materials enable row level security;

drop policy if exists "Authenticated users can read materials" on public.materials;
create policy "Authenticated users can read materials"
  on public.materials for select
  to authenticated
  using (true);
