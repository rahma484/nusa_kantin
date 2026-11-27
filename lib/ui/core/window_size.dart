import 'dart:math' as math;

import 'package:flutter/material.dart';

// Berkas inti UI. Selain ukuran jendela, di sini juga ada tema, widget
// pakai-ulang, dan maskot, supaya struktur folder tetap sesuai soal.

// ======================================================================
// 1. Ukuran jendela (compact / medium / expanded)
// ======================================================================

/// Kelas ukuran jendela berdasarkan lebar layar.
///
/// - compact  : lebar < 600
/// - medium   : 600 sampai 839
/// - expanded : lebar >= 840
enum WindowSize {
  compact,
  medium,
  expanded;

  static WindowSize fromWidth(double lebar) {
    if (lebar < 600) return WindowSize.compact;
    if (lebar < 840) return WindowSize.medium;
    return WindowSize.expanded;
  }
}

/// Membaca lebar layar dengan `MediaQuery.sizeOf` (hanya rebuild saat ukuran
/// berubah, bukan saat properti MediaQuery lain berubah).
WindowSize windowSizeOf(BuildContext context) {
  return WindowSize.fromWidth(MediaQuery.sizeOf(context).width);
}

// ======================================================================
// 2. Tema, warna, dan format rupiah
// ======================================================================

/// Palet warna NusaKantin: krem hangat, tinta ungu tua, dan aksen cerah.
class AppColors {
  AppColors._();

  static const cream = Color(0xFFFFF3DC);
  static const ink = Color(0xFF2D2347);
  static const coral = Color(0xFFFF6F59);
  static const teal = Color(0xFF2EC4B6);
  static const sun = Color(0xFFFFC93C);
  static const butter = Color(0xFFFFE08A);
  static const peach = Color(0xFFFFB199);
  static const mint = Color(0xFFA8E6E0);
  static const lilac = Color(0xFFD9C9FF);
}

/// Ikon dan warna khas tiap kategori (tanpa emoji, pakai ikon Material).
class KategoriStyle {
  const KategoriStyle(this.icon, this.color);

  final IconData icon;
  final Color color;
}

KategoriStyle kategoriStyle(String? kategori) {
  switch (kategori) {
    case 'Makanan Berat':
      return const KategoriStyle(Icons.rice_bowl, AppColors.peach);
    case 'Camilan':
      return const KategoriStyle(Icons.cookie, AppColors.butter);
    case 'Minuman':
      return const KategoriStyle(Icons.local_cafe, AppColors.mint);
    case 'Penutup':
      return const KategoriStyle(Icons.icecream, AppColors.lilac);
    default:
      return const KategoriStyle(Icons.restaurant_menu, AppColors.sun);
  }
}

/// 15000 menjadi "Rp 15.000".
String formatRupiah(int nilai) {
  final angka = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < angka.length; i++) {
    final sisa = angka.length - i;
    buffer.write(angka[i]);
    if (sisa > 1 && sisa % 3 == 1) buffer.write('.');
  }
  return '${nilai < 0 ? '-' : ''}Rp $buffer';
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.coral,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.coral,
    onPrimary: Colors.white,
    surface: AppColors.cream,
    onSurface: AppColors.ink,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.sun,
      surfaceTintColor: Colors.transparent,
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.sun,
      selectedIconTheme: IconThemeData(color: AppColors.ink),
      unselectedIconTheme: IconThemeData(color: AppColors.ink),
      selectedLabelTextStyle:
          TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
      unselectedLabelTextStyle:
          TextStyle(fontWeight: FontWeight.w600, color: AppColors.ink),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle:
          const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

// ======================================================================
// 3. Widget pakai-ulang (tombol memantul, kartu, animasi muncul)
// ======================================================================

