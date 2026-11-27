import 'package:flutter/material.dart';

import '../core/window_size.dart';
import 'menu_view_model.dart';
import 'widgets/menu_detail.dart';
import 'widgets/menu_grid.dart';
import 'widgets/menu_list.dart';

/// Layar Menu.
/// - compact : daftar (ListView.builder); detail muncul di bottom sheet.
/// - medium  : grid + panel detail di samping.
/// - expanded: grid lebih lebar + panel detail di samping.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.viewModel});

  final MenuViewModel viewModel;

  void _bukaDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: AppColors.ink, width: 2.5),
      ),
      builder: (_) => _DetailSheet(viewModel: viewModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ukuran = windowSizeOf(context);
    final compact = ukuran == WindowSize.compact;

    // Di HP, sisi bawah ditangani NavigationBar; di tablet, sisi kiri
    // ditangani NavigationRail.
    return SafeArea(
      left: compact,
      bottom: !compact,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final header = _MenuHeader(viewModel: viewModel);

          switch (ukuran) {
            case WindowSize.compact:
              return MenuList(
                viewModel: viewModel,
                header: header,
                onPilih: (menu) {
                  viewModel.pilihMenu(menu);
                  _bukaDetail(context);
                },
              );
            case WindowSize.medium:
              return _DuaPanel(
                gridFlex: 5,
                detailFlex: 4,
                grid: MenuGrid(
                  viewModel: viewModel,
                  header: header,
                  onPilih: viewModel.pilihMenu,
                ),
                detail: _PanelDetail(viewModel: viewModel),
              );
            case WindowSize.expanded:
              return _DuaPanel(
                gridFlex: 3,
                detailFlex: 2,
                grid: MenuGrid(
                  viewModel: viewModel,
                  header: header,
                  onPilih: viewModel.pilihMenu,
                ),
                detail: _PanelDetail(viewModel: viewModel),
              );
          }
        },
      ),
    );
  }
}

class _DuaPanel extends StatelessWidget {
  const _DuaPanel({
    required this.gridFlex,
    required this.detailFlex,
    required this.grid,
    required this.detail,
  });

  final int gridFlex;
  final int detailFlex;
  final Widget grid;
  final Widget detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: gridFlex, child: grid),
        Expanded(flex: detailFlex, child: detail),
      ],
    );
  }
}

class _PanelDetail extends StatelessWidget {
  const _PanelDetail({required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
      child: ChunkyCard(
        padding: EdgeInsets.zero,
        clip: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: MenuDetail(viewModel: viewModel),
        ),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.viewModel});

  final MenuViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: MenuDetail(viewModel: viewModel),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.viewModel});

  final MenuViewModel viewModel;

  static String _sapaan(String? kategori) {
    switch (kategori) {
      case 'Makanan Berat':
        return 'Perut keroncongan? Ini yang bikin kenyang sampai sore.';
      case 'Camilan':
        return 'Camilan kecil, senyum besar.';
      case 'Minuman':
        return 'Seret? Siram dulu dengan yang segar-segar.';
      case 'Penutup':
        return 'Selalu ada tempat untuk yang manis-manis.';
      default:
        return 'Mau makan apa hari ini? Nasi siap mencatat.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final dipilih = viewModel.kategoriDipilih;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Mascot(size: 84),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'NusaKantin',
                      style: tema.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, if (current != null) current],
                    ),
                    child: Text(
                      _sapaan(dipilih),
                      key: ValueKey(dipilih),
                      style: tema.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        // Wrap: chip otomatis turun ke baris berikutnya kalau ruang habis.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _KategoriChip(
              label: 'Semua',
              kategori: null,
              terpilih: dipilih == null,
              onTap: () => viewModel.pilihKategori(null),
            ),
            for (final kategori in viewModel.daftarKategori)
              _KategoriChip(
                label: kategori,
                kategori: kategori,
                terpilih: dipilih == kategori,
                onTap: () => viewModel.pilihKategori(kategori),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _KategoriChip extends StatelessWidget {
  const _KategoriChip({
    required this.label,
    required this.kategori,
    required this.terpilih,
    required this.onTap,
  });

  final String label;
  final String? kategori;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warnaTeks = terpilih ? Colors.white : AppColors.ink;
    return Bouncy(
      onTap: onTap,
      semanticLabel: 'Kategori $label',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: terpilih ? AppColors.teal : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.ink, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink,
              offset: terpilih ? const Offset(1, 1) : const Offset(3, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(kategoriStyle(kategori).icon, size: 18, color: warnaTeks),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w800, color: warnaTeks),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
