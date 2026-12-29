# Changelog
## gate-2

Video: <https://youtu.be/4aDTUU-fqps>

### Ringkasan fitur

- **Data dari server lewat REST.** Sewa (`rentals`) disimpan di Supabase dan diakses lewat request HTTP langsung (paket `http`), tanpa SDK: baca daftar, buat atau perbarui (`POST` dengan upsert), dan hapus (`DELETE`). Layar baru "Riwayat Sewa" menampilkan, menyelesaikan, dan menghapus sewa.
- **Autentikasi.** Daftar dan masuk lewat endpoint auth Supabase. Token disimpan di `flutter_secure_storage`, tetap ada setelah aplikasi ditutup, dan diperbarui otomatis saat hampir kedaluwarsa.
- **Penyimpanan lokal.** Data sewa dan antrean perubahan disimpan di `shared_preferences`, dipisah per akun, dan bertahan setelah aplikasi ditutup.
- **Tetap berfungsi saat offline.** Data yang pernah dimuat tetap terbaca tanpa jaringan. Perubahan saat offline masuk antrean dan dikirim otomatis ketika jaringan kembali (dicoba tiap 15 detik dan saat aplikasi dibuka lagi), ditandai ikon awan di riwayat.
- **Kegagalan dibedakan.** Tidak ada jaringan (banner offline), sesi berakhir (kembali ke layar masuk dengan penjelasan), data ditolak server (banner merah dengan alasan), dan server bermasalah (banner terpisah) punya ikon, warna, dan kalimat berbeda.
- **Sudah diuji** sesuai daftar verifikasi G2: sewa muncul di tabel server, sesi bertahan setelah aplikasi ditutup, data lama terbaca di mode pesawat, perubahan saat offline terkirim setelah jaringan kembali, token yang dirusak menghasilkan pesan sesi berakhir, data tidak valid ditolak dengan pesan khusus, dan URL yang salah tidak membuat aplikasi crash.

### Keputusan teknis

- **Satu entitas di server (`rentals`).** Daftar mobil tetap lokal; status mobil dihitung dari sewa yang aktif, jadi tidak ada dua sumber kebenaran.
- **REST langsung, tanpa SDK.** `ApiClient` menerjemahkan setiap jawaban menjadi salah satu jenis pengecualian (jaringan, sesi berakhir, ditolak, server bermasalah, belum dikonfigurasi) supaya layar bisa menampilkannya secara berbeda, bukan satu "terjadi kesalahan".
- **Offline-first.** Setiap perubahan langsung berlaku dan disimpan lokal, lalu masuk antrean. Antrean menyimpan satu perubahan per id sewa (yang terbaru menggantikan yang lama), dan sebuah perubahan hanya dihapus dari antrean bila tidak ada perubahan lebih baru atas id yang sama selama pengiriman.
- **Aman dikirim ulang.** Id sewa (UUID) dibuat di aplikasi dan pengiriman memakai upsert, sehingga mengirim dua kali tidak membuat duplikat. Menghapus baris yang tidak ada tetap sukses.
- **Penyelesaian konflik sederhana.** Server dianggap benar, kecuali untuk perubahan yang masih menunggu di antrean. Akibatnya, dua perangkat yang menyewa mobil yang sama saat offline bisa menghasilkan dua sewa aktif untuk satu mobil; ini batas yang disadari di gate ini.
- **Keamanan data.** Row Level Security membatasi tiap pengguna pada sewanya sendiri, dengan izin tabel untuk peran `authenticated`. URL dan kunci publik dibaca lewat `--dart-define-from-file=env.json`; `env.json` ada di `.gitignore`, sehingga tidak masuk repo.
- **Data lokal dipisah per akun** dan tidak dihapus saat keluar, supaya perubahan yang belum terkirim tidak hilang bila akun yang sama masuk lagi.
- **Token dirusak dan data tidak valid bisa diuji lewat menu debug** (hanya di mode debug).
- **Pengaturan Gradle `kotlin.incremental=false`** ditambahkan karena proyek dan cache paket berada di drive yang berbeda di Windows, yang membuat kompilasi Kotlin gagal.

### Deklarasi AI

- **Alat:** Claude (Anthropic).
- **Dipakai untuk:** merancang arsitektur G2 (klien REST, penanganan jenis kegagalan, antrean offline, penyimpanan lokal), membantu menelusuri error build dan konfigurasi Supabase.
- **Verifikasi:** seluruh daftar verifikasi G2 dijalankan sendiri di emulator, dan `flutter analyze` dijalankan pada kode akhir.

## gate-1

Video: https://youtu.be/Y2_vcC6OW_U

### Ringkasan fitur

- **Satu alur utama utuh.** Pengguna memilih mobil, mengisi nama penyewa dan durasi, lalu menyimpan; status mobil berubah menjadi "Disewa" di daftar dan beranda, dan sewa dapat diselesaikan sampai mobil tersedia lagi. Data hidup di memori.
- **Navigasi antar layar.** Tiga layar: beranda, daftar mobil, dan form peminjaman, dihubungkan lewat `Navigator.push` dan `Navigator.pop`.
- **Tampilan terpisah dari data.** `RentalStore` (`ChangeNotifier`) memegang daftar mobil dan sewa serta fungsi membuat dan menyelesaikan sewa; `RentalScope` menyediakannya ke layar. Widget hanya membaca dan memanggil fungsinya.
- **Bertahan di tiga konfigurasi layar.** Beranda bisa digulir, lebar konten daftar dan form dibatasi agar tidak membentang di layar lebar, dan form memakai `ListView`. Sudah diuji di ponsel potret, ponsel landscape (beranda, daftar, dan form), dan emulator tablet atau jendela lebar, serta dengan skala teks sistem 150%: tidak ada overflow, teks terpotong, atau tombol yang keluar layar. Form juga diuji dengan masukan kosong dan tidak valid, dan alur sewa dijalankan tiga kali berturut-turut tanpa crash.

### Keputusan teknis

- **State memakai `ChangeNotifier` dan `InheritedNotifier` bawaan Flutter**, tanpa paket tambahan. Cukup untuk G1, dan polanya sama dengan Provider sehingga mudah dipindah kalau nanti dibutuhkan.
- **`RentalScope` dipasang di atas `MaterialApp`** supaya layar yang dibuka lewat `Navigator.push` tetap bisa mengakses `RentalStore`.
- **Aturan bisnis tetap di model.** `Rental` menolak mobil yang sedang disewa dan durasi yang tidak positif dengan `RentalException`; layar menangkapnya dan menampilkan pesannya, jadi aplikasi tidak crash.
- **Dropdown mobil menampilkan semua mobil, yang sedang disewa dinonaktifkan**, bukan disaring. Dengan begitu nilai yang terpilih selalu ada di dalam daftar saat store berubah.
- **Validasi durasi** hanya menerima angka bulat 1 sampai 365 (`digitsOnly` dan pemeriksaan rentang).
- **Tata letak:** `ContentWidth` membatasi lebar konten; beranda memakai `LayoutBuilder` dan `SingleChildScrollView` agar aman di landscape dan teks besar.
- **Data masih di memori** (hilang saat aplikasi ditutup), sesuai batas G1. Penyimpanan permanen belum termasuk tahap ini.

### Deklarasi AI

- **Alat:** Claude (Anthropic).
- **Dipakai untuk:** merancang pemisahan state (`RentalStore` dan `RentalScope`), membantu menelusuri error `pubspec.yaml` dan versi SDK.