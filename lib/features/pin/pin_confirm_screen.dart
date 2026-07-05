import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../home/providers/wallet_provider.dart';

class PinConfirmScreen extends StatefulWidget {
  const PinConfirmScreen({super.key});
  @override
  State<PinConfirmScreen> createState() => _PinConfirmScreenState();
}

class _PinConfirmScreenState extends State<PinConfirmScreen>
    with SingleTickerProviderStateMixin {
  static const _len = 4;
  static const _correctPin = '1234';

  final List<String> _pin = [];
  late AnimationController _shakeCtrl;
  late Animation<double> _shake;

  // Keypad is fixed (not scrambled) for confirmation
  final List<String> _keys = [
    '1','2','3','4','5','6','7','8','9','','0','del',
  ];

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shake = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end:  8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  8.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end:  8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin:  8.0, end:  0.0), weight: 1),
    ]).animate(_shakeCtrl);
  }

  @override
  void dispose() { _shakeCtrl.dispose(); super.dispose(); }

  void _tap(String key) {
    HapticFeedback.lightImpact();
    if (key == '') return;
    if (key == 'del') {
      if (_pin.isNotEmpty) setState(() => _pin.removeLast());
      return;
    }
    if (_pin.length >= _len) return;
    setState(() => _pin.add(key));
    if (_pin.length == _len) _validate();
  }

  Future<void> _validate() async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    if (_pin.join() == _correctPin) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      final wallet = context.read<WalletProvider>();
      wallet.transfer(args['phone'] as String, args['amount'] as double);
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    } else {
      _shakeCtrl.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(() => _pin.clear());
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final phone  = args?['phone']  as String? ?? '';
    final amount = args?['amount'] as double? ?? 0.0;
    final wallet = context.read<WalletProvider>();

    return Scaffold(
      backgroundColor: kBg,
      body: Column(children: [
        // ── Orange header ───────────────────────────────────────
        Container(
          color: kBrand,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  const Text('Confirmation',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 20),
                Text(
                  'Paiement à $phone',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  '${wallet.format(amount)} FCFA',
                  style: const TextStyle(
                    color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ]),
            ),
          ),
        ),
        // ── PIN area ────────────────────────────────────────────
        const SizedBox(height: 36),
        AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(offset: Offset(_shake.value, 0), child: child),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_len, (i) {
              final filled = i < _pin.length;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: 16, height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? Colors.white : Colors.transparent,
                  border: Border.all(color: filled ? Colors.white : kBorderSt, width: 1.5),
                ),
              );
            }),
          ),
        ),
        const Spacer(),
        // ── Keypad 3×4 ─────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          child: SizedBox(
            width: 300,
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: _keys.map(_buildKey).toList(),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildKey(String key) {
    if (key == '') return const SizedBox.shrink();
    if (key == 'del') {
      return GestureDetector(
        onTap: () => _tap('del'),
        child: Container(
          decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBorder)),
          child: const Icon(Icons.backspace_outlined, color: kT2, size: 22),
        ),
      );
    }
    return GestureDetector(
      onTap: () => _tap(key),
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Center(
          child: Text(key,
              style: const TextStyle(color: kT1, fontSize: 22, fontWeight: FontWeight.w600)),
        ),
      ),
    );
  }
}
