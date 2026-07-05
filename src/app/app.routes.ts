import { Routes } from '@angular/router';
import { authGuard } from './core/guards/auth.guard';

export const routes: Routes = [
  { path: '', redirectTo: 'login', pathMatch: 'full' },
  {
    path: 'login',
    loadComponent: () => import('./features/auth/login/login.component').then(m => m.LoginComponent),
  },
  {
    path: 'auth-pin',
    loadComponent: () => import('./features/auth/auth-pin/auth-pin.component').then(m => m.AuthPinComponent),
  },
  {
    path: 'home',
    loadComponent: () => import('./features/dashboard/home/home.component').then(m => m.HomeComponent),
    canActivate: [authGuard],
  },
  {
    path: 'pin',
    loadComponent: () => import('./features/pin/pin-pad/pin-pad.component').then(m => m.PinPadComponent),
    canActivate: [authGuard],
  },
  { path: '**', redirectTo: 'login' },
];
