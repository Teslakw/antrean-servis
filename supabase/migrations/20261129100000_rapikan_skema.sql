-- Perapian skema Supabase, tiket #31.
-- Migrasi baru, tidak mengubah dua migrasi yang sudah pernah dijalankan.
-- Jalankan setelah backup proyek dari dashboard.

begin;

-- 1. Indeks daftar antrean.
-- Aplikasi mengurutkan date_in terbaru, lalu id terbesar (docs/DATA-MODEL.md).
-- Indeks gabungan ini melayani urutan itu sekaligus predikat date_in saja,
-- sehingga idx_services_date_in menjadi redundan dan dihapus.
create index if not exists idx_services_date_in_id
  on public.services (date_in desc, id desc);

drop index if exists public.idx_services_date_in;

-- 2. Sisa akses anon pada sequence.
-- Tabel sudah dicabut dari anon di migrasi init, sequence belum.
revoke all on public.service_queue_seq from anon;

-- Pengguna yang login tetap bisa memakai sequence untuk insert.
grant usage on public.service_queue_seq to authenticated;

-- 3. status_history bersifat append-only.
-- Tidak ada policy update/delete untuk authenticated, jadi sekalian dicabut di
-- level privilege. Menghapus servis tetap menghapus riwayatnya lewat cascade.
revoke update, delete on public.status_history from authenticated;

commit;
