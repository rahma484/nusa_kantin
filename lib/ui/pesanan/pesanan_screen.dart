import 'package:flutter/material.dart';

import '../core/window_size.dart';
import '../menu/menu_view_model.dart';

/// Layar Pesanan: daftar menu yang dipesan beserta total harga.
/// - compact : satu kolom yang bisa di-scroll (ringkasan di akhir daftar).
/// - medium / expanded (termasuk HP landscape): daftar di kiri,
///   ringkasan di panel kanan.
class PesananScreen extends StatelessWidget {
  const PesananScreen({
    super.key,
    required this.viewModel,
    required this.onLihatMenu,
  });

  final MenuViewModel viewModel;
  final VoidCallback onLihatMenu;

  Future<void> _pesan(BuildContext context) async {
    final total = viewModel.totalHarga;
    await showDialog<void>(
      context: context,
      builder: (_) => _DialogBerhasil(total: total),
    );
    viewModel.kosongkan();
  }

  @override
  Widget build(BuildContext context) {
    final ukuran = windowSizeOf(context);
    final compact = ukuran == WindowSize.compact;

    return SafeArea(
      left: compact,
      bottom: !compact,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final baris = viewModel.pesanan;
          if (baris.isEmpty) return _PesananKosong(onLihatMenu: onLihatMenu);

          final judul = _Judul(totalItem: viewModel.totalItem);
          final daftar = [
            for (var i = 0; i < baris.length; i++)
              PopIn(
                key: ValueKey(baris[i].menu.id),
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _BarisPesanan(baris: baris[i], viewModel: viewModel),
                ),
              ),
          ];
          final ringkasan = _Ringkasan(
            viewModel: viewModel,
            onPesan: () => _pesan(context),
          );

          if (compact) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [judul, const SizedBox(height: 12), ...daftar, ringkasan],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 24),
                  children: [judul, const SizedBox(height: 12), ...daftar],
                ),
              ),
              SizedBox(
                width: ukuran == WindowSize.expanded ? 360 : 300,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                  child: ringkasan,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul({required this.totalItem});

  final int totalItem;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pesananmu',
          style: tema.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        Text('$totalItem porsi siap diantar ke dapur', style: tema.bodyMedium),
      ],
    );
  }
}

class _BarisPesanan extends StatelessWidget {
  const _BarisPesanan({required this.baris, required this.viewModel});

  final PesananBaris baris;
  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final menu = baris.menu;
    return ChunkyCard(
      child: Row(
        children: [
          KategoriBadge(kategori: menu.kategori, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  menu.nama,
                  style: tema.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text('${formatRupiah(menu.harga)} per porsi',
                    style: tema.bodySmall),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(baris.subtotal),
                  style: tema.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.coral,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          QtyStepper(
            jumlah: baris.jumlah,
            onTambah: () => viewModel.tambah(menu),
            onKurang: () => viewModel.kurang(menu),
          ),
        ],
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.viewModel, required this.onPesan});

  final MenuViewModel viewModel;
  final VoidCallback onPesan;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return ChunkyCard(
      color: AppColors.butter,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Ringkasan',
            style: tema.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text('${viewModel.totalItem} porsi di keranjang'),
          const SizedBox(height: 10),
          Text('Total bayar', style: tema.bodyMedium),
          // Angka total berhitung naik/turun dengan animasi.
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: viewModel.totalHarga),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, nilai, _) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatRupiah(nilai),
                style: tema.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: 'Pesan sekarang',
            icon: Icons.restaurant,
            onTap: onPesan,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: viewModel.kosongkan,
            child: const Text('Kosongkan keranjang'),
          ),
        ],
      ),
    );
  }
}

class _PesananKosong extends StatelessWidget {
  const _PesananKosong({required this.onLihatMenu});

  final VoidCallback onLihatMenu;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Center(child: Mascot(size: 150, sleepy: true)),
        const SizedBox(height: 16),
        Text(
          'Keranjang masih kosong',
          textAlign: TextAlign.center,
          style: tema.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          'Nasi sampai ngantuk menunggu pesananmu.',
          textAlign: TextAlign.center,
          style: tema.bodyLarge,
        ),
        const SizedBox(height: 20),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: ChunkyButton(
              label: 'Intip menu',
              icon: Icons.restaurant_menu,
              onTap: onLihatMenu,
            ),
          ),
        ),
      ],
    );
  }
}

class _DialogBerhasil extends StatelessWidget {
  const _DialogBerhasil({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.ink, width: 2.5),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Mascot(size: 120),
            const SizedBox(height: 8),
            Text(
              'Pesanan terkirim ke dapur!',
              textAlign: TextAlign.center,
              style: tema.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Total ${formatRupiah(total)}. Duduk manis ya, Nasi lagi masak.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ChunkyButton(
              label: 'Siap, makasih!',
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
