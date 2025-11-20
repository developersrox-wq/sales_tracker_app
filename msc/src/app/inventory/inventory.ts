import { AfterViewInit, Component, inject } from '@angular/core';
import { LucideAngularModule } from "lucide-angular";
import { HttpClient } from '@angular/common/http';
import { finalize, lastValueFrom, timeout } from 'rxjs';
import { CacheService } from '../../services/cache';

@Component({
  selector: 'app-inventory',
  imports: [LucideAngularModule],
  templateUrl: './inventory.html',
  styleUrl: './inventory.scss'
})

export class Inventory implements AfterViewInit {
  imageSource = 'https://raw.githubusercontent.com/Rojex-Tokar/sales_tracker/refs/heads/main/';
  fetchCategoryUri = 'http://localhost:9999/v1/category';
  fetchLocalesUri = 'http://localhost:9999/v1/locale';
  categories: any[] = [];
  locale:any = null;
  loading = false;
  error: null | String = null;

  constructor(
    private http: HttpClient,
    private cache: CacheService
  ) {}

  hasSubTypes(arr: any) {
    return Array.isArray(arr) && arr.length > 0;
  } 

  getImage(name: String) {
    return this.imageSource + name + '.webp';
  }

  getName(name: string): string {
    if (typeof name != 'string') return '';

    var k = name.split('.');
    var l = this.locale.data;

    for (let w of k) {
      if (typeof l[w] == 'object') {
        l = l[w];
        continue;
      }
      
      else {
        l = l[w];
        break;
      }
    }

    return l;
  }

  ngAfterViewInit() {
     setTimeout(() => {
      this.load();
     });
  }

  async load() {
    try {
      if (this.loading) return;

      this.error = null;
      this.loading = true;

      this.categories = this.cache.get('categories');
      this.locale = this.cache.get('locale');

      if (!this.categories) {
        this.categories = await this.loadCategories();
        this.cache.put('categories', this.categories);
      }

      if (!this.locale) {
        this.locale = await this.loadLocales();
        this.cache.put('locale', this.locale);
      }
    } catch(err) {
      this.error = (err as Error).message;
    } finally {
      this.loading = false;
    }
  }
  
  loadLocales(): any {
    return lastValueFrom(
      this.http.post<any>(this.fetchLocalesUri, null)
      .pipe(timeout(8000))
    );
  }

  loadCategories(): any {
    return lastValueFrom(
      this.http.post<any[]>(this.fetchCategoryUri, null)
      .pipe(timeout(8000))
    );   
  }
}
