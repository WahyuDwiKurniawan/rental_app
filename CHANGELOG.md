# Changelog

## gate-1

Video: <https://youtu.be/Y2_vcC6OW_U>

- **Satu alur utama utuh.** Pengguna memilih mobil, mengisi nama penyewa dan durasi, lalu menyimpan; status mobil berubah menjadi "Disewa" di daftar dan beranda, dan sewa dapat diselesaikan sampai mobil tersedia lagi. Data hidup di memori.
- **Navigasi antar layar.** Tiga layar: beranda, daftar mobil, dan form peminjaman, dihubungkan lewat `Navigator.push` dan `Navigator.pop`.
- **Tampilan terpisah dari data.** `RentalStore` (`ChangeNotifier`) memegang daftar mobil dan sewa serta aturan membuat dan menyelesaikan sewa; `RentalScope` menyediakannya ke layar. Widget hanya membaca dan memanggil fungsinya.
- **Bertahan di tiga konfigurasi layar.** Beranda bisa digulir, lebar konten daftar dan form dibatasi agar tidak membentang di layar lebar, dan form memakai `ListView`. Sudah diuji di ponsel potret, ponsel landscape (beranda, daftar, dan form), dan emulator tablet atau jendela lebar, serta dengan skala teks sistem 150%: tidak ada overflow, teks terpotong, atau tombol yang keluar layar. Form juga diuji dengan masukan kosong dan tidak valid, dan alur sewa dijalankan tiga kali berturut-turut tanpa crash.