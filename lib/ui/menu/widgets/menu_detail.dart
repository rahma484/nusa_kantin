import 'package:flutter/material.dart';

import '../../../domain/models/menu_item.dart';
import '../../core/window_size.dart';
import '../menu_view_model.dart';

/// Panel detail menu. Tata letaknya ditentukan oleh `LayoutBuilder`, yaitu
/// ruang yang diberikan induknya (panel samping tablet atau bottom sheet HP),
/// bukan lebar layar. Widget ini tidak punya scroll sendiri; pembungkusnya
/// yang menyediakan `SingleChildScrollView`.
class MenuDetail extends StatelessWidget {
  const MenuDetail({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final menu = viewModel.menuDipilih;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (anak, animasi) => FadeTransition(
            opacity: animasi,
            child: ScaleTransition(scale: animasi, child: anak),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, if (current != null) current],
          ),
          child: menu == null
              ? const _BelumPilih(key: ValueKey('belum-pilih'))
              : _DetailIsi(
                  key: ValueKey(menu.id),
                  menu: menu,
                  viewModel: viewModel,
                ),
        );
      },
    );
  }
}

class _BelumPilih extends StatelessWidget {
  const _BelumPilih({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const Mascot(size: 120),
          const SizedBox(height: 8),
          Text(
            'Belum ada yang dipilih',
            textAlign: TextAlign.center,
            style: tema.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            'Colek salah satu menu, nanti Nasi ceritakan isinya.',
            textAlign: TextAlign.center,
            style: tema.bodyMedium,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DetailIsi extends StatelessWidget {
  const _DetailIsi({super.key, required this.menu, required this.viewModel});

  final MenuItem menu;
  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final jumlah = viewModel.jumlahDi(menu);

    return SizedBox(
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth >= 420;

          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Pil(kategori: menu.kategori),
              const SizedBox(height: 10),
              Text(
                menu.nama,
                style: tema.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                formatRupiah(menu.harga),
                style: tema.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.coral,
                ),
              ),
              const SizedBox(height: 10),
              Text(menu.deskripsi, style: tema.bodyLarge?.copyWith(height: 1.35)),
            ],
          );

          final aksi = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Di keranjang',
                    style: tema.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  QtyStepper(
                    jumlah: jumlah,
                    onTambah: () => viewModel.tambah(menu),
                    onKurang: jumlah == 0 ? () {} : () => viewModel.kurang(menu),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ChunkyButton(
                label: 'Masukkan ke keranjang',
                icon: Icons.add_shopping_cart,
                onTap: () {
                  viewModel.tambah(menu);
                  tampilkanSnack(context, '${menu.nama} masuk keranjang');
                },
              ),
            ],
          );

          final badge = KategoriBadge(
            kategori: menu.kategori,
            size: lebar ? 120 : 110,
            animate: true,
          );

          if (lebar) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badge,
                    const SizedBox(width: 18),
                    Expanded(child: info),
                  ],
                ),
                const SizedBox(height: 16),
                aksi,
              ],
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              badge,
              const SizedBox(height: 14),
              info,
              const SizedBox(height: 16),
              aksi,
            ],
          );
        },
      ),
    );
  }
}

class _Pil extends StatelessWidget {
  const _Pil({required this.kategori});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: kategoriStyle(kategori).color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        kategori,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}
