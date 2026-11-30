# Keputusan Teknis

Catatan keputusan yang sudah diambil, alasannya, dan akibatnya. Format ringkas, satu keputusan satu bagian. Kalau keputusan berubah, tambahkan bagian baru, jangan hapus yang lama.

## ADR-001: Data lokal dengan sqflite

**Konteks:** konter servis sering tidak punya internet stabil.

**Keputusan:** data disimpan di perangkat memakai sqflite. Aplikasi berjalan penuh tanpa jaringan.

**Akibat:** tidak ada data bersama antarperangkat. Sinkronisasi hanya lewat API di tahap cadangan. Cadangan data manual belum ada.

## ADR-002: Provider untuk state management

**Konteks:** tiga orang mengerjakan aplikasi kecil, dua di antaranya masih awal dengan Flutter.

**Keputusan:** memakai `provider` dan `ChangeNotifier`, bukan Riverpod atau BLoC.

**Akibat:** sedikit kode boilerplate dan mudah dibaca. Tidak ada auto-dispose atau code generation, jadi provider didaftarkan manual di `main.dart`.

## ADR-003: Uang bertipe integer

**Konteks:** rupiah tidak punya pecahan sen dalam praktik konter.

**Keputusan:** semua biaya bertipe `int` rupiah.

**Akibat:** tidak ada galat pembulatan floating point. Input dengan titik ribuan diurai oleh `parseRupiah`.

## ADR-004: Pendapatan dihitung saat barang diambil

**Konteks:** konter menerima uang saat pelanggan mengambil perangkat.

**Keputusan:** `summaryFor` menjumlahkan `final_cost` servis yang `date_taken` jatuh pada hari itu.

**Akibat:** servis yang selesai tetapi belum diambil tidak masuk pendapatan. Kalau kebiasaan konter berbeda, ubah definisi di `docs/DATA-MODEL.md` dan di provider.

## ADR-005: Status hanya maju

**Konteks:** riwayat status dipakai untuk menjawab pelanggan dan menghitung ringkasan.

**Keputusan:** status hanya maju satu langkah, tanpa lompat dan tanpa mundur.

**Akibat:** salah tekan tidak bisa diperbaiki lewat UI. Koreksi dilakukan dengan menghapus data (hanya untuk `Diterima` dan `Dicek`) atau menambah fitur koreksi di kemudian hari.

## ADR-006: Filter dan pencarian di memori

**Konteks:** jumlah servis satu konter hanya ratusan sampai beberapa ribu baris.

**Keputusan:** provider memuat semua baris, lalu menyaring di memori.

**Akibat:** aturan pencarian hanya ada di satu tempat dan mudah diuji. Di atas sekitar 2.000 baris, pindahkan penyaringan ke query database.

## ADR-007: Tanpa login di MVP

**Konteks:** satu HP dipakai bergantian di konter, dan waktu pengerjaan terbatas.

**Keputusan:** tidak ada autentikasi di MVP.

**Akibat:** siapa pun yang memegang HP bisa mengubah data. Login baru relevan bila API dan sinkronisasi dikerjakan.

## ADR-008: API hanya setelah MVP lulus uji

**Konteks:** sinkronisasi menambah pekerjaan besar dan berisiko menunda fitur wajib.

**Keputusan:** Supabase atau mockapi.io hanya dikerjakan setelah MVP dan nilai tambah lulus uji.

**Akibat:** tugas tetap bisa dikumpulkan tanpa API. Kalau API dikerjakan, dipakai pola local-first dengan `updated_at` terbaru menang.

## ADR-009: Supabase sebagai backend awal

**Konteks:** aplikasi perlu menyimpan data untuk dibuka dari beberapa perangkat. Mockapi.io tidak punya autentikasi dan aturan akses, sedangkan data pelanggan tidak boleh terbuka bagi siapa pun yang tahu URL.

**Keputusan:** memakai Supabase untuk backend. Tahap ini hanya setup awal: skema, RLS, auth, dan config. Aplikasi tetap local-first dengan sqflite. Sinkronisasi belum dikerjakan.

**Akibat:** perlu layar login dan repository remote di tahap berikutnya. Anon key aman dipakai hanya jika RLS aktif. Data pelanggan tetap bisa dibaca offline dari sqflite.

## ADR-010: Login email minimal untuk sinkronisasi

**Konteks:** RLS Supabase hanya mengizinkan `authenticated`; sinkronisasi tidak bisa diuji tanpa sesi login. Google dan onboarding belum diputuskan.

**Keputusan:** #14 memakai login email minimal untuk 2 sampai 3 perangkat konter. Google Sign-In, onboarding, dan pengelolaan akun tetap di #45.

**Akibat:** #14 bisa diuji tanpa menunggu seluruh lingkup #45. Tidak ada akun palsu; kredensial hanya lewat `--dart-define` dan tidak masuk repo.

## ADR-011: Kode antrean server berwenang

**Konteks:** dua perangkat offline bisa membuat `SRV-004` yang sama; `queue_code` unik di database remote.

**Keputusan:** server berwenang atas kode final. Kode lokal dipakai sementara saat offline; setelah push pertama, server dapat memberi kode final dan perangkat memperbarui baris lokal. Format tetap `SRV-NNN`.

**Akibat:** kode yang sudah tercetak bisa berubah sekali bila terjadi tabrakan. Nota sebaiknya dibuat setelah sinkronisasi awal selesai; perubahan kode dicatat di log debug.
