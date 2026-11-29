-- Uji skema Supabase untuk tiket #31.
-- Jalankan di SQL Editor proyek brave-service SETELAH migrasi
-- 20261129100000_rapikan_skema.sql. Bagian anon sengaja menghasilkan error.
-- Data uji dibersihkan di bagian paling bawah.

-- 1. Insert servis baru. queue_seq dari sequence, queue_code dari trigger.
-- Di proyek kosong hasilnya SRV-001. Kalau sudah ada data, nomor melanjutkan.
insert into public.services
  (customer_name, phone, device_type, brand, complaint)
values
  ('Uji Skema', '081234567890', 'laptop', 'Lenovo', 'Uji migrasi #31')
returning id, queue_seq, queue_code, status, date_in, created_at, updated_at;

-- Riwayat pertama juga ditulis aplikasi, bukan trigger database.
insert into public.status_history (service_id, from_status, to_status)
select id, null, 'diterima'
from public.services
where customer_name = 'Uji Skema';

-- 2. Perubahan status ditulis aplikasi, bukan trigger database.
-- Ini keputusan desain tiket #31: lokal sqflite sudah menulis riwayat dalam
-- transaksi yang sama (#8), jadi trigger di server akan menggandakan baris
-- saat sinkronisasi #14. Tiru pola itu di sini.
begin;

update public.services
set status = 'dicek'
where queue_code = (select queue_code from public.services
                    where customer_name = 'Uji Skema')
returning id, status, updated_at;

insert into public.status_history (service_id, from_status, to_status)
select id, 'diterima', 'dicek'
from public.services
where customer_name = 'Uji Skema';

commit;

-- Riwayat harus berisi dua baris: diterima (null -> diterima) dan dicek.
select h.from_status, h.to_status, h.changed_at
from public.status_history h
join public.services s on s.id = h.service_id
where s.customer_name = 'Uji Skema'
order by h.changed_at, h.id;

-- 3. Riwayat append-only: update dan delete harus ditolak.
-- Jalankan sebagai authenticated, bukan sebagai postgres/SQL Editor owner.
set role authenticated;
update public.status_history set note = 'coba ubah';
delete from public.status_history;
reset role;

-- 4. Anon tidak boleh membaca maupun menulis.
-- Diharapkan gagal dengan "permission denied for table services".
set role anon;
select count(*) from public.services;
select count(*) from public.status_history;
reset role;

-- 5. Kondisi RLS dan indeks setelah migrasi.
select tablename, rowsecurity
from pg_tables
where schemaname = 'public' and tablename in ('services', 'status_history');

select tablename, policyname, roles, cmd
from pg_policies
where schemaname = 'public'
order by tablename, policyname;

select indexname, indexdef
from pg_indexes
where schemaname = 'public' and tablename in ('services', 'status_history')
order by indexname;

-- 6. Bersihkan data uji. Riwayat ikut terhapus lewat cascade.
delete from public.services where customer_name = 'Uji Skema';

select count(*) as sisa_uji from public.services where customer_name = 'Uji Skema';
