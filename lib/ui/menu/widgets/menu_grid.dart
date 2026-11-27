import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/window_size.dart';
import '../menu_view_model.dart';

/// Tampilan tablet (medium dan expanded): grid menu dengan
/// `SliverGridDelegateWithMaxCrossAxisExtent`, jadi jumlah kolom menyesuaikan
/// lebar yang tersedia.
class MenuGrid extends StatelessWidget {
  const MenuGrid({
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
    // Tinggi sel ikut membesar saat teks diperbesar, supaya kartu tidak overflow.
    final skalaTeks = MediaQuery.textScalerOf(context).scale(16) / 16;
    final tinggiSel = 70 + 110 * skalaTeks;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: header,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 230,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              mainAxisExtent: tinggiSel,
            ),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final menu = daftar[index];
              return PopIn(
                key: ValueKey(menu.id),
                index: index,
                child: _MenuKartu(
                  menu: menu,
                  jumlah: viewModel.jumlahDi(menu),
                  terpilih: viewModel.menuDipilih?.id == menu.id,
                  onTap: () => onPilih(menu),
                  onTambah: () {
                    viewModel.tambah(menu);
                    tampilkanSnack(context, '${menu.nama} masuk keranjang');
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MenuKartu extends StatelessWidget {
  const _MenuKartu({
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KategoriBadge(kategori: menu.kategori, size: 48),
              const Spacer(),
              AddButton(
                jumlah: jumlah,
                onTap: onTambah,
                semanticLabel: 'Tambah ${menu.nama}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            menu.nama,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tema.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const Spacer(),
          Text(
            formatRupiah(menu.harga),
            style: tema.titleSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: AppColors.coral,
            ),
          ),
        ],
      ),
    );
  }
}
