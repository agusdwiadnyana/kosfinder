# Product Requirements Document (PRD): KosFinder v1

## 1. Masalah dan Tujuan yang Bisa Diukur
**Masalah:** Informasi kos tersebar di media sosial, grup WhatsApp, dan mulut ke mulut. Pencari kesulitan membandingkan harga serta fasilitas, sedangkan pemilik kesulitan memperbarui ketersediaan kamar secara tepat waktu.

**Tujuan Terukur (v1):**
1. Pencari dapat membuka daftar kos, memfilter, melihat detail, hingga menekan tombol kontak pemilik dalam **≤ 3 langkah** tanpa login.
2. Pembaruan sisa kamar (`available_rooms`) atau data kos oleh pemilik langsung tampil di sisi pencari dalam **< 5 detik** setelah tersimpan.
3. **100%** operasi tulis (`INSERT`, `UPDATE`, `DELETE`) data kos terlindungi kebijakan Row Level Security (RLS) sehingga hanya pemilik sah yang dapat memodifikasi datanya.

## 2. Pengguna
- **Pencari (Mahasiswa / Masyarakat):** Pengguna tanpa akun (*read-only*). Dapat melihat daftar, mencari/menyaring kos, melihat detail, dan menghubungi pemilik via WhatsApp/telepon.
- **Pemilik Kos:** Pengguna terautentikasi (`email + password`). Dapat mengelola (tambah, ubah, hapus) data kos miliknya sendiri.
- *Catatan:* Tidak ada peran Admin atau moderasi pada versi 1.

## 3. Scope Versi 1
### Masuk (In-Scope)
- Aplikasi Android (Flutter) dengan backend Supabase.
- Daftar kos publik tanpa login; urutan bawaan menempatkan kos tersedia / terbaru diperbarui di atas dengan *tie-breaker* deterministik.
- Pencarian berdasarkan area (dropdown daftar tetap + *fallback* pencarian teks bebas pada nama/area, *case-insensitive*).
- Filter berdasarkan harga maksimal/nominal per bulan, kategori penghuni (**Putra**, **Putri**, **Campur**), dan fasilitas (daftar chip/checkbox standar).
- Detail kos: harga per bulan, kategori, area, fasilitas, angka sisa kamar (`available_rooms`, divalidasi terhadap `total_rooms` bila ada; jika `0`, tampil badge **Penuh**), URL foto eksternal opsional (otomatis *fallback* ke placeholder/ikon kategori jika kosong/gagal muat), serta nomor WhatsApp/telepon (input `08...`, dinormalisasi ke `628...`) dengan tombol pintas WhatsApp/telepon.
- Autentikasi Pemilik: daftar dan masuk dengan `email + password` Supabase Auth (langsung aktif tanpa blokir verifikasi email bila konfigurasi proyek mengizinkan).
- Manajemen kos Pemilik: tambah, ubah (termasuk perbarui sisa kamar), dan *hard delete* (wajib konfirmasi) khusus untuk listing miliknya.

### TIDAK Masuk (Out-of-Scope)
- Pembayaran online, chat *in-app*, ulasan & rating, rekomendasi AI, verifikasi identitas pemilik, upload file foto biner ke storage, peta interaktif, peran Admin/moderasi, *soft delete*/arsip, rentang harga atau tarif harian/tahunan, serta alur lupa kata sandi (di luar cakupan wajib v1).

## 4. Non-Functional Requirements (NFR)
- **Keamanan:** Kebijakan RLS Supabase wajib menolak setiap `INSERT`/`UPDATE`/`DELETE` jika `auth.uid()` ≠ `owner_id` (dapat diuji dengan 2 akun pemilik berbeda).
- **Keandalan:** Saat koneksi gagal atau *timeout*, aplikasi menampilkan pesan kesalahan dan tombol coba lagi tanpa *crash* maupun menghapus isian formulir yang sedang diketik.
- **Kemudahan Pakai:** Pencari dapat menyaring hingga menghubungi pemilik dalam ≤ 3 ketukan; aksi hapus permanen wajib melewati dialog konfirmasi.
- **Performa:** Pemuatan daftar kos awal (≤ 20 item) dan penerapan filter selesai dalam ≤ 2 detik pada koneksi 4G standar.
- **Privasi:** Pencari tidak diminta login atau memberikan data pribadi; hanya nomor kontak kos yang dipublikasikan pemilik yang ditampilkan di halaman detail.

## 5. User Stories
- **US01:** Sebagai Pencari, saya ingin melihat daftar kos tanpa login dengan urutan yang konsisten, agar saya dapat langsung membandingkan pilihan yang ada.
- **US02:** Sebagai Pencari, saya ingin mencari berdasarkan area dan menyaring berdasarkan harga, kategori, serta fasilitas, agar saya cepat menemukan kos yang sesuai.
- **US03:** Sebagai Pencari, saya ingin melihat detail kos, sisa kamar, dan tombol pintas WhatsApp/telepon, agar saya dapat langsung menghubungi pemiliknya.
- **US04:** Sebagai Pemilik kos, saya ingin mendaftar dan masuk menggunakan email dan kata sandi, agar saya memiliki akses ke halaman pengelolaan kos saya.
- **US05:** Sebagai Pemilik kos, saya ingin menambah, mengubah sisa kamar/detail, dan menghapus kos saya, agar informasi kos selalu akurat.
- **US06:** Sebagai Pemilik kos, saya ingin akses ubah dan hapus dibatasi hanya pada kos milik saya, agar data saya aman dari pihak lain.

