/* =============================================
   ACF EDUHUB — Publikasi & Flipbook 3D Directory
   ============================================= */

(function () {
  const DEFAULT_FLIPBOOK_CATEGORIES = [
    { slug: 'profil-lembaga', label: 'Profil Lembaga' },
    { slug: 'laporan-tahunan', label: 'Laporan Tahunan' },
    { slug: 'brosur-panduan', label: 'Brosur & Panduan' },
    { slug: 'kurikulum-modul', label: 'Kurikulum & Modul' },
    { slug: 'riset-studi', label: 'Riset & Studi' },
    { slug: 'program-layanan', label: 'Program Layanan' }
  ];

  const state = {
    items: [],
    activeCategory: 'all',
    searchQuery: ''
  };

  function escapeHtml(text) {
    return String(text || '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function slugify(value) {
    return String(value || '')
      .toLowerCase()
      .trim()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '');
  }

  function getCategoryLabelMap() {
    const map = {};
    DEFAULT_FLIPBOOK_CATEGORIES.forEach((cat) => {
      map[cat.slug] = cat.label;
      map[cat.label.toLowerCase()] = cat.label;
    });

    try {
      const saved = JSON.parse(localStorage.getItem('acf_flipbook_categories') || '[]');
      if (Array.isArray(saved)) {
        saved.forEach((cat) => {
          if (cat && cat.slug && cat.label) {
            map[String(cat.slug).toLowerCase()] = cat.label;
            map[String(cat.label).toLowerCase()] = cat.label;
          } else if (typeof cat === 'string' && cat.trim()) {
            const s = slugify(cat);
            map[s] = cat.trim();
            map[cat.trim().toLowerCase()] = cat.trim();
          }
        });
      }
    } catch (_) {
      // Ignore invalid localStorage data
    }

    return map;
  }

  function normalizeCategory(rawCategory, labelMap) {
    const raw = String(rawCategory || '').trim();
    if (!raw) {
      return { slug: 'profil-lembaga', label: 'Profil Lembaga' };
    }
    const lower = raw.toLowerCase();
    const slug = slugify(raw);
    const label = labelMap[lower] || labelMap[slug] || raw;
    return { slug: slug || 'umum', label };
  }

  function getApiUrl() {
    const base = (window.ACF_API && window.ACF_API.BASE_URL)
      ? window.ACF_API.BASE_URL.replace(/\/+$/, '')
      : '../../BACKEND/api';
    return `${base}/flipbooks.php?status=Aktif`;
  }

  function formatDate(dateStr) {
    if (!dateStr) return '';
    const d = new Date(dateStr);
    if (Number.isNaN(d.getTime())) return '';
    return d.toLocaleDateString('id-ID', {
      day: 'numeric',
      month: 'short',
      year: 'numeric'
    });
  }

  function getFallbackItems() {
    try {
      const cached = JSON.parse(localStorage.getItem('acf_flipbooks_data') || '[]');
      if (Array.isArray(cached) && cached.length > 0) {
        return cached.filter((item) => String(item.status || 'Aktif').toLowerCase() !== 'nonaktif');
      }
    } catch (_) {
      // Ignore
    }
    return [];
  }

  function buildCategories(items) {
    const labelMap = getCategoryLabelMap();
    const categories = new Map();

    DEFAULT_FLIPBOOK_CATEGORIES.forEach((cat) => {
      categories.set(cat.slug, cat.label);
    });

    items.forEach((item) => {
      const cat = normalizeCategory(item.kategori || item.category, labelMap);
      if (!categories.has(cat.slug)) {
        categories.set(cat.slug, cat.label);
      }
    });

    return Array.from(categories.entries()).map(([slug, label]) => ({ slug, label }));
  }

  function renderCategoryFilters() {
    const container = document.getElementById('publikasiCategoriesContainer');
    if (!container) return;

    const categories = buildCategories(state.items);
    const buttons = [
      `<button type="button" class="kabar-filter-btn ${state.activeCategory === 'all' ? 'active' : ''}" data-category="all">Semua</button>`
    ];

    categories.forEach((cat) => {
      const isActive = state.activeCategory === cat.slug ? 'active' : '';
      buttons.push(
        `<button type="button" class="kabar-filter-btn ${isActive}" data-category="${escapeHtml(cat.slug)}">${escapeHtml(cat.label)}</button>`
      );
    });

    container.innerHTML = buttons.join('');

    container.querySelectorAll('.kabar-filter-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        state.activeCategory = btn.getAttribute('data-category') || 'all';
        renderCategoryFilters();
        renderGrid();
      });
    });
  }

  function getFilteredItems() {
    const labelMap = getCategoryLabelMap();
    const query = state.searchQuery.trim().toLowerCase();

    return state.items.filter((item) => {
      const cat = normalizeCategory(item.kategori || item.category, labelMap);
      const matchesCat = state.activeCategory === 'all' || cat.slug === state.activeCategory;
      if (!matchesCat) return false;

      if (!query) return true;
      const haystack = [
        item.judul,
        item.title,
        item.deskripsi,
        item.description,
        cat.label,
        item.file_name
      ].join(' ').toLowerCase();

      return haystack.includes(query);
    });
  }

  function renderGrid() {
    const grid = document.getElementById('publikasiGrid');
    const emptyState = document.getElementById('publikasiEmptyState');
    const countText = document.getElementById('publikasiCountText');
    if (!grid || !emptyState) return;

    const labelMap = getCategoryLabelMap();
    const filtered = getFilteredItems();

    if (countText) {
      countText.innerHTML = `Menampilkan <strong>${filtered.length}</strong> dari <strong>${state.items.length}</strong> dokumen publikasi`;
    }

    if (filtered.length === 0) {
      grid.innerHTML = '';
      grid.style.display = 'none';
      emptyState.style.display = 'block';
      return;
    }

    emptyState.style.display = 'none';
    grid.style.display = 'grid';

    grid.innerHTML = filtered.map((item, idx) => {
      const title = item.judul || item.title || 'Dokumen Publikasi ACF Eduhub';
      const desc = item.deskripsi || item.description || 'Dokumen resmi ACF Eduhub yang dapat dibaca langsung melalui Flipbook 3D atau diunduh dalam format PDF.';
      const cat = normalizeCategory(item.kategori || item.category, labelMap);
      const pages = item.total_pages ? `${item.total_pages} Halaman` : 'Flipbook 3D';
      const size = item.file_size || 'PDF';
      const dateLabel = formatDate(item.created_at || item.updated_at);
      const fileUrl = item.file_url || '';

      return `
        <article class="publikasi-card" data-doc-index="${idx}">
          <div class="publikasi-card-cover">
            <div class="publikasi-card-top-badges">
              <span class="publikasi-cat-badge">${escapeHtml(cat.label)}</span>
              <span class="publikasi-format-badge">Flipbook 3D</span>
            </div>
            <div class="publikasi-cover-icon-row">
              <div class="publikasi-doc-icon">
                <svg viewBox="0 0 24 24"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
              </div>
              <div class="publikasi-cover-meta">
                <div>${escapeHtml(pages)}</div>
                <div>${escapeHtml(size)}</div>
              </div>
            </div>
          </div>

          <div class="publikasi-card-body">
            <h2 class="publikasi-card-title">${escapeHtml(title)}</h2>
            <p class="publikasi-card-desc">${escapeHtml(desc)}</p>

            <div class="publikasi-card-specs">
              <span class="publikasi-spec-item">
                <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                ${escapeHtml(size)}
              </span>
              ${dateLabel ? `
              <span class="publikasi-spec-item">
                <svg viewBox="0 0 24 24"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                ${escapeHtml(dateLabel)}
              </span>` : ''}
            </div>

            <div class="publikasi-card-actions">
              <button type="button" class="btn-publikasi-read" data-open-flipbook="${idx}">
                <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                <span>Baca Flipbook 3D</span>
              </button>
              ${fileUrl ? `
              <a href="${escapeHtml(fileUrl)}" class="btn-publikasi-download" target="_blank" rel="noopener noreferrer" download>
                <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                <span>Unduh</span>
              </a>` : ''}
            </div>
          </div>
        </article>
      `;
    }).join('');

    grid.querySelectorAll('[data-open-flipbook]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const index = Number(btn.getAttribute('data-open-flipbook'));
        const doc = filtered[index];
        if (!doc) return;

        if (typeof window.openFlipbookModal === 'function') {
          window.openFlipbookModal(doc);
        } else if (doc.file_url) {
          window.open(doc.file_url, '_blank', 'noopener,noreferrer');
        }
      });
    });
  }

  async function loadPublikasi() {
    try {
      const response = await fetch(getApiUrl(), { cache: 'no-store' });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const json = await response.json();
      if (json && json.success && json.data && Array.isArray(json.data.items)) {
        state.items = json.data.items;
      } else {
        state.items = getFallbackItems();
      }
    } catch (_) {
      state.items = getFallbackItems();
    }

    renderCategoryFilters();
    renderGrid();
  }

  document.addEventListener('DOMContentLoaded', () => {
    const searchInput = document.getElementById('publikasiSearchInput');
    if (searchInput) {
      searchInput.addEventListener('input', (e) => {
        state.searchQuery = e.target.value || '';
        renderGrid();
      });
    }

    loadPublikasi();
  });
})();
