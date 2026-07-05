import { Component, OnInit, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router } from '@angular/router';
import { IconComponent } from '../../../shared/ui/icon/icon.component';
import { ButtonComponent } from '../../../shared/ui/button/button.component';

const PIN_LENGTH    = 4;
const CORRECT_PIN   = '1234';
const ERROR_RESET_MS = 700;

@Component({
  selector: 'app-auth-pin',
  standalone: true,
  imports: [CommonModule, IconComponent, ButtonComponent],
  templateUrl: './auth-pin.component.html',
  styleUrl: './auth-pin.component.scss',
})
export class AuthPinComponent implements OnInit {
  keys: string[] = [];

  pin      = signal('');
  errorMsg = signal('');
  shaking  = signal(false);

  constructor(private router: Router) {}

  ngOnInit(): void {
    this.shuffleKeys();
  }

  private shuffleKeys(): void {
    const digits = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
    for (let i = digits.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [digits[i], digits[j]] = [digits[j], digits[i]];
    }
    this.keys = [
      ...digits.slice(0, 4).map(String),
      ...digits.slice(4, 8).map(String),
      ...digits.slice(8, 10).map(String),
      'back',
      'del',
    ];
  }

  get dots(): boolean[] {
    return Array.from({ length: PIN_LENGTH }, (_, i) => i < this.pin().length);
  }

  pressKey(key: string): void {
    if (key === 'back') {
      this.pin.update(p => p.slice(0, -1));
      return;
    }
    if (key === 'del') {
      this.pin.set('');
      return;
    }
    if (this.pin().length >= PIN_LENGTH) return;
    this.pin.update(p => p + key);
    if (this.pin().length === PIN_LENGTH) {
      this.validate();
    }
  }

  private validate(): void {
    if (this.pin() === CORRECT_PIN) {
      this.router.navigate(['/home']);
    } else {
      this.errorMsg.set('Code incorrect. Réessayez.');
      this.shaking.set(true);
      setTimeout(() => {
        this.shaking.set(false);
        this.pin.set('');
        this.errorMsg.set('');
        this.shuffleKeys();
      }, ERROR_RESET_MS);
    }
  }

  close(): void {
    this.router.navigate(['/login']);
  }
}