/// Membungkus widget agar "memantul" saat ditekan (mengecil lalu melenting).
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _ditekan = false;

  void _atur(bool nilai) {
    if (mounted) setState(() => _ditekan = nilai);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _atur(true),
        onTapUp: (_) => _atur(false),
        onTapCancel: () => _atur(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _ditekan ? 0.92 : 1.0,
          duration: Duration(milliseconds: _ditekan ? 90 : 450),
          curve: _ditekan ? Curves.easeOut : Curves.elasticOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Kartu bergaya stiker: garis tebal dan bayangan keras tanpa blur.
class ChunkyCard extends StatelessWidget {
  const ChunkyCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.selected = false,
    this.clip = false,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool selected;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final kartu = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFFFF1B8) : color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: selected ? AppColors.coral : AppColors.ink,
            offset: selected ? const Offset(2, 2) : const Offset(4, 4),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return kartu;
    return Bouncy(onTap: onTap, child: kartu);
  }
}

/// Muncul dengan efek meluncur dari bawah sambil memudar masuk.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index % 8) * 70),
      curve: Curves.easeOutBack,
      builder: (context, nilai, anak) {
        return Opacity(
          opacity: nilai.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(
            offset: Offset(0, (1 - nilai) * 24),
            child: anak,
          ),
        );
      },
      child: child,
    );
  }
}

/// Kotak ikon berwarna sesuai kategori. Kalau [animate] true, kotak
/// berputar kecil dan melenting saat pertama muncul.
class KategoriBadge extends StatelessWidget {
  const KategoriBadge({
    super.key,
    required this.kategori,
    this.size = 52,
    this.animate = false,
  });

  final String kategori;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final gaya = kategoriStyle(kategori);
    final kotak = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: gaya.color,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Icon(gaya.icon, size: size * 0.52, color: AppColors.ink),
    );
    if (!animate) return kotak;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.elasticOut,
      builder: (context, nilai, anak) {
        return Transform.rotate(
          angle: (1 - nilai) * -0.5,
          child: Transform.scale(scale: 0.6 + 0.4 * nilai, child: anak),
        );
      },
      child: kotak,
    );
  }
}

/// Tombol bulat "tambah" dengan lencana jumlah yang ikut memantul.
class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    required this.onTap,
    this.jumlah = 0,
    this.semanticLabel,
  });

  final VoidCallback onTap;
  final int jumlah;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      semanticLabel: semanticLabel ?? 'Tambah ke keranjang',
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2.5),
                  boxShadow: const [
                    BoxShadow(color: AppColors.ink, offset: Offset(2, 2)),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.add, color: Colors.white, size: 26),
                ),
              ),
            ),
            if (jumlah > 0)
              Positioned(
                top: -8,
                right: -8,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (anak, animasi) =>
                      ScaleTransition(scale: animasi, child: anak),
                  child: _TitikJumlah(key: ValueKey(jumlah), jumlah: jumlah),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TitikJumlah extends StatelessWidget {
  const _TitikJumlah({super.key, required this.jumlah});

  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.sun,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        '$jumlah',
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// Tombol stiker lebar penuh.
class ChunkyButton extends StatelessWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = AppColors.coral,
    this.textColor = Colors.white,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Bouncy(
        onTap: onTap,
        semanticLabel: label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: const [
              BoxShadow(color: AppColors.ink, offset: Offset(3, 3)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: textColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol kurang / jumlah / tambah.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.jumlah,
    required this.onTambah,
    required this.onKurang,
  });

  final int jumlah;
  final VoidCallback onTambah;
  final VoidCallback onKurang;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TombolBulat(
          ikon: Icons.remove,
          label: 'Kurangi',
          warna: Colors.white,
          onTap: onKurang,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (anak, animasi) =>
                ScaleTransition(scale: animasi, child: anak),
            child: Text(
              '$jumlah',
              key: ValueKey(jumlah),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        _TombolBulat(
          ikon: Icons.add,
          label: 'Tambah',
          warna: AppColors.sun,
          onTap: onTambah,
        ),
      ],
    );
  }
}

class _TombolBulat extends StatelessWidget {
  const _TombolBulat({
    required this.ikon,
    required this.label,
    required this.warna,
    required this.onTap,
  });

  final IconData ikon;
  final String label;
  final Color warna;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: warna,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.ink, width: 2.5),
        ),
        child: Icon(ikon, size: 20, color: AppColors.ink),
      ),
    );
  }
}

/// Snackbar singkat; yang lama otomatis diganti supaya tidak menumpuk.
void tampilkanSnack(BuildContext context, String pesan) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(pesan), duration: const Duration(milliseconds: 1400)),
    );
}

