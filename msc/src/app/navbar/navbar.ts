import { Component } from '@angular/core';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { LucideAngularModule } from 'lucide-angular';

type NavbarItem = {
  name : string,
  url : string,
  icon : string,
};

@Component({
  selector: 'app-navbar',
  templateUrl: './navbar.html',
  imports: [
    LucideAngularModule, 
    RouterLink,
    RouterLinkActive
  ],
  standalone: true,
  styleUrl: './navbar.scss'
})

export class Navbar {
  public items: NavbarItem[] = [
    {
      name : "Dashboard",
      url : "/",
      icon : 'layout-dashboard',
    },
    {
      name : "Inventory",
      url : "/inventory",
      icon : 'package2'
    },
    {
      name : "Images",
      url : "/images",
      icon : 'image'
    },
  ];
}
