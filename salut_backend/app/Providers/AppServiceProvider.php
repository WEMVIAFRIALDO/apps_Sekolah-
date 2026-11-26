<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Tebak kata sandi dibatasi: 5x/menit per NISN+IP, 30x/menit per IP (satu sekolah sering berbagi IP).
        RateLimiter::for('login', fn (Request $r) => [
            Limit::perMinute(5)->by($r->input('nisn') . '|' . $r->ip()),
            Limit::perMinute(30)->by($r->ip()),
        ]);
    }
}
