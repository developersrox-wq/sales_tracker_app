import { Component } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { Navbar } from './navbar/navbar';
import 'bootstrap/dist/css/bootstrap.css';

@Component({
  selector: 'app-root',
  imports: [
    Navbar, 
    RouterOutlet
  ],
  templateUrl: './app.html'
})

export class App {}
