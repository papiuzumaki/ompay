import { Component, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { WalletService } from '../../../core/services/wallet.service';
import { IconComponent } from '../../../shared/ui/icon/icon.component';

const PIN_LENGTH   = 4;
const CORRECT_PIN  = '1234';   /* Mock — PIN fixe pour la démo */
const ERROR_RESET_MS = 700;

@Component({
  selector: 'app-pin-pad',
  standalone: true,
  imports: [CommonModule, IconComponent],
  templateUrl: './pin-pad.component.html',
  styleUrl: './pin-pad.component.scss',
})
export class PinPadComponent implements OnInit {
  readonly keys = ['1','2','3','4','5','6','7','8','9','','0','del'];

  pin        = signal('');
  processing = signal(false);
  errorMsg   = signal('');
  successMsg = signal('');
  shaking    = signal(false);

  recipientPhone = '';
  amount         = 0;
  mode: 'payer' | 'transferer' = 'payer';

  constructor(public wallet: WalletService, private router: Router) {}

  ngOnInit(): void {
    const state    = history.state ?? {};
    this.recipientPhone = state.phone  ?? '';
    this.amount         = state.amount ?? 0;
    this.mode           = state.mode   ?? 'payer';
  }

  pressKey(key: string): void {
    if (this.processing() || this.successMsg()) return;

    if (key === 'del') {
      this.pin.update(p => p.slice(0, -1));
      return;
    }

    if (key === '' || this.pin().length >= PIN_LENGTH) return;

    this.pin.update(p => p + key);

    if (this.pin().length === PIN_LENGTH) {
      this.confirm();
    }
  }

  private async confirm(): Promise<void> {
    if (this.pin() !== CORRECT_PIN) {
      this.triggerError('Code PIN incorrect.');
      return;
    }

    this.processing.set(true);
    const ok = await this.wallet.transfer(this.recipientPhone, this.amount);
    this.processing.set(false);

    if (ok) {
      const verb = this.mode === 'payer' ? 'Paiement' : 'Transfert';
      this.successMsg.set(
        `${verb} de ${this.wallet.formatBalance(this.amount)} FCFA effectué.`
      );
      setTimeout(() => this.router.navigate(['/home']), 2000);
    } else {
      this.triggerError('Solde insuffisant pour cette opération.');
    }
  }

  private triggerError(msg: string): void {
    this.errorMsg.set(msg);
    this.shaking.set(true);
    setTimeout(() => {
      this.shaking.set(false);
      this.pin.set('');
      this.errorMsg.set('');
    }, ERROR_RESET_MS);
  }

  goBack(): void { this.router.navigate(['/home']); }

  get dots(): boolean[] {
    return Array.from({ length: PIN_LENGTH }, (_, i) => i < this.pin().length);
  }
}
