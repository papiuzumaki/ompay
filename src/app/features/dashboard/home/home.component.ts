import { Component, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
import { WalletService } from '../../../core/services/wallet.service';
import { DrawerComponent } from '../../profile/drawer/drawer.component';
import { ButtonComponent } from '../../../shared/ui/button/button.component';
import { IconComponent } from '../../../shared/ui/icon/icon.component';

type OperationMode = 'payer' | 'transferer';

@Component({
  selector: 'app-home',
  standalone: true,
  imports: [CommonModule, FormsModule, DrawerComponent, ButtonComponent, IconComponent],
  templateUrl: './home.component.html',
  styleUrl: './home.component.scss',
})
export class HomeComponent {
  mode: OperationMode = 'payer';
  receiverPhone = '';
  amount = '';

  drawerOpen = signal(false);
  processing = signal(false);
  errorMsg   = signal('');

  constructor(
    public  auth:   AuthService,
    public  wallet: WalletService,
    private router: Router,
  ) {}

  toggleDrawer(): void { this.drawerOpen.update(v => !v); }

  setMode(m: OperationMode): void {
    this.mode = m;
    this.errorMsg.set('');
  }

  get recentTransactions() {
    return this.wallet.transactions.slice(0, 5);
  }

  triggerScan(): void {
    const input = document.createElement('input');
    input.type = 'file';
    input.accept = 'image/*';
    (input as any).capture = 'environment';
    input.click();
  }

  stripPhone(phone: string): string {
    return phone.replace(/\s/g, '');
  }

  onValider(): void {
    if (!this.receiverPhone.trim()) {
      this.errorMsg.set('Veuillez saisir un numéro ou code marchand.');
      return;
    }
    if (!this.amount || +this.amount <= 0) {
      this.errorMsg.set('Veuillez saisir un montant valide.');
      return;
    }
    this.errorMsg.set('');
    this.router.navigate(['/pin'], {
      state: { phone: this.receiverPhone, amount: +this.amount, mode: this.mode },
    });
  }
}
