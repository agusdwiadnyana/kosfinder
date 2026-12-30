# Daftar Task: KosFinder v1

Setiap task dikerjakan satu per satu (1 task = 1 commit dengan ID task) dalam urutan *vertical slice*. Setiap akhir slice menghasilkan aplikasi yang dapat dijalankan.

## Slice 1: Daftar dan Detail Kos
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T01` | Inisialisasi dependensi (`provider`, `supabase_flutter`, `url_launcher`), pembacaan `--dart-define`, kerangka `main.dart`, dan `AboutScreen` (NIM & Nama). | `US01` (fondasi), `AGENTS.md` | `pubspec.yaml`, `lib/config/env.dart`, `lib/main.dart`, `lib/screens/about_screen.dart` | `flutter analyze`, `flutter test`, jalankan app di device/emulator dan buka `AboutScreen`. | `TODO` |
| `T02` | Buat model `Kos` (termasuk `isFull` & normalisasi `08...` → `628...`) dan `KosRepository.fetchPublicKos()` dengan urutan deterministik. | `US01-AC1`, `US03-AC1` | `lib/models/kos.dart`, `lib/repositories/kos_repository.dart`, `test/models/kos_test.dart` | `flutter test test/models/kos_test.dart`, `flutter analyze`. | `TODO` |
| `T03` | Buat `KosProvider` dan `HomeScreen` (daftar kos publik, badge **Penuh**, *empty state*, dan *error state* + tombol **Coba Lagi**). | `US01-AC1`, `US01-AC2`, `US01-AC3` | `lib/providers/kos_provider.dart`, `lib/screens/home_screen.dart`, `lib/main.dart`, `test/providers/kos_provider_test.dart` | `flutter test`, jalankan di device/emulator (uji daftar tampil, data kosong, dan mode offline). | `TODO` |
| `T04` | Buat `KosDetailScreen` (foto URL + fallback placeholder/ikon kategori, info lengkap, tombol WhatsApp/Telepon via `url_launcher`) dan navigasi dari `HomeScreen`. | `US03-AC1`, `US03-AC2` | `lib/screens/kos_detail_screen.dart`, `lib/screens/home_screen.dart`, `test/screens/kos_detail_screen_test.dart` | `flutter test`, jalankan di device/emulator, buka detail dan uji tombol WhatsApp (`628...`) & fallback foto. | `TODO` |

## Slice 2: Pencarian dan Filter
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T05` | Tambah daftar tetap area & fasilitas serta logika pencarian teks bebas (*case-insensitive*) dan filter (area, kategori, harga maks, fasilitas) di `KosProvider` & `KosRepository`. | `US02-AC1`, `US02-AC2` | `lib/constants/kos_constants.dart`, `lib/providers/kos_provider.dart`, `lib/repositories/kos_repository.dart`, `test/providers/kos_filter_test.dart` | `flutter test test/providers/kos_filter_test.dart`, `flutter analyze`. | `TODO` |
| `T06` | Tambah UI pencarian, dropdown area, filter kategori/harga/fasilitas, *empty state* hasil filter, dan tombol reset filter di `HomeScreen`. | `US02-AC1`, `US02-AC2` | `lib/screens/home_screen.dart`, `test/screens/home_filter_test.dart` | `flutter test`, jalankan di device/emulator, uji kombinasi filter, hasil kosong, dan reset filter. | `TODO` |

## Slice 3: Login Pemilik
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T07` | Buat `AuthRepository` dan `AuthProvider` untuk daftar, masuk (`email + password`), keluar, dan cek sesi aktif (`currentUser`). | `US04-AC1`, `US04-AC2` | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `lib/main.dart`, `test/providers/auth_provider_test.dart` | `flutter test test/providers/auth_provider_test.dart`, `flutter analyze`. | `TODO` |
| `T08` | Buat `AuthScreen` (daftar/masuk + pesan error) dan hubungkan tombol Pemilik di `HomeScreen` ke `AuthScreen` atau kerangka `OwnerDashboardScreen`. | `US04-AC1`, `US04-AC2` | `lib/screens/auth_screen.dart`, `lib/screens/home_screen.dart`, `lib/screens/owner_dashboard_screen.dart`, `test/screens/auth_screen_test.dart` | `flutter test`, jalankan di device/emulator, uji daftar/masuk valid, password salah, dan kondisi offline. | `TODO` |

## Slice 4: Tambah, Ubah, Hapus Kos Milik Sendiri
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T09` | Tambah `fetchOwnerKos`, `createKos`, `updateKos`, dan `deleteKos` di `KosRepository` & `KosProvider` dengan isolasi `owner_id` dan penanganan error RLS/jaringan. | `US05-AC1`, `US05-AC2`, `US05-AC3`, `US06-AC1`, `US06-AC2` | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/providers/owner_kos_test.dart` | `flutter test test/providers/owner_kos_test.dart`, uji proteksi RLS dengan 2 akun pemilik berbeda di Supabase. | `TODO` |
| `T10` | Lengkapi `OwnerDashboardScreen` (daftar kos milik sendiri, dialog konfirmasi *hard delete*, logout) dan buat `KosFormScreen` (validasi wajib, `08...`, harga angka, kategori, fasilitas, URL foto). | `US05-AC1`, `US05-AC2`, `US05-AC3`, `US06-AC2` | `lib/screens/owner_dashboard_screen.dart`, `lib/screens/kos_form_screen.dart`, `test/screens/kos_form_screen_test.dart` | `flutter test`, jalankan di device/emulator, uji tambah, edit, hapus dengan konfirmasi, dan gagal koneksi saat simpan. | `TODO` |

## Slice 5 (Bonus): Ketersediaan Kamar
| ID | Tujuan | Story & AC | File yang Boleh Diubah | Cara Menguji | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T11` | Tambah validasi `0 <= available_rooms <= total_rooms` di `KosFormScreen`, kontrol cepat update sisa kamar (`+`/`-`) di `OwnerDashboardScreen`, dan sinkronisasi status **Penuh** di tampilan Pencari. | `US01-AC1`, `US05-AC1` | `lib/screens/kos_form_screen.dart`, `lib/screens/owner_dashboard_screen.dart`, `lib/providers/kos_provider.dart`, `test/screens/room_availability_test.dart` | `flutter test`, jalankan di device/emulator, ubah sisa kamar ke `0` lalu verifikasi badge **Penuh** tampil di `HomeScreen` & `KosDetailScreen`. | `TODO` |
