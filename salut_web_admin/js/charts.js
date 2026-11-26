/**
 * ChartTheme — pengaturan Chart.js bersama (dashboard, tracer study).
 * Warna dibaca dari token tema di css/app.css dan diperbarui saat tema gelap/terang diganti.
 * Dataset menyebut warnanya lewat paletteVars (nama variabel CSS), bukan nilai warna.
 * Dimuat setelah js/chart.umd.min.js dan sebelum skrip halaman.
 */
const ChartTheme = {
    baseOptions: { responsive: true, maintainAspectRatio: false },
    barScales: { x: { grid: { display: false } } },

    cssVar(name) {
        return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
    },

    /** Warna status alumni (sama di semua grafik); status lain memakai abu-abu slate */
    statusVar(label) {
        const map = {
            'Bekerja': '--chart-1',
            'Kuliah / Melanjutkan Studi': '--chart-2',
            'Wirausaha': '--chart-3',
            'Mencari Kerja': '--chart-4'
        };
        return map[label] || '--chart-6';
    },

    paint(chart) {
        chart.data.datasets.forEach(ds => {
            if (ds.gradientVars) {
                // Opsional (hanya bila dataset meminta): gradien vertikal dari warna bawah ke warna atas
                const [from, to] = ds.gradientVars.map(v => this.cssVar(v));
                ds.backgroundColor = (context) => {
                    const c = context.chart;
                    if (!c.chartArea) return from;
                    const g = c.ctx.createLinearGradient(0, c.chartArea.bottom, 0, c.chartArea.top);
                    g.addColorStop(0, from);
                    g.addColorStop(1, to);
                    return g;
                };
            } else if (ds.paletteVars) ds.backgroundColor = ds.paletteVars.map(v => this.cssVar(v));
            if (chart.config.type === 'doughnut') ds.borderColor = this.cssVar('--surface');
        });
        chart.update('none');
    },

    apply() {
        Chart.defaults.color = this.cssVar('--chart-tick');
        Chart.defaults.borderColor = this.cssVar('--chart-grid');
        Object.values(Chart.instances).forEach(c => this.paint(c));
    },

    init() {
        Chart.defaults.font.family = this.cssVar('--font-ui');
        Chart.defaults.font.size = 12;
        this.apply();
        window.onThemeChange = () => this.apply();
        if (document.fonts) document.fonts.ready.then(() => Object.values(Chart.instances).forEach(c => c.update('none')));
    },

    /** Buat (atau buat ulang) grafik pada canvas, warnai dari tema, dan beri ringkasan teks untuk pembaca layar */
    make(id, config, summary) {
        const canvas = document.getElementById(id);
        const previous = Chart.getChart(canvas);
        if (previous) previous.destroy();
        const chart = new Chart(canvas, config);
        this.paint(chart);
        if (summary) canvas.setAttribute('aria-label', summary);
        return chart;
    }
};
ChartTheme.init();

/**
 * Gaya grafik "Crystal Soft" (opsional): tooltip membulat, animasi halus, teks di tengah donat,
 * sumbu bersih. Halaman yang ingin memakainya memanggil ChartTheme.crystal.applyDefaults() sekali.
 */
ChartTheme.crystal = {
    centerText: {
        id: 'centerText',
        afterDraw(chart, args, opts) {
            if (!opts || opts.text === undefined) return;
            const a = chart.chartArea, ctx = chart.ctx;
            const x = (a.left + a.right) / 2, y = (a.top + a.bottom) / 2;
            ctx.save();
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillStyle = ChartTheme.cssVar('--text');
            ctx.font = '600 28px ' + ChartTheme.cssVar('--font-mono');
            ctx.fillText(String(opts.text), x, y - 7);
            ctx.fillStyle = ChartTheme.cssVar('--text-muted');
            ctx.font = '11.5px ' + ChartTheme.cssVar('--font-ui');
            ctx.fillText(opts.label || '', x, y + 16);
            ctx.restore();
        }
    },
    barScales: {
        x: { grid: { display: false }, border: { display: false }, ticks: { padding: 8, color: () => ChartTheme.cssVar('--chart-tick') } },
        y: { beginAtZero: true, border: { display: false }, grid: { drawTicks: false, color: () => ChartTheme.cssVar('--chart-grid') }, ticks: { padding: 10, precision: 0, color: () => ChartTheme.cssVar('--chart-tick') } }
    },
    legend: { labels: { usePointStyle: true, pointStyle: 'circle', boxWidth: 8, boxHeight: 8, padding: 18 } },
    _hooked: false,
    applyDefaults() {
        const tt = Chart.defaults.plugins.tooltip;
        tt.backgroundColor = ChartTheme.cssVar('--surface-raised');
        tt.borderColor = ChartTheme.cssVar('--line-strong');
        tt.borderWidth = 1;
        tt.titleColor = ChartTheme.cssVar('--text');
        tt.bodyColor = ChartTheme.cssVar('--text-muted');
        tt.padding = 12;
        tt.cornerRadius = 12;
        tt.boxPadding = 4;
        tt.usePointStyle = true;
        Chart.defaults.animation.duration = 1000;
        Chart.defaults.animation.easing = 'easeOutQuart';
        if (!this._hooked) {
            this._hooked = true;
            const prev = window.onThemeChange;
            window.onThemeChange = (t) => {
                if (prev) prev(t);
                this.applyDefaults();
                Object.values(Chart.instances).forEach(c => c.update('none'));
            };
        }
    }
};
