import { Injectable, signal } from '@angular/core';

export interface User {
  name: string;
  phone: string;
}

@Injectable({ providedIn: 'root' })
export class AuthService {
  private _user = signal<User | null>(null);
  private _authenticated = signal(false);

  user = this._user.asReadonly();
  authenticated = this._authenticated.asReadonly();

  login(phone: string): Promise<boolean> {
    return new Promise(resolve => {
      setTimeout(() => {
        if (phone.length >= 9) {
          this._user.set({ name: 'Pape Oumar', phone });
          this._authenticated.set(true);
          resolve(true);
        } else {
          resolve(false);
        }
      }, 1200);
    });
  }

  logout(): void {
    this._user.set(null);
    this._authenticated.set(false);
  }
}
