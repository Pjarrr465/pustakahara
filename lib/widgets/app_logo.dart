import 'package:flutter/material.dart';

/// Logo Pustakahara dari file PNG transparan.
/// white: true  -> assets/images/logo.png        (putih, untuk latar hijau)
/// white: false -> assets/images/logo_green.png  (hijau, untuk latar terang)
/// Jika file belum ada, tampil ikon cadangan agar aplikasi tidak error.
class AppLogo extends StatelessWidget {
  final double size;
  final bool white;

  const AppLogo({super.key, this.size = 64, this.white = true});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      white ? 'assets/images/logo.png' : 'assets/images/logo_green.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.local_library_rounded,
        size: size,
        color: white ? Colors.white : const Color(0xFF3AB57F),
      ),
    );
  }
}
