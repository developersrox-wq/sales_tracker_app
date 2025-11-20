import { HttpClient } from "@angular/common/http";

import { Injectable } from "@angular/core";

@Injectable({ providedIn: 'root' })
export class CacheService {
    private $cacheEntries: Map<string, any> = new Map()
    
    constructor(private http: HttpClient) {}

    put(name: string, value: any): any {
        this.$cacheEntries.set(name, value);
    }
    
    get(name: string) {
        return this.$cacheEntries.get(name);
    }
    
    delete(name: string) {
        this.$cacheEntries.delete(name);
    }
}