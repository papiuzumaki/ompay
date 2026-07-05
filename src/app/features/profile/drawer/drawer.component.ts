import { Component, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
import { WalletService } from '../../../core/services/wallet.service';
import { IconComponent } from '../../../shared/ui/icon/icon.component';

@Component({
  selector: 'app-drawer',
  standalone: true,
  imports: [CommonModule, IconComponent],
  templateUrl: './drawer.component.html',
  styleUrl: './drawer.component.scss',
})
export class DrawerComponent {
  close = output<void>();

  constructor(
    public  auth:   AuthService,
    public  wallet: WalletService,
    private router: Router,
  ) {}

  get userName(): string {
    return this.auth.user()?.name ?? '';
  }

  get userPhone(): string {
    return this.auth.user()?.phone ?? '';
  }

  onLogout(): void {
    this.auth.logout();
    this.close.emit();
    this.router.navigate(['/login']);
  }
}
