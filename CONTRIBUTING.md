# Panduan Kontribusi

Baru pertama kali? Pasang lingkungan lebih dulu lewat `docs/SETUP.md`, lalu kembali ke sini.

## Alur tiket

1. Ambil tiket dari GitHub Issues yang tidak berlabel `blocked`.
2. Tulis komentar "saya ambil" supaya tidak dikerjakan dua orang.
3. Buat branch dari `main`: `git checkout -b 3-daftar-antrean`.
4. Kerjakan, lalu jalankan `flutter analyze` dan `flutter test`.
5. Push branch sendiri, buka pull request, isi template, tulis `Closes #3`.
6. Tunggu Review gate memberi label `lulus`.
7. Minta review minimal satu anggota lain. Setelah disetujui, merge.
8. Baru ambil tiket berikutnya.

Jangan push langsung ke `main`. Jangan memakai branch orang lain. Untuk pekerjaan UI, baca `docs/team/UI-BRIEF.md` lebih dulu.

## Commit

Satu commit satu perubahan yang bisa dijelaskan. Format pesan:

```
feat(antrean): tampilkan badge lewat waktu
fix(form): tolak nomor HP 14 digit
docs(kontrak): tambah method historyFor
test(provider): uji ringkasan pendapatan
```

Awalan yang dipakai: `feat`, `fix`, `docs`, `test`, `chore`.

## Pull request

- Judul sama dengan isi tiket, bukan "update".
- Deskripsi menjawab: apa yang berubah, cara menguji, dan tiket mana yang ditutup.
- Sertakan tangkapan layar untuk perubahan tampilan.
- Pull request kecil lebih cepat direview. Kalau tiket besar, pecah jadi dua pull request.

## Review

Reviewer memeriksa empat hal:

1. Perilaku sesuai kriteria tiket.
2. Tidak ada aturan bisnis yang ditulis ulang di widget.
3. Tidak ada data pelanggan asli, kredensial, atau angka karangan.
4. `flutter analyze` dan `flutter test` lulus.

## Label

| Label | Arti |
|---|---|
| `fe` | Pekerjaan tampilan |
| `be` | Pekerjaan data dan logic |
| `bonus` | Nilai tambah, dikerjakan setelah MVP |
| `blocked` | Menunggu tiket lain |
| `bug` | Perilaku salah |
| `docs` | Dokumentasi |
| `owner` | Tiket untuk Teslakw |
| `mangde` | Tiket untuk Mangde |
| `mahesa` | Tiket untuk Mahesa |
| `tahap-1` sampai `tahap-4` | Urutan pengerjaan |
| `lulus` | Pull request lolos Review gate |
| `revisi` | Pull request belum lolos Review gate |

## Aturan yang sering terlupa

- Jangan commit `android/local.properties`, `*.jks`, atau `.env`.
- Jangan menaikkan versi paket tanpa alasan di tiket.
- Jangan mengubah skema database tanpa memperbarui `docs/DATA-MODEL.md` dan menaikkan versi database.

## Papan proyek

Buat GitHub Project tipe Board dengan empat kolom: Todo, Dikerjakan, Review, Selesai. Tambahkan semua issue ke board, lalu pindahkan kartu sesuai keadaan. Kalau `gh` menolak karena scope, jalankan `gh auth refresh -s project,read:project` sekali.

## Menambah anggota

Pemilik repo menambahkan dua anggota lain lewat Settings, Collaborators, Add people. Setelah itu mereka bisa mengambil tiket dan push branch.

## Saat menutup tiket

1. Cek tiket lain yang mencantumkan nomor tiket ini di baris **Tergantung**.
2. Hapus label `blocked` dari tiket yang sekarang bisa dimulai.
3. Tulis komentar singkat di tiket itu bahwa penghalangnya sudah selesai.
