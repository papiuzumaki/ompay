import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/qr_painter.dart';
import '../providers/auth_provider.dart';
import '../providers/wallet_provider.dart';
import 'drawer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _mode = 'payer';
  final _phoneCtrl  = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _errorMsg;
  bool _drawerOpen = false;

  @override
  void dispose() { _phoneCtrl.dispose(); _amountCtrl.dispose(); super.dispose(); }

  void _onValider() {
    setState(() => _errorMsg = null);
    if (_phoneCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Veuillez saisir un numéro ou code marchand.');
      return;
    }
    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorMsg = 'Veuillez saisir un montant valide.');
      return;
    }
    Navigator.pushNamed(context, '/pin',
        arguments: {'phone': _phoneCtrl.text.trim(), 'amount': amount, 'mode': _mode});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Scaffold(
        backgroundColor: kBg,
        body: SafeArea(child: Column(children: [
          _buildHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _buildOpCard(),
                const SizedBox(height: 16),
                _buildMaxIt(),
                const SizedBox(height: 20),
                _buildHistorique(),
              ]),
            ),
          ),
        ])),
      ),
      if (_drawerOpen)
        DrawerScreen(onClose: () => setState(() => _drawerOpen = false)),
    ]);
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Consumer2<AuthProvider, WalletProvider>(
      builder: (_, auth, wallet, _) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: () => setState(() => _drawerOpen = true),
              child: const Icon(Icons.menu_rounded, color: kT1, size: 26),
            ),
            const SizedBox(height: 10),
            RichText(text: TextSpan(
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              children: [
                const TextSpan(text: 'Bonjour ', style: TextStyle(color: kT1)),
                TextSpan(text: auth.firstName,   style: const TextStyle(color: kBrand)),
              ],
            )),
            const SizedBox(height: 4),
            Row(children: [
              Text(
                wallet.balanceVisible
                    ? '${wallet.format(wallet.balance)} FCFA'
                    : '******* FCFA',
                style: const TextStyle(color: kT1, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: wallet.toggleBalance,
                child: Icon(
                  wallet.balanceVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: kT2, size: 16,
                ),
              ),
            ]),
          ])),
          // QR Code
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.all(6),
            child: CustomPaint(painter: QrPainter()),
          ),
        ]),
      ),
    );
  }

  // ── Op Card ────────────────────────────────────────────────────────────────
  Widget _buildOpCard() {
    return Container(
      decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.all(16),
      child: Stack(children: [
        Positioned(
          top: -20, right: -20,
          child: Opacity(
            opacity: 0.3,
            child: SizedBox(width: 110,
                child: Image.asset('assets/images/om-logo-black.png')),
          ),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Radio tabs
          Row(children: [
            _radioTab('Payer', 'payer'),
            const SizedBox(width: 20),
            _radioTab('Transférer', 'transferer'),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: kBrand, borderRadius: BorderRadius.circular(999)),
              child: const Text('OM',
                  style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 14),
          // Inputs + scan box
          Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: Column(children: [
              _FieldInput(
                ctrl: _phoneCtrl,
                hint: _mode == 'payer' ? 'Saisir le numéro/code march...' : 'Saisir le numéro bénéficiaire',
                type: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              _FieldInput(ctrl: _amountCtrl, hint: 'Saisir le montant', type: TextInputType.number),
            ])),
            const SizedBox(width: 8),
            Container(
              width: 72,
              decoration: BoxDecoration(
                color: kElevated,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kBorderSt),
              ),
              child: const Icon(Icons.camera_alt_outlined, color: kT2, size: 24),
            ),
          ]),
          if (_errorMsg != null) ...[
            const SizedBox(height: 8),
            Text(_errorMsg!, style: const TextStyle(color: kError, fontSize: 12)),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: _onValider,
              style: ElevatedButton.styleFrom(
                backgroundColor: kBrand, elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              ),
              child: const Text('Valider',
                  style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _radioTab(String label, String value) {
    final sel = _mode == value;
    return GestureDetector(
      onTap: () => setState(() => _mode = value),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 18, height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: sel ? kBrand : kBorderSt, width: sel ? 5 : 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(
            color: kT1, fontSize: 14,
            fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
      ]),
    );
  }

  // ── Max it ─────────────────────────────────────────────────────────────────
  Widget _buildMaxIt() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Pour toute autre opération',
          style: TextStyle(color: kT1, fontSize: 13, fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(color: kSurface, borderRadius: BorderRadius.circular(14)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: kBrand, borderRadius: BorderRadius.circular(6)),
            child: const Text('Max it',
                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          title: const Text('Accéder à Max it',
              style: TextStyle(color: kT1, fontSize: 14, fontWeight: FontWeight.w500)),
          trailing: const Icon(Icons.chevron_right_rounded, color: kT3),
        ),
      ),
    ]);
  }

  // ── Historique ─────────────────────────────────────────────────────────────
  Widget _buildHistorique() {
    return Consumer<WalletProvider>(
      builder: (_, wallet, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Historique',
              style: TextStyle(color: kT1, fontSize: 18, fontWeight: FontWeight.w700)),
          const Spacer(),
          const Icon(Icons.arrow_downward_rounded, color: kBrand, size: 20),
        ]),
        const SizedBox(height: 12),
        ...wallet.transactions.take(5).map((tx) => _TxItem(tx: tx, wallet: wallet)),
      ]),
    );
  }
}

// ── Field Input ────────────────────────────────────────────────────────────────
class _FieldInput extends StatelessWidget {
  const _FieldInput({required this.ctrl, required this.hint, required this.type});
  final TextEditingController ctrl;
  final String hint;
  final TextInputType type;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(color: kT1, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kT3, fontSize: 13),
        filled: true, fillColor: kBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBrand, width: 1.5)),
      ),
    );
  }
}

// ── Transaction Item ───────────────────────────────────────────────────────────
class _TxItem extends StatelessWidget {
  const _TxItem({required this.tx, required this.wallet});
  final Transaction tx;
  final WalletProvider wallet;

  @override
  Widget build(BuildContext context) {
    final color = tx.isCredit ? kSuccess : kError;
    final sign  = tx.isCredit ? '+' : '-';
    final phone = tx.phone.replaceAll(' ', '');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(color: kElevated, borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.phone_android_rounded, color: kT2, size: 18),
      ),
      title: Text(tx.label,
          style: const TextStyle(color: kT1, fontSize: 13, fontWeight: FontWeight.w600)),
      subtitle: Text(phone, style: const TextStyle(color: kT2, fontSize: 12)),
      trailing: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('$sign ${wallet.format(tx.amount)} CFA',
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
        Text(tx.date, style: const TextStyle(color: kT3, fontSize: 11)),
      ]),
    );
  }
}

