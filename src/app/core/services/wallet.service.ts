import { Injectable, signal } from '@angular/core';

export interface Transaction {
  id: number;
  label: string;
  phone: string;
  amount: number;
  type: 'debit' | 'credit';
  date: string;
}

@Injectable({ providedIn: 'root' })
export class WalletService {
  private _balance = signal(87500);
  private _balanceVisible = signal(false);
  private _darkMode = signal(true);
  private _scannerEnabled = signal(true);

  balance = this._balance.asReadonly();
  balanceVisible = this._balanceVisible.asReadonly();
  darkMode = this._darkMode.asReadonly();
  scannerEnabled = this._scannerEnabled.asReadonly();

  transactions: Transaction[] = [
    { id: 1, label: 'Transfert envoyé',  phone: '77 277 50 76', amount: 15000,  type: 'debit',  date: '04/07 13:47' },
    { id: 2, label: 'Transfert reçu',    phone: '78 153 49 29', amount: 50000,  type: 'credit', date: '03/07 09:12' },
    { id: 3, label: 'Transfert envoyé',  phone: '70 011 22 33', amount: 35000,  type: 'debit',  date: '02/07 16:30' },
    { id: 4, label: 'Dépôt en agence',   phone: '77 588 44 12', amount: 100000, type: 'credit', date: '01/07 08:15' },
    { id: 5, label: 'Transfert envoyé',  phone: '76 900 11 22', amount: 7500,   type: 'debit',  date: '30/06 17:30' },
    { id: 6, label: 'Transfert reçu',    phone: '77 654 32 10', amount: 20000,  type: 'credit', date: '29/06 12:00' },
  ];

  toggleBalance(): void { this._balanceVisible.update(v => !v); }
  toggleDarkMode(): void { this._darkMode.update(v => !v); }
  toggleScanner(): void  { this._scannerEnabled.update(v => !v); }

  transfer(phone: string, amount: number): Promise<boolean> {
    return new Promise(resolve => {
      setTimeout(() => {
        if (amount > 0 && amount <= this._balance()) {
          this._balance.update(b => b - amount);
          this.transactions.unshift({
            id: Date.now(),
            label: 'Transfert d\'argent',
            phone,
            amount,
            type: 'debit',
            date: new Date().toLocaleDateString('fr-FR', { day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }).replace(',', ''),
          });
          resolve(true);
        } else {
          resolve(false);
        }
      }, 1000);
    });
  }

  formatBalance(amount: number): string {
    return new Intl.NumberFormat('fr-FR').format(amount);
  }
}
