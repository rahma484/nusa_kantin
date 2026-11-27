# NusaKantin

Aplikasi menu kantin kampus dengan layout responsif, dibuat dengan Flutter
untuk tugas Sesi 10 (Membangun Aplikasi Responsif).

Maskotnya bernama Nasi, semangkuk nasi yang berkedip, melayang, dan ikut
tidur kalau keranjang kosong. Semua ikon memakai ikon Material, tanpa emoji.

## Fitur

- Menu kantin per kategori (chip kategori memakai `Wrap`).
- Tambah dan kurangi pesanan, total harga berhitung dengan animasi.
- Navigasi menyesuaikan layar: `NavigationBar` di HP, `NavigationRail` di tablet.
- Detail menu: bottom sheet di HP, panel di samping grid di tablet.
- Tidak overflow di landscape maupun teks diperbesar 200%.

## Breakpoint

Ditentukan dengan `MediaQuery.sizeOf(context)` di `lib/ui/core/window_size.dart`.

| Kelas    | Lebar     | Navigasi                | Menu                          |
|----------|-----------|-------------------------|-------------------------------|
| compact  | < 600     | NavigationBar           | `ListView.builder`            |
| medium   | 600 - 839 | NavigationRail          | grid + panel detail           |
| expanded | >= 840    | NavigationRail diperluas| grid lebar + panel detail     |

`LayoutBuilder` dipakai di `MenuDetail`: susunan panel (ikon di samping atau
di atas teks) mengikuti ruang dari induknya, bukan lebar layar.
`SafeArea` dipakai di setiap layar agar isi tidak tertutup notch atau status bar.

## Struktur folder

```
lib/
├── main.dart
├── domain/
│   └── models/
│       └── menu_item.dart
├── data/
│   └── repositories/
│       └── menu_repository.dart
└── ui/
    ├── core/
    │   └── window_size.dart
    ├── menu/
    │   ├── menu_view_model.dart
    │   ├── menu_screen.dart
    │   └── widgets/
    │       ├── menu_list.dart
    │       ├── menu_grid.dart
    │       └── menu_detail.dart
    └── pesanan/
        └── pesanan_screen.dart
test/
└── widget/
    └── responsive_layout_test.dart
```

`ui/core/window_size.dart` berisi ukuran jendela (compact / medium / expanded),
lalu tema dan warna, widget pakai-ulang (tombol memantul, kartu, animasi muncul),
dan maskot Nasi, masing-masing diberi bagian tersendiri di dalam file.

## Menjalankan

```bash
flutter pub get
flutter run            # pilih emulator HP, tablet, atau Chrome / desktop
flutter test           # menjalankan widget test
```

Untuk mencoba semua ukuran: jalankan di Chrome atau desktop lalu ubah lebar
jendela, atau pakai emulator HP, putar ke landscape, lalu emulator tablet.
Untuk teks 200%, atur ukuran font sistem ke terbesar di pengaturan emulator.

## Widget test

`test/widget/responsive_layout_test.dart` mengatur ukuran layar dengan
`tester.view.physicalSize` dan memeriksa:

- HP (400x800) memakai `NavigationBar` dan `ListView`.
- Tablet (700x900 dan 1100x800) memakai `NavigationRail`, grid, dan panel detail.
- Batas lebar 599 / 600 / 839 / 840.
- Tidak ada overflow di portrait, landscape (800x360), HP kecil (320x640),
  dan tablet, pada teks 100% dan 200%.

## Screenshot

Taruh screenshot di `docs/screenshots/` dengan nama berikut, lalu pastikan
gambar tampil di bawah ini.

### HP

| Menu | Detail menu | Pesanan |
|------|-------------|---------|
| ![Menu HP](docs/screenshots/hp_menu.png) | ![Detail HP](docs/screenshots/hp_detail.png) | ![Pesanan HP](docs/screenshots/hp_pesanan.png) |

### HP landscape

| Menu | Pesanan |
|------|---------|
| ![Menu landscape](docs/screenshots/hp_landscape_menu.png) | ![Pesanan landscape](docs/screenshots/hp_landscape_pesanan.png) |

### Tablet

| Menu | Pesanan |
|------|---------|
| ![Menu tablet](docs/screenshots/tablet_menu.png) | ![Pesanan tablet](docs/screenshots/tablet_pesanan.png) |
