/// Satu menu yang dijual di kantin.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
  });

  final int id;
  final String nama;
  final String kategori;

  /// Harga dalam rupiah (bilangan bulat, tanpa desimal).
  final int harga;
  final String deskripsi;
}
