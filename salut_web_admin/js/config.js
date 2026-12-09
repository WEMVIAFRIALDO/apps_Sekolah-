/**
 * Konfigurasi Web Admin SALUT.
 * Ubah API_BASE sesuai alamat backend, misalnya saat deploy:
 *   const API_BASE = 'https://api.sekolah.sch.id/api';
 * File ini harus dimuat sebelum js/api.js.
 */
// Dibuka dari laptop (localhost / file) memakai backend lokal; selain itu memakai server online.
const API_BASE = ['localhost', '127.0.0.1', ''].includes(location.hostname)
    ? 'http://localhost:8000/api'
    : 'https://salut-api-ua1r.onrender.com/api';
