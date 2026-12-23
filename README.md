# Rental App

Aplikasi Flutter untuk mengelola penyewaan mobil: pilih mobil yang tersedia, isi data penyewa, simpan, lalu selesaikan sewa ketika mobil dikembalikan. Dikerjakan sebagai capstone mata kuliah PPB (UDINUS), saat ini pada tahap **G1 (Fondasi)**.

## Fitur (G1)

- **Alur sewa utuh.** Pilih mobil, isi nama penyewa dan durasi, simpan. Status mobil berubah menjadi "Disewa" di daftar dan beranda, lalu sewa bisa diselesaikan sampai mobil tersedia lagi.
- **Tiga layar dengan navigasi:** beranda, daftar mobil, dan form peminjaman.
- **Validasi form:** nama tidak boleh kosong, durasi harus angka bulat 1 sampai 365 hari, dan mobil harus dipilih.
- **Tata letak responsif:** beranda bisa digulir, lebar konten dibatasi di layar lebar, dan form memakai `ListView`.

Data masih disimpan di memori, jadi hilang saat aplikasi ditutup. Penyimpanan permanen belum termasuk tahap ini.

## Menjalankan

Prasyarat: Flutter SDK sesuai batas versi di `pubspec.yaml`.

```
flutter pub get
flutter run
```

Pilih perangkat atau emulator saat diminta. Untuk mencoba tampilan lebar, jalankan dengan `flutter run -d chrome` atau gunakan emulator tablet.

## Struktur proyek

```
lib/
  main.dart            titik masuk; memasang RentalScope di atas MaterialApp
  models/              Car, Customer, Rental, RentalStatus, RentalException
  state/               RentalStore (ChangeNotifier) dan RentalScope (InheritedNotifier)
  screens/             home_screen, car_list_screen, rental_form_screen
  widgets/             CarCard, ContentWidth
  utils/               format.dart (format rupiah)
```

## Arsitektur singkat

- **Model** (`models/`) memuat aturan bisnis, misalnya mobil yang sedang disewa tidak bisa disewa lagi dan durasi harus lebih dari nol.
- **`RentalStore`** memegang daftar mobil dan sewa serta fungsi membuat dan menyelesaikan sewa, lalu memanggil `notifyListeners()` setiap data berubah.
- **`RentalScope`** menyediakan store ke seluruh pohon widget. Layar hanya membaca dari store dan tidak menyusun data sendiri.

## Riwayat gate

Lihat [`CHANGELOG.md`](CHANGELOG.md).