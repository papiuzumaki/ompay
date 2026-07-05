import { Component, OnInit, OnDestroy, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { AuthService } from '../../../core/services/auth.service';
import { ButtonComponent } from '../../../shared/ui/button/button.component';

interface Slide {
  readonly highlight: string;
  readonly rest: string;
  readonly description: string;
}

const SLIDES: Slide[] = [
  {
    highlight: 'Transférer',
    rest: ' de l\'argent',
    description: 'Envoyez rapidement et en toute sécurité de l\'argent à un proche qui possède un compte Orange Money.',
  },
  {
    highlight: 'Payer',
    rest: ' vos factures',
    description: 'Réglez SENELEC, WOYAFAL et vos abonnements directement depuis votre téléphone.',
  },
  {
    highlight: 'Gérer',
    rest: ' votre solde',
    description: 'Consultez votre solde, suivez vos dépenses et restez en contrôle de vos finances.',
  },
];

const SLIDE_INTERVAL_MS = 4000;

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [CommonModule, FormsModule, ButtonComponent],
  templateUrl: './login.component.html',
  styleUrl: './login.component.scss',
})
export class LoginComponent implements OnInit, OnDestroy {
  readonly slides = SLIDES;

  phone   = '';
  loading = signal(false);
  error   = signal('');
  slide   = signal(0);

  private timer?: ReturnType<typeof setInterval>;

  constructor(private auth: AuthService, private router: Router) {}

  ngOnInit(): void {
    this.timer = setInterval(() => {
      this.slide.update(i => (i + 1) % this.slides.length);
    }, SLIDE_INTERVAL_MS);
  }

  ngOnDestroy(): void {
    clearInterval(this.timer);
  }

  goToSlide(index: number): void {
    this.slide.set(index);
    clearInterval(this.timer);
    this.timer = setInterval(() => {
      this.slide.update(i => (i + 1) % this.slides.length);
    }, SLIDE_INTERVAL_MS);
  }

  async onLogin(): Promise<void> {
    const clean = this.phone.replace(/\s/g, '');
    if (clean.length < 9) {
      this.error.set('Numéro invalide — 9 chiffres minimum.');
      return;
    }
    this.error.set('');
    this.loading.set(true);
    const ok = await this.auth.login(clean);
    this.loading.set(false);
    if (ok) {
      this.router.navigate(['/auth-pin']);
    } else {
      this.error.set('Ce numéro n\'est pas reconnu. Vérifiez et réessayez.');
    }
  }
}