// ======================================================================
// 4. Maskot Nasi
// ======================================================================

/// Maskot "Nasi": semangkuk nasi yang melayang pelan, berkedip, dan
/// jambulnya bergoyang. Digambar dengan CustomPaint, jadi tanpa aset gambar.
/// Kalau [sleepy] true, Nasi memejamkan mata (dipakai saat keranjang kosong).
class Mascot extends StatefulWidget {
  const Mascot({super.key, this.size = 100, this.sleepy = false});

  final double size;
  final bool sleepy;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Maskot Nasi',
      image: true,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            final naikTurun = math.sin(t * 2 * math.pi) * widget.size * 0.03;
            return Transform.translate(
              offset: Offset(0, naikTurun),
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: _MascotPainter(t, widget.sleepy),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter(this.t, this.sleepy);

  final double t;
  final bool sleepy;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..color = AppColors.ink
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint isi(Color warna) => Paint()..color = warna;

    // Bayangan di lantai.
    canvas.drawOval(
      Rect.fromLTWH(s * 0.15, s * 0.9, s * 0.7, s * 0.07),
      isi(const Color(0x222D2347)),
    );

    // Jambul yang bergoyang.
    final goyang = math.sin(t * 2 * math.pi * 2) * s * 0.02;
    final jambul = Path()
      ..moveTo(s * 0.5, s * 0.2)
      ..quadraticBezierTo(s * 0.5 + goyang, s * 0.08, s * 0.58 + goyang, s * 0.07);
    canvas.drawPath(jambul, garis);
    canvas.drawCircle(
        Offset(s * 0.58 + goyang, s * 0.07), s * 0.03, isi(AppColors.sun));

    // Gundukan nasi.
    final kubah = Rect.fromLTWH(s * 0.12, s * 0.16, s * 0.76, s * 0.62);
    canvas.drawOval(kubah, isi(Colors.white));
    canvas.drawOval(kubah, garis);

    // Mangkuk.
    final mangkuk = RRect.fromRectAndCorners(
      Rect.fromLTWH(s * 0.1, s * 0.56, s * 0.8, s * 0.34),
      topLeft: Radius.circular(s * 0.04),
      topRight: Radius.circular(s * 0.04),
      bottomLeft: Radius.circular(s * 0.32),
      bottomRight: Radius.circular(s * 0.32),
    );
    canvas.drawRRect(mangkuk, isi(AppColors.coral));
    canvas.drawRRect(mangkuk, garis);
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        Offset(s * (0.27 + 0.153 * i), s * 0.76),
        s * 0.022,
        isi(AppColors.sun),
      );
    }

    // Mata.
    final berkedip = sleepy || (t > 0.9 && t < 0.95);
    for (final x in [0.36, 0.64]) {
      final cx = s * x;
      final cy = s * 0.38;
      if (berkedip) {
        final mata = Path()
          ..moveTo(cx - s * 0.045, cy)
          ..quadraticBezierTo(cx, cy + s * 0.035, cx + s * 0.045, cy);
        canvas.drawPath(mata, garis);
      } else {
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, cy), width: s * 0.07, height: s * 0.095),
          isi(AppColors.ink),
        );
        canvas.drawCircle(
          Offset(cx + s * 0.012, cy - s * 0.02),
          s * 0.014,
          isi(Colors.white),
        );
      }
    }

    // Pipi.
    final pipi = isi(const Color(0x99FF8FA3));
    canvas.drawCircle(Offset(s * 0.26, s * 0.47), s * 0.05, pipi);
    canvas.drawCircle(Offset(s * 0.74, s * 0.47), s * 0.05, pipi);

    // Mulut.
    if (sleepy) {
      canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s * 0.5, s * 0.5), width: s * 0.05, height: s * 0.035),
        isi(AppColors.ink),
      );
    } else {
      final senyum = Path()
        ..moveTo(s * 0.44, s * 0.46)
        ..quadraticBezierTo(s * 0.5, s * 0.53, s * 0.56, s * 0.46);
      canvas.drawPath(senyum, garis);
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) => old.t != t || old.sleepy != sleepy;
}
