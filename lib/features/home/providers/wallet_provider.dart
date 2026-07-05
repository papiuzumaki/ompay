import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Transaction {
  final String id, label, phone, date;
  final double amount;
  final bool isCredit;
  const Transaction({
    required this.id, required this.label, required this.phone,
    required this.amount, required this.isCredit, required this.date,
  });
}

class WalletProvider extends ChangeNotifier {
  double _balance = 87500;
  bool _balanceVisible = false;
  bool _darkMode = true;
  bool _scannerEnabled = true;

  final List<Transaction> _transactions = [
    Transaction(id:'1', label:'Transfert envoyé', phone:'77 277 50 76', amount:15000,  isCredit:false, date:'04/07 13:47'),
    Transaction(id:'2', label:'Transfert reçu',   phone:'78 153 49 29', amount:50000,  isCredit:true,  date:'03/07 09:12'),
    Transaction(id:'3', label:'Transfert envoyé', phone:'70 011 22 33', amount:35000,  isCredit:false, date:'02/07 16:30'),
    Transaction(id:'4', label:'Dépôt en agence',  phone:'77 588 44 12', amount:100000, isCredit:true,  date:'01/07 08:15'),
    Transaction(id:'5', label:'Transfert envoyé', phone:'76 900 11 22', amount:7500,   isCredit:false, date:'30/06 17:30'),
  ];

  double get balance => _balance;
  bool get balanceVisible => _balanceVisible;
  bool get darkMode => _darkMode;
  bool get scannerEnabled => _scannerEnabled;
  List<Transaction> get transactions => List.unmodifiable(_transactions);

  String format(double v) =>
      NumberFormat('#,##0', 'fr_FR').format(v).replaceAll(',', ' ');

  void toggleBalance() { _balanceVisible = !_balanceVisible; notifyListeners(); }
  void toggleDark()    { _darkMode = !_darkMode; notifyListeners(); }
  void toggleScanner() { _scannerEnabled = !_scannerEnabled; notifyListeners(); }

  bool transfer(String phone, double amount) {
    if (amount <= 0 || amount > _balance) return false;
    _balance -= amount;
    _transactions.insert(0, Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: 'Transfert d\'argent', phone: phone, amount: amount,
      isCredit: false, date: DateFormat('dd/MM HH:mm').format(DateTime.now()),
    ));
    notifyListeners();
    return true;
  }
}
