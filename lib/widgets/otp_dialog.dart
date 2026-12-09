import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import 'app_text_field.dart';
import 'primary_button.dart';

/// Dialog kode verifikasi (muncul saat login jika Verifikasi Dua Langkah aktif).
/// Mengembalikan true jika kode benar.
Future<bool> showOtpDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _OtpDialog(),
  );
  return result ?? false;
}

class _OtpDialog extends StatefulWidget {
  const _OtpDialog();

  @override
  State<_OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<_OtpDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify() {
    if (AuthService.verifyOtp(_controller.text)) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Kode verifikasi salah');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Verifikasi Dua Langkah',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              'Masukkan kode 6 digit untuk melanjutkan.\nKode demo: ${AuthService.demoOtp}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: AppColors.hint),
            ),
            const SizedBox(height: 14),
            AppTextField(
              hint: 'Kode verifikasi',
              controller: _controller,
              keyboardType: TextInputType.number,
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!,
                  style: const TextStyle(fontSize: 10, color: Color(0xFFDC2F55))),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.green),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Batal',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.green)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(label: 'Verifikasi', onPressed: _verify),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
