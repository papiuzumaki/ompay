import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';

class AuthPinScreen extends StatefulWidget {
  const AuthPinScreen({super.key});
  @override
  State<AuthPinScreen> createState() => _AuthPinScreenState();
}

class _AuthPinScreenState extends State<AuthPinScreen>
    with SingleTickerProviderStateMixin {
  static const _len = 4;
  static const _correctPin = '1234';

  final List<String> _pin = [];
  late List<String> _keys;
  late AnimationController _shakeCtrl;
  late Animation<double> _shake;

  @override
  void initState() {
    super.initState();
    _shuffleKeys();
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

  void _shuffleKeys() {
    final d = List.generate(10, (i) => '$i')..shuffle(Random());
    _keys = [...d.sublist(0,4), ...d.sublist(4,8), ...d.sublist(8,10), 'back', 'del'];
  }

  void _tap(String key) {
    HapticFeedback.lightImpact();
    if (key == 'back') return;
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
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      _shakeCtrl.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) setState(() { _pin.clear(); _shuffleKeys(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        // ── Hero strip ─────────────────────────────────────────
        SizedBox(
          height: 180,
          child: Stack(fit: StackFit.expand, children: [
            Image.asset('assets/images/om-background.jpg', fit: BoxFit.cover),
            Container(color: const Color(0xAA000000)),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    SizedBox(width: 56, height: 26,
                        child: Image.asset('assets/images/om-logo-black.png', fit: BoxFit.contain)),
                    const SizedBox(width: 8),
                    const Text('Orange Money',
                        style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  ]),
                  const Spacer(),
                  RichText(text: const TextSpan(
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    children: [
                      TextSpan(text: 'Transférer', style: TextStyle(color: kBrand)),
                      TextSpan(text: ' de l\'argent', style: TextStyle(color: Colors.white)),
                    ],
                  )),
                ]),
              ),
            ),
          ]),
        ),
        // ── Form sheet ────────────────────────────────────────
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              color: kBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(children: [
              const SizedBox(height: 28),
              // OM Logo
              SizedBox(width: 130, height: 58,
                  child: Image.asset('assets/images/om-logo-black.png', fit: BoxFit.contain)),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'SMS d\'authentification vérifié ! Veuillez saisir votre code secret Orange Money !',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kT1, fontSize: 13, height: 1.5),
                ),
              ),
              const SizedBox(height: 24),
              // PIN dots
              AnimatedBuilder(
                animation: _shake,
                builder: (_, child) => Transform.translate(offset: Offset(_shake.value, 0), child: child),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_len, (i) {
                    final filled = i < _pin.length;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: 16, height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? kBrand : Colors.transparent,
                        border: Border.all(color: filled ? kBrand : kBorderSt, width: 1.5),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 28),
              // Keypad 4×3
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: 320,
                  child: GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.1,
                    children: _keys.map(_buildKey).toList(),
                  ),
                ),
              ),
              const Spacer(),
              // Fermer
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: SizedBox(
                  width: double.infinity, height: 50,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kBorderSt),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Fermer',
                        style: TextStyle(color: kT1, fontSize: 15, fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildKey(String key) {
    if (key == 'back') {
      return GestureDetector(
        onTap: () => _tap('del'),
        child: Container(
          decoration: BoxDecoration(color: kElevated, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.backspace_outlined, color: kT2, size: 20),
        ),
      );
    }
    if (key == 'del') {
      return GestureDetector(
        onTap: () => _tap('del'),
        child: Container(
          decoration: BoxDecoration(color: kBrand, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 22),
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
