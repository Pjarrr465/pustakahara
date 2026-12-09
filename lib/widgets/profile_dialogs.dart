import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import '../theme/app_colors.dart';

// Ganti dengan kontak pustakawan yang sebenarnya
const servicePhone = '+62-123-456-789';
const serviceEmail = 'blablabla@gmail.com';

/// Bingkai popup putih berjudul tengah (Group 61 / 63 / 66 di Figma)
class _PopupFrame extends StatelessWidget {
  final String title;
  final Widget child;
  const _PopupFrame({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

/// Tombol hijau muda berborder hijau
class _SoftButton extends StatelessWidget {
  final String label;
  final bool alignLeft;
  final VoidCallback onTap;
  const _SoftButton({required this.label, required this.onTap, this.alignLeft = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.field,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.green),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 34,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: alignLeft ? Alignment.centerLeft : Alignment.center,
          child: Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Group 61 - Notifikasi (pengingat tenggat)
// ---------------------------------------------------------------------------
void showNotificationSettingsDialog(BuildContext context) {
  showDialog(context: context, builder: (_) => const _NotifSettingsDialog());
}

class _NotifSettingsDialog extends StatefulWidget {
  const _NotifSettingsDialog();

  @override
  State<_NotifSettingsDialog> createState() => _NotifSettingsDialogState();
}

class _NotifSettingsDialogState extends State<_NotifSettingsDialog> {
  void _change(void Function(AppUser u) apply) {
    final user = AuthService.currentUser;
    if (user == null) return;
    setState(() => apply(user));
    LibraryService.instance.refresh(); // Beranda & Notifikasi ikut diperbarui
  }

  Widget _row(String label, bool value, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
            ),
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                checkColor: Colors.white,
                side: BorderSide.none,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? AppColors.green
                      : const Color(0xFFE5E7EB),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    if (user == null) return const SizedBox.shrink();

    return _PopupFrame(
      title: 'Notifikasi',
      child: Column(
        children: [
          _row('H-3 Sebelum Tenggat Waktu', user.remindH3,
              (v) => _change((u) => u.remindH3 = v)),
          _row('H-1 Sebelum Tenggat Waktu', user.remindH1,
              (v) => _change((u) => u.remindH1 = v)),
          _row('Hari H Jatuh Tempo', user.remindDayH,
              (v) => _change((u) => u.remindDayH = v)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Group 63 - Keamanan Akun
// ---------------------------------------------------------------------------
void showSecurityDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => _SecurityDialog(parentContext: context),
  );
}

class _SecurityDialog extends StatefulWidget {
  final BuildContext parentContext;
  const _SecurityDialog({required this.parentContext});

  @override
  State<_SecurityDialog> createState() => _SecurityDialogState();
}

class _SecurityDialogState extends State<_SecurityDialog> {
  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    if (user == null) return const SizedBox.shrink();

    return _PopupFrame(
      title: 'Keamanan Akun',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verifikasi Dua Langkah',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                    SizedBox(height: 2),
                    Text('Lapisan keamanan ekstra saat login ke akunmu.',
                        style: TextStyle(fontSize: 8, color: AppColors.hint)),
                  ],
                ),
              ),
              Switch(
                value: user.twoStepEnabled,
                onChanged: (v) => setState(() => user.twoStepEnabled = v),
                thumbColor: const WidgetStatePropertyAll(Colors.white),
                trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
                trackColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? AppColors.green
                      : const Color(0xFFD1D5DB),
                ),
              ),
            ],
          ),
          if (user.twoStepEnabled) ...[
            const SizedBox(height: 4),
            Text(
              'Saat login akan diminta kode 6 digit (kode demo: ${AuthService.demoOtp}).',
              style: const TextStyle(fontSize: 9, color: AppColors.green),
            ),
          ],
          const SizedBox(height: 12),
          _SoftButton(
            label: 'Ubah Kata Sandi',
            alignLeft: true,
            onTap: () {
              Navigator.pop(context);
              if (widget.parentContext.mounted) {
                Navigator.pushNamed(widget.parentContext, '/change-password');
              }
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Group 66 - Layanan Pustakawan
// ---------------------------------------------------------------------------
void showServiceDialog(BuildContext context) {
  showDialog(context: context, builder: (_) => const _ServiceDialog());
}

class _ServiceDialog extends StatefulWidget {
  const _ServiceDialog();

  @override
  State<_ServiceDialog> createState() => _ServiceDialogState();
}

class _ServiceDialogState extends State<_ServiceDialog> {
  String? _info;

  Future<void> _copy(String value, String what) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    setState(() => _info = '$what disalin ke clipboard');
  }

  @override
  Widget build(BuildContext context) {
    return _PopupFrame(
      title: 'Layanan Pustakawan',
      child: Column(
        children: [
          Row(
            children: [
              const Text('Hubungi :',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  children: [
                    _SoftButton(
                      label: servicePhone,
                      onTap: () => _copy(servicePhone, 'Nomor telepon'),
                    ),
                    const SizedBox(height: 8),
                    _SoftButton(
                      label: serviceEmail,
                      onTap: () => _copy(serviceEmail, 'Email'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_info != null) ...[
            const SizedBox(height: 10),
            Text(_info!,
                style: const TextStyle(fontSize: 10, color: AppColors.green)),
          ],
        ],
      ),
    );
  }
}