## 6. Acceptance Criteria
**US01 (Daftar Kos)**
- **US01-AC1 (Urutan & Tampil):** *Given* ada listing tersedia (`available_rooms > 0`) dan penuh (`available_rooms = 0`), *When* Pencari membuka aplikasi tanpa login, *Then* daftar tampil dengan kos tersedia/terbaru di atas secara deterministik dan kos dengan `available_rooms = 0` tetap tampil berlabel **Penuh**.
- **US01-AC2 (Data Kosong):** *Given* belum ada data kos di basis data, *When* Pencari membuka daftar kos, *Then* aplikasi menampilkan tampilan *empty state* yang informatif (bukan layar kosong atau error).
- **US01-AC3 (Koneksi Gagal):** *Given* perangkat tidak terhubung ke internet, *When* Pencari memuat daftar kos, *Then* aplikasi menampilkan pesan koneksi gagal beserta tombol **Coba Lagi**.

**US02 (Cari & Filter)**
- **US02-AC1 (Area & Filter Kombinasi):** *Given* daftar kos tersedia, *When* Pencari memilih area atau mengetik teks area/nama (*case-insensitive*) serta memilih filter kategori, batas harga bulanan, dan fasilitas, *Then* daftar hanya menampilkan kos yang memenuhi seluruh kriteria.
- **US02-AC2 (Hasil Kosong):** *Given* kombinasi pencarian/filter tidak cocok dengan data mana pun, *When* filter diterapkan, *Then* aplikasi menampilkan pesan tidak ada kos yang cocok beserta opsi reset filter.

**US03 (Detail & Kontak)**
- **US03-AC1 (Detail, Foto Fallback & Kontak):** *Given* kos memiliki URL foto kosong/rusak dan nomor `081234567890`, *When* Pencari membuka detail dan menekan tombol WhatsApp, *Then* foto menampilkan placeholder/ikon kategori dan aplikasi mengarahkan ke tautan WhatsApp bernomor `6281234567890`.
- **US03-AC2 (Koneksi Gagal):** *Given* koneksi terputus saat membuka detail kos, *When* halaman detail dimuat dari server, *Then* aplikasi menampilkan pesan gagal memuat dan tombol coba lagi tanpa *crash*.

**US04 (Autentikasi Pemilik)**
- **US04-AC1 (Daftar & Masuk Valid):** *Given* Pemilik berada di halaman autentikasi, *When* Pemilik mendaftar atau masuk dengan email dan kata sandi valid, *Then* sesi aktif tersimpan dan pengguna diarahkan ke daftar kos miliknya.
- **US04-AC2 (Kredensial Salah / Koneksi Gagal):** *Given* Pemilik memasukkan kata sandi salah atau koneksi terputus, *When* menekan tombol masuk, *Then* aplikasi menampilkan pesan kesalahan yang sesuai tanpa menutup aplikasi.

**US05 (CRUD Kos Milik Sendiri)**
- **US05-AC1 (Tambah/Ubah & Validasi Kamar):** *Given* Pemilik sudah login, *When* Pemilik mengisi data wajib (termasuk nomor `08...` dan `available_rooms <= total_rooms`) lalu menyimpan, *Then* data tersimpan di Supabase dan muncul di daftar Pencari.
- **US05-AC2 (Hapus Permanen):** *Given* Pemilik memilih salah satu kos miliknya, *When* menekan hapus dan menyetujui dialog konfirmasi, *Then* data terhapus permanen (*hard delete*) dari basis data dan tidak lagi tampil.
- **US05-AC3 (Koneksi Gagal Saat Simpan):** *Given* Pemilik mengirim formulir tambah/ubah saat offline, *When* permintaan gagal, *Then* pesan error muncul dan isian formulir tidak hilang.

**US06 (Proteksi Kepemilikan / RLS)**
- **US06-AC1 (Pemilik Mengubah Kos Milik Orang Lain):** *Given* Pemilik A sedang login dan mencoba mengirim permintaan `UPDATE` atau `DELETE` terhadap `id` kos milik Pemilik B (baik melalui API maupun manipulasi klien), *When* permintaan diproses Supabase, *Then* RLS menolak operasi (0 baris terpengaruh / error izin) dan data Pemilik B tetap utuh.
- **US06-AC2 (Isolasi Daftar Kelola):** *Given* Pemilik A membuka halaman kelola kos miliknya, *When* data dimuat, *Then* hanya kos dengan `owner_id` milik Pemilik A yang ditampilkan untuk diubah atau dihapus.

## 7. Daftar Pertanyaan (Hal yang Masih Ambigu)
1. Apa saja daftar tetap **area/kampus** dan **fasilitas standar** yang harus dimasukkan ke konfigurasi awal versi 1 (misalnya area sekitar kampus di Singaraja)?
2. Untuk validasi nomor WhatsApp/telepon, apakah input wajib diawali `08` dengan panjang digit tertentu, atau boleh juga diawali `628` / `+628` sebelum dinormalisasi?
3. Apakah ada batas panjang karakter untuk nama/deskripsi/alamat kos serta batas maksimum `total_rooms`?
4. Apakah pengaturan konfirmasi email pada dashboard proyek Supabase sudah/akan dinonaktifkan agar akun pemilik baru langsung aktif saat diuji?
