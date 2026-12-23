Video: https://youtu.be/Y2_vcC6OW_U

# Changelog

## gate-1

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