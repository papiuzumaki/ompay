import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/qr_painter.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';

class DrawerScreen extends StatelessWidget {
  const DrawerScreen({super.key, required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthProvider, WalletProvider>(
      builder: (_, auth, wallet, _) => Material(
        color: kSurface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 12),
              // Top: Retour + QR
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                GestureDetector(
                  onTap: onClose,
                  child: const Row(children: [
                    Icon(Icons.chevron_left_rounded, color: kT2, size: 22),
                    SizedBox(width: 2),
                    Text('Retour',
                        style: TextStyle(color: kT2, fontSize: 15, fontWeight: FontWeight.w500)),
                  ]),
                ),
                Container(
                  width: 64, height: 64,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                  child: CustomPaint(painter: QrPainter()),
                ),
              ]),
              const SizedBox(height: 24),
              // Avatar
              Center(
                child: Container(
                  width: 88, height: 88,
                  decoration: const BoxDecoration(color: Color(0xFF666666), shape: BoxShape.circle),
                  child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 48),
                ),
              ),
              const SizedBox(height: 12),
              // User info
              Center(child: Column(children: [
                Text(auth.name,
                    style: const TextStyle(color: kT1, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(auth.phone,
                    style: const TextStyle(color: kT1, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
              ])),
              const SizedBox(height: 20),
              const Divider(color: kBorder, thickness: 1),
              const SizedBox(height: 8),
              // Settings
              _Row(icon: Icons.settings_outlined, label: 'Sombre',
                  right: _Toggle(val: wallet.darkMode, onTap: wallet.toggleDark)),
              _Row(icon: Icons.qr_code_scanner_rounded, label: 'Scanner',
                  right: _Toggle(val: wallet.scannerEnabled, onTap: wallet.toggleScanner)),
              _Row(icon: Icons.notifications_none_rounded, label: 'Français',
                  right: const Text('▾', style: TextStyle(color: kT2, fontSize: 14))),
              // Logout
              GestureDetector(
                onTap: () {
                  auth.logout();
                  onClose();
                  Navigator.pushReplacementNamed(context, '/login');
                },
                child: _Row(
                  icon: Icons.logout_rounded, label: 'Se déconnecter',
                  right: const SizedBox.shrink(),
                ),
              ),
              const Spacer(),
              const Center(
                child: Text('OMPAY Version - 1.1.0(35)',
                    style: TextStyle(color: kBrand, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 16),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.right});
  final IconData icon;
  final String label;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: kBorder))),
      child: Row(children: [
        Icon(icon, color: kT2, size: 22),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
            style: const TextStyle(color: kT1, fontSize: 14, fontWeight: FontWeight.w500))),
        right,
      ]),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.val, required this.onTap});
  final bool val;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48, height: 28,
        decoration: BoxDecoration(
          color: val ? kBrand : kBorderSt,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: val ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(3),
            width: 22, height: 22,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
