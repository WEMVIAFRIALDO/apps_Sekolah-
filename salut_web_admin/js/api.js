const Api = {
    token: () => localStorage.getItem('salut_token'),

    headers() {
        const h = { 'Content-Type': 'application/json', 'Accept': 'application/json' };
        if (this.token()) h['Authorization'] = `Bearer ${this.token()}`;
        return h;
    },

    /**
     * Token kedaluwarsa → minta token baru SEKALI (dibagi oleh semua permintaan yang gagal bersamaan,
     * karena token lama langsung masuk daftar hitam setelah diperpanjang). Berhasil → true.
     */
    _refreshing: null,
    refresh() {
        if (!this._refreshing) {
            this._refreshing = fetch(`${API_BASE}/refresh`, { method: 'POST', headers: this.headers() })
                .then(r => (r.ok ? r.json() : null))
                .then(j => { if (j && j.token) { localStorage.setItem('salut_token', j.token); return true; } return false; })
                .catch(() => false)
                .finally(() => { setTimeout(() => { this._refreshing = null; }, 0); });
        }
        return this._refreshing;
    },

    async request(method, path, body = null, retried = false) {
        const opts = { method, headers: this.headers() };
        if (body) opts.body = JSON.stringify(body);
        const res = await fetch(`${API_BASE}${path}`, opts);
        const json = await res.json().catch(() => ({}));
        // 401 di /login = kredensial salah (bukan sesi habis): biarkan halaman login menampilkan pesannya.
        // 401 di /logout = token sudah tidak valid: jangan memanggil Auth.logout() lagi (mencegah pengulangan).
        if (res.status === 401 && path !== '/login' && path !== '/logout') {
            if (!retried && await this.refresh()) return this.request(method, path, body, true);
            Auth.logout(); return;
        }
        if (!res.ok) throw json;
        return json;
    },

    /** fetch mentah (unduh file / unggah FormData) dengan token + perpanjangan otomatis. Mengembalikan Response. */
    async raw(path, opts = {}, retried = false) {
        const headers = { Accept: 'application/json', ...(opts.headers || {}) };
        if (this.token()) headers['Authorization'] = `Bearer ${this.token()}`;
        const res = await fetch(`${API_BASE}${path}`, { ...opts, headers });
        if (res.status === 401) {
            if (!retried && await this.refresh()) return this.raw(path, opts, true);
            Auth.logout(); throw new Error('Sesi berakhir. Silakan masuk lagi.');
        }
        return res;
    },

    get:    (path)        => Api.request('GET',   path),
    post:   (path, body)  => Api.request('POST',  path, body),
    patch:  (path, body)  => Api.request('PATCH', path, body),
    delete: (path)        => Api.request('DELETE', path),

    async upload(path, formData, retried = false) {
        const headers = { 'Accept': 'application/json' };
        if (this.token()) headers['Authorization'] = `Bearer ${this.token()}`;
        const res = await fetch(`${API_BASE}${path}`, { method: 'POST', headers, body: formData });
        const json = await res.json().catch(() => ({}));
        if (res.status === 401) {
            if (!retried && await this.refresh()) return this.upload(path, formData, true);
            Auth.logout(); return;
        }
        if (!res.ok) throw json;
        return json;
    }
};
