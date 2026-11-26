/* Landing page SMK Negeri 1 Liwa: ikon, hitung naik, peta. Tidak memanggil backend, jadi tetap tampil walau server mati. */
(function () {
    // Ikon tambahan khusus kontak (gaya garis sama dengan sprite di auth.js)
    Object.assign(Icons.paths, {
        'map-pin': '<path d="M12 21s-7-6.2-7-11.5a7 7 0 0 1 14 0C19 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
        'phone':   '<path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z"/>',
        'mail':    '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/>',
        'globe':   '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18"/>',
    });
    // Icons.inject() di auth.js hanya jalan bila ada .sidebar, jadi sprite disuntik di sini
    const symbols = Object.keys(Icons.paths).map(n => `<symbol id="i-${n}" viewBox="0 0 24 24">${Icons.paths[n]}</symbol>`).join('');
    document.body.insertAdjacentHTML('afterbegin', `<svg style="position:absolute;width:0;height:0;overflow:hidden" aria-hidden="true" focusable="false"><defs>${symbols}</defs></svg>`);
    document.querySelectorAll('svg.icon').forEach(s => { s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('aria-hidden', 'true'); });

    document.getElementById('tahun').textContent = new Date().getFullYear();

    // Hitung naik saat kartu angka terlihat (dilewati bila pengguna memilih kurangi gerak)
    const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    const fmt = (n, plain) => plain ? String(n) : n.toLocaleString('id-ID');
    const counters = document.querySelectorAll('[data-count]');
    if (!reduce && 'IntersectionObserver' in window) {
        const run = (el) => {
            const end = Number(el.dataset.count), plain = el.hasAttribute('data-plain');
            const start = plain ? end - 23 : 0;   // tahun: naik dari 23 tahun sebelumnya, bukan dari 0
            const t0 = performance.now(), dur = 1400;
            const step = (t) => {
                const p = Math.min((t - t0) / dur, 1), e = 1 - Math.pow(1 - p, 3);
                el.textContent = fmt(Math.round(start + (end - start) * e), plain);
                if (p < 1) requestAnimationFrame(step);
            };
            requestAnimationFrame(step);
        };
        const io = new IntersectionObserver((entries) => entries.forEach(en => {
            if (en.isIntersecting) { run(en.target); io.unobserve(en.target); }
        }), { threshold: 0.6 });
        counters.forEach(el => io.observe(el));
    }

    // Galeri geser: tombol panah + titik penanda dibuat otomatis untuk tiap .lp-gallery berisi >1 foto
    document.querySelectorAll('.lp-gallery').forEach(gal => {
        const track = gal.querySelector('.lp-slides');
        const slides = track.children, n = slides.length;
        if (n < 2) return;
        const label = gal.getAttribute('aria-label') || 'Galeri';
        const btn = (cls, aria) => {
            const b = document.createElement('button');
            b.type = 'button'; b.className = 'lp-gal-btn ' + cls; b.setAttribute('aria-label', aria);
            b.innerHTML = Icons.svg('arrow-right', 18);
            gal.appendChild(b); return b;
        };
        const prev = btn('prev', 'Foto sebelumnya'), next = btn('next', 'Foto berikutnya');
        const dots = document.createElement('div');
        dots.className = 'lp-dots';
        dots.setAttribute('aria-label', label);
        for (let i = 0; i < n; i++) {
            const d = document.createElement('button');
            d.type = 'button'; d.setAttribute('aria-label', `Foto ${i + 1} dari ${n}`);
            d.addEventListener('click', () => go(i));
            dots.appendChild(d);
        }
        gal.appendChild(dots);

        const cur = () => Math.round(track.scrollLeft / track.clientWidth);
        const go = (i) => track.scrollTo({ left: Math.max(0, Math.min(n - 1, i)) * track.clientWidth });
        const sync = () => {
            const i = cur();
            [...dots.children].forEach((d, k) => d.setAttribute('aria-current', String(k === i)));
            prev.disabled = i === 0; next.disabled = i === n - 1;
        };
        prev.addEventListener('click', () => go(cur() - 1));
        next.addEventListener('click', () => go(cur() + 1));
        track.addEventListener('keydown', (e) => {
            if (e.key === 'ArrowLeft')  { e.preventDefault(); go(cur() - 1); }
            if (e.key === 'ArrowRight') { e.preventDefault(); go(cur() + 1); }
        });
        let raf = 0;
        track.addEventListener('scroll', () => { cancelAnimationFrame(raf); raf = requestAnimationFrame(sync); }, { passive: true });
        sync();
    });

    // ── Lightbox: klik foto galeri/karya untuk memperbesar; Esc menutup (bawaan <dialog>) ──
    const lb = document.getElementById('lightbox');
    const lbImg = document.getElementById('lb-img'), lbCap = document.getElementById('lb-cap'), lbCount = document.getElementById('lb-count');
    const lbPrev = document.getElementById('lb-prev'), lbNext = document.getElementById('lb-next');
    let group = [], gi = 0;
    const show = (i) => {
        gi = (i + group.length) % group.length;
        const img = group[gi];
        lbImg.src = img.currentSrc || img.src;
        lbImg.alt = img.alt;
        lbCap.textContent = img.alt;
        lbCount.textContent = group.length > 1 ? `${gi + 1} / ${group.length}` : '';
        lbPrev.hidden = lbNext.hidden = group.length < 2;
    };
    const openLb = (imgs, i) => { group = imgs; show(i); lb.showModal(); };
    document.addEventListener('click', (e) => {
        const img = e.target.closest('.lp-gallery img, .lp-karya-btn img, .lp-karya-btn');
        if (!img) return;
        const el = img.tagName === 'IMG' ? img : img.querySelector('img');
        const scope = el.closest('.lp-slides') || el.closest('.lp-karya');
        const imgs = [...scope.querySelectorAll('img')];
        openLb(imgs, imgs.indexOf(el));
    });
    document.querySelectorAll('.lp-slides').forEach(track => track.addEventListener('keydown', (e) => {
        if (e.key !== 'Enter') return;
        e.preventDefault();   // tanpa ini, Enter yang sama ikut "menekan" tombol Tutup di lightbox
        const imgs = [...track.querySelectorAll('img')];
        openLb(imgs, Math.round(track.scrollLeft / track.clientWidth));
    }));
    lbPrev.addEventListener('click', () => show(gi - 1));
    lbNext.addEventListener('click', () => show(gi + 1));
    document.getElementById('lb-close').addEventListener('click', () => lb.close());
    lb.addEventListener('click', (e) => { if (e.target === lb) lb.close(); });   // klik area gelap = tutup
    lb.addEventListener('keydown', (e) => {
        if (e.key === 'ArrowLeft') show(gi - 1);
        if (e.key === 'ArrowRight') show(gi + 1);
    });

    // ── Salin info kontak satu klik (cadangan execCommand untuk http non-lokal) ──
    const copyText = async (t) => {
        try { await navigator.clipboard.writeText(t); return true; }
        catch {
            const ta = Object.assign(document.createElement('textarea'), { value: t });
            ta.style.cssText = 'position:fixed;opacity:0';
            document.body.appendChild(ta); ta.select();
            const ok = document.execCommand('copy'); ta.remove(); return ok;
        }
    };
    document.querySelectorAll('.lp-copy').forEach(b => b.addEventListener('click', async () => {
        const ok = await copyText(b.dataset.copy);
        b.textContent = ok ? 'Disalin' : 'Gagal';
        b.classList.toggle('is-done', ok);
        setTimeout(() => { b.textContent = 'Salin'; b.classList.remove('is-done'); }, 1800);
    }));

    // ── Efek scroll GSAP: hanya laptop & tanpa "kurangi gerakan". HP = versi sederhana (diam / geser jari) ──
    if (window.gsap && window.ScrollTrigger) {
        gsap.registerPlugin(ScrollTrigger);
        const mm = gsap.matchMedia();
        mm.add('(min-width: 1025px) and (prefers-reduced-motion: no-preference)', () => {
            const top = () => (document.querySelector('.lp-topbar')?.offsetHeight || 64);

            // Hero: foto sekolah (belakang) bergerak lebih lambat; foto siswa (depan) ikut halaman, tetap menempel di dasar
            const hero = document.querySelector('.lp-hero2');
            gsap.to('.lp-hero-bg', { yPercent: 18, ease: 'none', scrollTrigger: { trigger: hero, start: 'top top', end: 'bottom top', scrub: true } });

            // Jurusan: pinned, kartu berganti satu per satu
            const pin = document.querySelector('.lp-pin');
            const cards = gsap.utils.toArray('.lp-pin-stack > *');
            const steps = gsap.utils.toArray('.lp-pin-steps li');
            pin.classList.add('is-pinned');
            const setStep = (i) => steps.forEach((s, k) => s.classList.toggle('is-active', k === i));
            setStep(0);
            gsap.set(cards.slice(1), { autoAlpha: 0, y: 60 });
            const tl = gsap.timeline({
                scrollTrigger: {
                    trigger: '#jurusan', start: () => `top ${top() - 8}px`, end: () => `+=${(cards.length - 1) * innerHeight * 0.7}`,
                    pin: '#jurusan', scrub: 0.6, snap: { snapTo: 1 / (cards.length - 1), duration: 0.35 },
                    onUpdate: (self) => setStep(Math.round(self.progress * (cards.length - 1))),
                },
            });
            cards.slice(1).forEach((c, k) => {
                tl.to(cards[k], { autoAlpha: 0, y: -60, duration: 1 }).to(c, { autoAlpha: 1, y: 0, duration: 1 }, '<');
            });

            // Prestasi: scroll ke bawah menggeser deretan kartu ke samping
            const hs = document.querySelector('.lp-hscroll'), track = hs.querySelector('.lp-htrack');
            const dist = () => Math.max(0, track.scrollWidth - hs.clientWidth + 48);
            hs.classList.add('is-driven');
            const hTween = gsap.to(track, {
                x: () => -dist(), ease: 'none',
                scrollTrigger: { trigger: '#prestasi', start: () => `top ${top() + 8}px`, end: () => `+=${dist()}`, pin: true, scrub: 0.6, invalidateOnRefresh: true },
            });

            return () => {   // dipanggil saat layar mengecil / reduced motion aktif: kembali ke versi sederhana
                pin.classList.remove('is-pinned'); hs.classList.remove('is-driven');
                gsap.set(cards, { clearProps: 'all' }); hTween.revert();
            };
        });
        addEventListener('load', () => ScrollTrigger.refresh());   // ukur ulang setelah foto dimuat
    }

    // Peta hanya dimuat saat online; kalau offline, teks cadangan tetap terlihat
    const peta = document.getElementById('peta');
    if (navigator.onLine) {
        const f = document.createElement('iframe');
        f.title = 'Peta lokasi SMK Negeri 1 Liwa';
        f.loading = 'lazy';
        f.referrerPolicy = 'no-referrer-when-downgrade';
        f.src = 'https://maps.google.com/maps?q=-5.0174,104.1075&z=16&output=embed';
        peta.appendChild(f);
    }
})();
