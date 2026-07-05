import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/providers/auth_provider.dart';

const _slides = [
  _Slide('Transférer', ' de l\'argent',
      'Envoyez rapidement et en toute sécurité de l\'argent à un proche qui possède un compte Orange Money.'),
  _Slide('Payer', ' vos factures',
      'Réglez SENELEC, WOYAFAL et vos abonnements directement depuis votre téléphone.'),
  _Slide('Gérer', ' votre solde',
      'Consultez votre solde, suivez vos dépenses et restez en contrôle de vos finances.'),
];

class _Slide {
  final String highlight, rest, description;
  const _Slide(this.highlight, this.rest, this.description);
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _ctrl = TextEditingController();
  int _slideIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) setState(() => _slideIndex = (_slideIndex + 1) % _slides.length);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); _timer?.cancel(); super.dispose(); }

  Future<void> _login() async {
    final phone = _ctrl.text.trim();
    if (phone.isEmpty) return;
    final ok = await context.read<AuthProvider>().login(phone);
    if (ok && mounted) Navigator.pushReplacementNamed(context, '/auth-pin');
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_slideIndex];
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          // ── Hero ─────────────────────────────────────────────
          Expanded(
            flex: 52,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/om-background.jpg', fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x80000000), Color(0xBB000000), Color(0xE0000000)],
                    stops: [0.0, 0.55, 1.0],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      Row(children: [
                        SizedBox(
                          width: 72, height: 32,
                          child: Image.asset('assets/images/om-logo-black.png', fit: BoxFit.contain),
                        ),
                        const SizedBox(width: 10),
                        RichText(text: const TextSpan(
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          children: [
                            TextSpan(text: 'Orange ', style: TextStyle(color: kBrand)),
                            TextSpan(text: 'Money',  style: TextStyle(color: Colors.white)),
                          ],
                        )),
                      ]),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: Column(
                          key: ValueKey(_slideIndex),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(text: TextSpan(
                              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, height: 1.2),
                              children: [
                                TextSpan(text: slide.highlight, style: const TextStyle(color: kBrand)),
                                TextSpan(text: slide.rest,      style: const TextStyle(color: Colors.white)),
                              ],
                            )),
                            const SizedBox(height: 10),
                            Text(slide.description,
                                style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13, height: 1.5)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ]),
          ),

          // ── Form sheet ────────────────────────────────────────
          Expanded(
            flex: 48,
            child: Container(
              decoration: const BoxDecoration(
                color: kBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(children: [
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _slideIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8, height: 8,
                        decoration: BoxDecoration(
                          color: active ? kBrand : kBorderSt,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  const Text('Bienvenue sur OM Pay !',
                      style: TextStyle(color: kT1, fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  const Text(
                    'Entrez votre numéro mobile pour vous connecter',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kT2, fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  // Phone row
                  Row(children: [
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: kSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBorder),
                      ),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Text('🇸🇳', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 6),
                        Text('+221', style: TextStyle(color: kT1, fontSize: 14, fontWeight: FontWeight.w600)),
                        SizedBox(width: 4),
                        Text('▾', style: TextStyle(color: kT2, fontSize: 12)),
                      ]),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(color: kT1, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Saisir mon numéro',
                          hintStyle: const TextStyle(color: kT3),
                          filled: true, fillColor: kSurface,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBorder)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: kBrand, width: 1.5)),
                        ),
                        onSubmitted: (_) => _login(),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Consumer<AuthProvider>(
                    builder: (_, auth, _) => SizedBox(
                      width: double.infinity, height: 52,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kBrand,
                          disabledBackgroundColor: kBorderSt,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        ),
                        child: auth.isLoading
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Se connecter',
                                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    '© Copyright - Orange Money Group, tous droits réservés',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kT3, fontSize: 11),
                  ),
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
