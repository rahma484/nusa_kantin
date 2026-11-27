import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_kantin/main.dart';
import 'package:nusa_kantin/ui/core/window_size.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_detail.dart';
import 'package:nusa_kantin/ui/menu/widgets/menu_list.dart';

/// Mengatur ukuran layar (dalam piksel logis) lewat `tester.view`.
void aturLayar(
  WidgetTester tester,
  Size ukuran, {
  double skalaTeks = 1.0,
}) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = ukuran;
  tester.platformDispatcher.textScaleFactorTestValue = skalaTeks;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

// Maskot dan animasi lain berulang terus, jadi pakai pump(durasi),
// bukan pumpAndSettle.
Future<void> bukaApp(WidgetTester tester) async {
  await tester.pumpWidget(const NusaKantinApp());
  await tester.pump(const Duration(seconds: 1));
}

Future<void> tambahDuaMenu(WidgetTester tester) async {
  final tombol = find.byType(AddButton);
  await tester.ensureVisible(tombol.first);
  await tester.tap(tombol.first);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(tombol.first);
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> bukaTabPesanan(WidgetTester tester) async {
  final navigasi = find.byType(NavigationBar).evaluate().isNotEmpty
      ? find.byType(NavigationBar)
      : find.byType(NavigationRail);
  await tester.tap(
    find.descendant(of: navigasi, matching: find.text('Pesanan')),
  );
  await tester.pump(const Duration(milliseconds: 800));
}

void main() {
  group('Layout mengikuti ukuran layar', () {
    testWidgets('HP (compact, 400x800): NavigationBar dan ListView', (tester) async {
      aturLayar(tester, const Size(400, 800));
      await bukaApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byType(MenuList), findsOneWidget);
      expect(find.byType(SliverGrid), findsNothing);
      expect(find.byType(MenuDetail), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet kecil (medium, 700x900): NavigationRail, grid, panel detail',
        (tester) async {
      aturLayar(tester, const Size(700, 900));
      await bukaApp(tester);

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);
      expect(find.byType(SliverGrid), findsOneWidget);
      expect(find.byType(MenuList), findsNothing);
      expect(find.byType(MenuDetail), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tablet / jendela lebar (expanded, 1100x800): rail diperluas',
        (tester) async {
      aturLayar(tester, const Size(1100, 800));
      await bukaApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
      expect(find.byType(SliverGrid), findsOneWidget);
      expect(find.byType(MenuDetail), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Batas lebar 599 compact, 600 medium, 839 medium, 840 expanded',
        (tester) async {
      aturLayar(tester, const Size(599, 800));
      await bukaApp(tester);
      expect(find.byType(NavigationBar), findsOneWidget);

      tester.view.physicalSize = const Size(600, 800);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);

      tester.view.physicalSize = const Size(839, 800);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isFalse);

      tester.view.physicalSize = const Size(840, 800);
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
          isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('Interaksi', () {
    testWidgets('Tablet: memilih menu menampilkan detail di samping grid',
        (tester) async {
      aturLayar(tester, const Size(1100, 800));
      await bukaApp(tester);

      await tester.tap(find.text('Nasi Goreng Kampus').first);
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.textContaining('begadang'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('HP: menambah menu lalu terlihat di halaman Pesanan',
        (tester) async {
      aturLayar(tester, const Size(400, 800));
      await bukaApp(tester);

      await tambahDuaMenu(tester);
      await bukaTabPesanan(tester);

      expect(find.text('Pesananmu'), findsOneWidget);
      expect(find.text('Nasi Goreng Kampus'), findsOneWidget);
      // 2 x Rp 15.000
      expect(find.text('Rp 30.000'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Keranjang kosong menampilkan ajakan melihat menu',
        (tester) async {
      aturLayar(tester, const Size(400, 800));
      await bukaApp(tester);

      await bukaTabPesanan(tester);

      expect(find.text('Keranjang masih kosong'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Tanpa overflow', () {
    final kasus = <String, Size>{
      'HP portrait 400x800': const Size(400, 800),
      'HP kecil portrait 320x640': const Size(320, 640),
      'HP landscape 800x360': const Size(800, 360),
      'Tablet medium 700x900': const Size(700, 900),
      'Tablet expanded 1100x800': const Size(1100, 800),
    };

    for (final skala in [1.0, 2.0]) {
      for (final entri in kasus.entries) {
        testWidgets('${entri.key}, teks ${(skala * 100).round()}%',
            (tester) async {
          aturLayar(tester, entri.value, skalaTeks: skala);
          await bukaApp(tester);

          // Halaman Menu.
          expect(tester.takeException(), isNull);

          // Isi keranjang, lalu cek halaman Pesanan.
          await tambahDuaMenu(tester);
          await bukaTabPesanan(tester);
          expect(find.text('Pesananmu'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
