import '../../domain/models/menu_item.dart';

/// Sumber data menu. Sengaja dibuat sederhana (data lokal) supaya fokus
/// tugas ada di layout responsif, bukan di database.
class MenuRepository {
  const MenuRepository();

  static const List<MenuItem> _data = [
    MenuItem(
      id: 1,
      nama: 'Nasi Goreng Kampus',
      kategori: 'Makanan Berat',
      harga: 15000,
      deskripsi:
          'Nasi goreng dengan telur mata sapi, kerupuk, dan acar timun. '
          'Teman setia begadang ngerjain tugas.',
    ),
    MenuItem(
      id: 2,
      nama: 'Ayam Geprek Sambal Bawang',
      kategori: 'Makanan Berat',
      harga: 18000,
      deskripsi:
          'Ayam krispi digeprek bersama sambal bawang yang pedasnya jujur. '
          'Disajikan dengan nasi hangat dan lalapan.',
    ),
    MenuItem(
      id: 3,
      nama: 'Mie Ayam Bakso',
      kategori: 'Makanan Berat',
      harga: 14000,
      deskripsi:
          'Mie kenyal dengan topping ayam kecap, dua bakso, dan pangsit goreng.',
    ),
    MenuItem(
      id: 4,
      nama: 'Soto Ayam Lamongan',
      kategori: 'Makanan Berat',
      harga: 16000,
      deskripsi:
          'Kuah kuning gurih dengan koya, telur rebus, dan suwiran ayam. '
          'Cocok kalau habis kuis dadakan.',
    ),
    MenuItem(
      id: 5,
      nama: 'Gado-gado Segar',
      kategori: 'Makanan Berat',
      harga: 13000,
      deskripsi:
          'Sayuran rebus, tahu, tempe, dan lontong disiram bumbu kacang kental.',
    ),
    MenuItem(
      id: 6,
      nama: 'Pisang Goreng Keju',
      kategori: 'Camilan',
      harga: 8000,
      deskripsi:
          'Pisang goreng renyah dengan taburan keju dan susu kental manis.',
    ),
    MenuItem(
      id: 7,
      nama: 'Tahu Crispy',
      kategori: 'Camilan',
      harga: 6000,
      deskripsi:
          'Tahu goreng tepung yang garing di luar, lembut di dalam. '
          'Bonus bubuk cabai.',
    ),
    MenuItem(
      id: 8,
      nama: 'Batagor Kuah',
      kategori: 'Camilan',
      harga: 10000,
      deskripsi: 'Batagor ikan dengan kuah kacang asam manis yang hangat.',
    ),
    MenuItem(
      id: 9,
      nama: 'Es Teh Manis Jumbo',
      kategori: 'Minuman',
      harga: 5000,
      deskripsi:
          'Teh dingin ukuran jumbo. Manisnya pas, esnya banyak, '
          'harganya ramah dompet.',
    ),
    MenuItem(
      id: 10,
      nama: 'Kopi Susu Gula Aren',
      kategori: 'Minuman',
      harga: 12000,
      deskripsi:
          'Espresso, susu segar, dan gula aren. Bahan bakar utama '
          'mahasiswa semester akhir.',
    ),
    MenuItem(
      id: 11,
      nama: 'Jus Alpukat',
      kategori: 'Minuman',
      harga: 13000,
      deskripsi: 'Alpukat mentega kental dengan ribbon cokelat di dalam gelas.',
    ),
    MenuItem(
      id: 12,
      nama: 'Es Campur Mini',
      kategori: 'Penutup',
      harga: 11000,
      deskripsi:
          'Kelapa muda, cincau, roti tawar, dan sirup merah dalam mangkuk mungil.',
    ),
    MenuItem(
      id: 13,
      nama: 'Puding Cokelat',
      kategori: 'Penutup',
      harga: 7000,
      deskripsi: 'Puding lembut dengan saus vanila. Habis dalam tiga suapan.',
    ),
  ];

  List<MenuItem> ambilSemuaMenu() => _data;

  /// Daftar kategori unik, urutannya mengikuti kemunculan di data.
  List<String> ambilKategori() {
    final hasil = <String>[];
    for (final menu in _data) {
      if (!hasil.contains(menu.kategori)) hasil.add(menu.kategori);
    }
    return hasil;
  }
}
