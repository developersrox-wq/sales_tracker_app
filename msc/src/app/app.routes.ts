import { Routes } from '@angular/router';

export const routes: Routes = [
    {
        path: '',
        loadComponent: () => import('./home/home').then(e => e.Home),
    },
    {
        path: 'images',
        loadComponent: () => import('./images/images').then(e => e.Images)
    },
    {
        path: 'inventory',
        loadComponent: () => import('./inventory/inventory').then(e => e.Inventory)
    }
];
