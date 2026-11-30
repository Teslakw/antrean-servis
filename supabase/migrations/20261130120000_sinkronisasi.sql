-- Sinkronisasi #14.
-- Tambah kunci idempoten dari perangkat dan path foto kondisi.
-- Jalankan setelah backup proyek. Aplikasi tetap local-first.

begin;

alter table public.services
  add column if not exists client_id uuid,
  add column if not exists photo_path text;

-- Baris yang dibuat sebelum #14 belum punya client_id. Isi dengan UUID supaya
-- perangkat tidak salah mencocokkan dan menimpa baris lain.
update public.services
set client_id = gen_random_uuid()
where client_id is null;

alter table public.services
  alter column client_id set not null;

create unique index if not exists idx_services_client_id
  on public.services (client_id);

commit;
