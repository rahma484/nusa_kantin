import 'package:flutter/material.dart';

import 'ui/core/window_size.dart';
import 'ui/menu/menu_screen.dart';
import 'ui/menu/menu_view_model.dart';
import 'ui/pesanan/pesanan_screen.dart';

void main() => runApp(const NusaKantinApp());

class NusaKantinApp extends StatelessWidget {
  const NusaKantinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaKantin',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const HomeShell(),
    );
  }
}

/// Kerangka navigasi: NavigationBar di HP (compact), NavigationRail di
/// tablet (medium dan expanded). Keduanya berbagi satu [MenuViewModel].
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final MenuViewModel _viewModel = MenuViewModel();
  int _index = 0;

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _pilihTab(int index) => setState(() => _index = index);

  Widget _halaman() {
    if (_index == 0) {
      return MenuScreen(key: const ValueKey('menu'), viewModel: _viewModel);
    }
    return PesananScreen(
      key: const ValueKey('pesanan'),
      viewModel: _viewModel,
      onLihatMenu: () => _pilihTab(0),
    );
  }

  Widget _isi() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (anak, animasi) => FadeTransition(
        opacity: animasi,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(animasi),
          child: anak,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, if (current != null) current],
      ),
      child: _halaman(),
    );
  }

  /// Ikon tab Pesanan dengan lencana jumlah porsi di keranjang.
  Widget _ikonPesanan({required bool terpilih}) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final jumlah = _viewModel.totalItem;
        return Badge(
          isLabelVisible: jumlah > 0,
          backgroundColor: AppColors.coral,
          textColor: Colors.white,
          label: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (anak, animasi) =>
                ScaleTransition(scale: animasi, child: anak),
            child: Text('$jumlah', key: ValueKey(jumlah)),
          ),
          child: Icon(
            terpilih ? Icons.receipt_long : Icons.receipt_long_outlined,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ukuran = windowSizeOf(context);

    if (ukuran == WindowSize.compact) {
      return Scaffold(
        body: _isi(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _pilihTab,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.restaurant_menu_outlined),
              selectedIcon: Icon(Icons.restaurant_menu),
              label: 'Menu',
            ),
            NavigationDestination(
              icon: _ikonPesanan(terpilih: false),
              selectedIcon: _ikonPesanan(terpilih: true),
              label: 'Pesanan',
            ),
          ],
        ),
      );
    }

    final diperluas = ukuran == WindowSize.expanded;
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            // Label rail dibatasi 130% agar tidak melebar saat teks 200%;
            // isi halaman tetap mengikuti ukuran teks penuh.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _pilihTab,
                extended: diperluas,
                minExtendedWidth: 200,
                labelType: diperluas
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                leading: const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 12),
                  child: Mascot(size: 56),
                ),
                destinations: [
                  const NavigationRailDestination(
                    icon: Icon(Icons.restaurant_menu_outlined),
                    selectedIcon: Icon(Icons.restaurant_menu),
                    label: Text('Menu'),
                  ),
                  NavigationRailDestination(
                    icon: _ikonPesanan(terpilih: false),
                    selectedIcon: _ikonPesanan(terpilih: true),
                    label: const Text('Pesanan'),
                  ),
                ],
              ),
            ),
          ),
          Container(width: 2.5, color: AppColors.ink),
          Expanded(child: _isi()),
        ],
      ),
    );
  }
}
