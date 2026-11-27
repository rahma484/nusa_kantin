import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/window_size.dart';
import '../menu_view_model.dart';

/// Tampilan HP (compact): daftar menu vertikal dengan `ListView.builder`.
/// [header] menjadi item pertama supaya seluruh layar bisa di-scroll
/// (aman untuk landscape dan teks 200%).
class MenuList extends StatelessWidget {
  const MenuList({
    super.key,
    required this.viewModel,
    required this.header,
    required this.onPilih,
  });

  final MenuViewModel viewModel;
  final Widget header;
  final ValueChanged<MenuItem> onPilih;

  @override
  Widget build(BuildContext context) {
    final daftar = viewModel.daftarMenu;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: daftar.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return header;
        final menu = daftar[index - 1];
        return PopIn(
          key: ValueKey(menu.id),
          index: index,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _MenuTile(
              menu: menu,
              jumlah: viewModel.jumlahDi(menu),
              terpilih: viewModel.menuDipilih?.id == menu.id,
              onTap: () => onPilih(menu),
              onTambah: () {
                viewModel.tambah(menu);
                tampilkanSnack(context, '${menu.nama} masuk keranjang');
              },
            ),
          ),
        );
      },
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.menu,
    required this.jumlah,
    required this.terpilih,
    required this.onTap,
    required this.onTambah,
  });

  final MenuItem menu;
  final int jumlah;
  final bool terpilih;
  final VoidCallback onTap;
  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return ChunkyCard(
      onTap: onTap,
      selected: terpilih,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          KategoriBadge(kategori: menu.kategori, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menu.nama,
                  style: tema.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  menu.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tema.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  formatRupiah(menu.harga),
                  style: tema.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.coral,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AddButton(
            jumlah: jumlah,
            onTap: onTambah,
            semanticLabel: 'Tambah ${menu.nama}',
          ),
        ],
      ),
    );
  }
}
