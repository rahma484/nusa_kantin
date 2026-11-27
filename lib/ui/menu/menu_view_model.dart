import 'package:flutter/foundation.dart';

import '../../data/repositories/menu_repository.dart';
import '../../domain/models/menu_item.dart';

/// Satu baris di keranjang: menu beserta jumlahnya.
class PesananBaris {
  const PesananBaris(this.menu, this.jumlah);

  final MenuItem menu;
  final int jumlah;

  int get subtotal => menu.harga * jumlah;
}

/// State untuk layar Menu dan Pesanan. Dipakai bersama oleh kedua layar
/// sehingga keranjang tetap sama saat pindah tab atau rotasi layar.
class MenuViewModel extends ChangeNotifier {
  MenuViewModel({MenuRepository repository = const MenuRepository()})
      : _repository = repository,
        _semuaMenu = repository.ambilSemuaMenu();

  final MenuRepository _repository;
  final List<MenuItem> _semuaMenu;
  final Map<int, int> _keranjang = {};

  String? _kategoriDipilih;
  MenuItem? _menuDipilih;

  List<String> get daftarKategori => _repository.ambilKategori();
  String? get kategoriDipilih => _kategoriDipilih;
  MenuItem? get menuDipilih => _menuDipilih;

  List<MenuItem> get daftarMenu {
    if (_kategoriDipilih == null) return _semuaMenu;
    return _semuaMenu.where((m) => m.kategori == _kategoriDipilih).toList();
  }

  List<PesananBaris> get pesanan => [
        for (final menu in _semuaMenu)
          if (_keranjang.containsKey(menu.id))
            PesananBaris(menu, _keranjang[menu.id]!),
      ];

  int get totalItem => _keranjang.values.fold(0, (a, b) => a + b);
  int get totalHarga => pesanan.fold(0, (a, b) => a + b.subtotal);

  int jumlahDi(MenuItem menu) => _keranjang[menu.id] ?? 0;

  /// Memilih kategori; `null` berarti semua kategori.
  void pilihKategori(String? kategori) {
    _kategoriDipilih = kategori;
    notifyListeners();
  }

  void pilihMenu(MenuItem menu) {
    _menuDipilih = menu;
    notifyListeners();
  }

  void tambah(MenuItem menu) {
    _keranjang[menu.id] = jumlahDi(menu) + 1;
    notifyListeners();
  }

  void kurang(MenuItem menu) {
    final jumlah = jumlahDi(menu);
    if (jumlah <= 1) {
      _keranjang.remove(menu.id);
    } else {
      _keranjang[menu.id] = jumlah - 1;
    }
    notifyListeners();
  }

  void kosongkan() {
    _keranjang.clear();
    notifyListeners();
  }
}
