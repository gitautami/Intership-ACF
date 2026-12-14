/* =============================================
   ACF EDUHUB — Publikasi & Flipbook 3D Directory
   ============================================= */

(function () {
  const DEFAULT_FLIPBOOK_CATEGORIES = [
    { slug: 'laporan', label: 'Laporan' },
    { slug: 'hasil-penelitian-kajian', label: 'Hasil Penelitian & Kajian' },
    { slug: 'buku-modul', label: 'Buku & Modul' }
  ];

  const state = {
    items: [],
    activeCategory: 'all',
    activeYear: 'all',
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

  function normalizeCategory(rawCategory, labelMap, title = '') {
    const raw = String(rawCategory || '').trim();
    const lower = raw.toLowerCase();
    const slug = slugify(raw);
    const titleLower = String(title || '').toLowerCase();

    if (
      slug === 'laporan' ||
      slug.startsWith('laporan-') ||
      lower.includes('laporan')
    ) {
      return { slug: 'laporan', label: 'Laporan' };
    }

    if (
      slug === 'hasil-penelitian-kajian' ||
      slug === 'riset-studi' ||
      lower.includes('penelitian') ||
      lower.includes('kajian') ||
      lower.includes('riset')
    ) {
      return { slug: 'hasil-penelitian-kajian', label: 'Hasil Penelitian & Kajian' };
    }

    if (
      slug === 'buku-modul' ||
      slug === 'kurikulum-modul' ||
      slug === 'brosur-panduan' ||
      lower.includes('buku') ||
      lower.includes('modul') ||
      lower.includes('panduan')
    ) {
      return { slug: 'buku-modul', label: 'Buku & Modul' };
    }

    if (!raw || lower === 'artikel') {
      if (titleLower.includes('laporan')) {
        return { slug: 'laporan', label: 'Laporan' };
      }
      if (titleLower.includes('penelitian') || titleLower.includes('kajian') || titleLower.includes('riset')) {
        return { slug: 'hasil-penelitian-kajian', label: 'Hasil Penelitian & Kajian' };
      }
      return { slug: 'buku-modul', label: 'Buku & Modul' };
    }

    const label = labelMap[lower] || labelMap[slug] || raw;
    return { slug: slug || 'buku-modul', label };
  }

  function formatFileSize(sizeValue) {
    if (!sizeValue) return '';
    const raw = String(sizeValue).trim();
    if (/^\d+$/.test(raw)) {
      const bytes = Number(raw);
      if (bytes >= 1024 * 1024) {
        return `${(bytes / (1024 * 1024)).toFixed(1).replace('.', ',').replace(/,0$/, '')} MB`;
      }
      if (bytes >= 1024) {
        return `${Math.round(bytes / 1024)} KB`;
      }
      return `${bytes} B`;
    }
    return raw.replace('.', ',');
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
    const present = new Map();

    // Hanya kumpulkan kategori yang sudah memiliki dokumen aktif
    items.forEach((item) => {
      const cat = normalizeCategory(item.kategori || item.category, labelMap, item.judul || item.title);
      if (!present.has(cat.slug)) {
        present.set(cat.slug, cat.label);
      }
    });

    // Urutkan sesuai urutan kategori resmi (Laporan, Hasil Penelitian & Kajian, Buku & Modul), lalu kategori tambahan lainnya
    const ordered = [];
    DEFAULT_FLIPBOOK_CATEGORIES.forEach((def) => {
      if (present.has(def.slug)) {
        ordered.push({ slug: def.slug, label: present.get(def.slug) });
        present.delete(def.slug);
      }
    });
    present.forEach((label, slug) => {
      ordered.push({ slug, label });
    });

    return ordered;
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

  function getItemYear(item) {
    if (item && (item.tahun_terbit || item.tahun || item.year)) {
      const y = String(item.tahun_terbit || item.tahun || item.year).match(/\b(19|20)\d{2}\b/);
      if (y) return y[0];
    }
    const dateRaw = item && (item.created_at || item.updated_at);
    if (dateRaw) {
      const d = new Date(dateRaw);
      if (!Number.isNaN(d.getTime())) {
        return String(d.getFullYear());
      }
    }
    const titleMatch = String((item && (item.judul || item.title)) || '').match(/\b(19|20)\d{2}\b/);
    return titleMatch ? titleMatch[0] : '';
  }

  function sortNewestFirst(items) {
    return [...items].sort((a, b) => {
      const timeA = Date.parse(a.created_at || a.updated_at || '') || 0;
      const timeB = Date.parse(b.created_at || b.updated_at || '') || 0;
      if (timeB !== timeA) return timeB - timeA;

      const yearA = Number(getItemYear(a)) || 0;
      const yearB = Number(getItemYear(b)) || 0;
      if (yearB !== yearA) return yearB - yearA;

      return (Number(b.id) || 0) - (Number(a.id) || 0);
    });
  }

  function renderYearFilter() {
    const select = document.getElementById('publikasiYearFilter');
    if (!select) return;

    const years = Array.from(
      new Set(state.items.map(getItemYear).filter(Boolean))
    ).sort((a, b) => Number(b) - Number(a));

    const options = ['<option value="all">Semua Tahun</option>'];
    years.forEach((year) => {
      const selected = state.activeYear === year ? ' selected' : '';
      options.push(`<option value="${escapeHtml(year)}"${selected}>Tahun ${escapeHtml(year)}</option>`);
    });

    select.innerHTML = options.join('');
    select.value = years.includes(state.activeYear) ? state.activeYear : 'all';
  }

  function getFilteredItems() {
    const labelMap = getCategoryLabelMap();
    const query = state.searchQuery.trim().toLowerCase();

    return state.items.filter((item) => {
      const cat = normalizeCategory(item.kategori || item.category, labelMap, item.judul || item.title);
      const matchesCat = state.activeCategory === 'all' || cat.slug === state.activeCategory;
      if (!matchesCat) return false;

      if (state.activeYear !== 'all') {
        if (getItemYear(item) !== state.activeYear) return false;
      }

      if (!query) return true;
      const haystack = [
        item.judul,
        item.title,
        item.deskripsi,
        item.description,
        cat.label,
        item.file_name,
        getItemYear(item)
      ].join(' ').toLowerCase();

      return haystack.includes(query);
    });
  }

  function buildStandardFileName(item, cat, year) {
    const existingName = String(item.file_name || '').trim();
    if (/^ACF_[A-Za-z0-9_-]+_\d{4}\.pdf$/i.test(existingName)) {
      return existingName;
    }
    const catPart = String(cat.label || 'Dokumen')
      .replace(/[^a-zA-Z0-9]+/g, '_')
      .replace(/^_+|_+$/g, '');
    const titleWords = String(item.judul || item.title || 'Publikasi')
      .trim()
      .split(/\s+/)
      .slice(0, 4)
      .join('_')
      .replace(/[^a-zA-Z0-9_-]+/g, '');
    const yearPart = year || String(new Date().getFullYear());
    return `ACF_${catPart}_${titleWords || 'Dokumen'}_${yearPart}.pdf`;
  }

  function isExternalUrl(url) {
    return /^https?:\/\//i.test(String(url || '').trim());
  }

  async function renderPdfCovers() {
    if (!window.pdfjsLib) return;
    if (!window.pdfjsLib.GlobalWorkerOptions.workerSrc) {
      window.pdfjsLib.GlobalWorkerOptions.workerSrc =
        (window.ACF_FRONTEND_PATH ? `${window.ACF_FRONTEND_PATH}/js/vendor/pdf.worker.min.js` : '../js/vendor/pdf.worker.min.js');
    }

    const canvases = document.querySelectorAll('canvas.publikasi-pdf-cover-canvas[data-pdf-url]');
    for (const canvas of canvases) {
      const rawPdfUrl = canvas.getAttribute('data-pdf-url');
      if (!rawPdfUrl) continue;
      const pdfUrl = (typeof window.ACF_RESOLVE_URL === 'function')
        ? window.ACF_RESOLVE_URL(rawPdfUrl)
        : rawPdfUrl;
      try {
        const loadingTask = window.pdfjsLib.getDocument({ url: pdfUrl, disableRange: true, disableStream: true });
        const pdf = await loadingTask.promise;
        const page = await pdf.getPage(1);
        const viewport = page.getViewport({ scale: 0.7 });
        canvas.width = viewport.width;
        canvas.height = viewport.height;
        const ctx = canvas.getContext('2d');
        await page.render({ canvasContext: ctx, viewport }).promise;
        canvas.style.display = 'block';
        const fallback = canvas.parentElement && canvas.parentElement.querySelector('.publikasi-cover-fallback');
        if (fallback) fallback.style.display = 'none';
      } catch (_) {
        canvas.style.display = 'none';
      }
    }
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
      const desc = item.deskripsi || item.description || 'Dokumen resmi ACF Eduhub yang dapat dibaca secara daring maupun diunduh dalam format PDF.';
      const cat = normalizeCategory(item.kategori || item.category, labelMap, title);
      const year = getItemYear(item) || '2026';
      const author = item.penulis || item.penyusun || item.author || 'ACF Eduhub';
      const formattedSize = formatFileSize(item.file_size);
      const fileInfo = formattedSize ? `PDF, ${formattedSize}` : 'PDF';
      const totalPages = Number(item.total_pages) > 0 ? `${item.total_pages} Halaman` : '';
      const fileUrl = item.file_url || '';
      const coverUrl = item.cover_url || '';
      const externalDoc = isExternalUrl(fileUrl);
      const standardDownloadName = buildStandardFileName(item, cat, year);
      const readOnlineUrl = externalDoc
        ? fileUrl
        : `profil-lembaga.html?file=${encodeURIComponent(fileUrl)}&title=${encodeURIComponent(title)}&desc=${encodeURIComponent(desc)}&download=${encodeURIComponent(standardDownloadName)}&from=publikasi`;

      const coverHtml = coverUrl
        ? `<img src="${escapeHtml(coverUrl)}" alt="Sampul ${escapeHtml(title)}" class="publikasi-card-cover-img" loading="lazy">`
        : `
          <div class="publikasi-cover-fallback">
            <div class="publikasi-doc-icon">
              <svg viewBox="0 0 24 24"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>
            </div>
            <span class="publikasi-cover-fallback-label">Dokumen PDF ACF Eduhub</span>
          </div>
          ${fileUrl ? `<canvas class="publikasi-pdf-cover-canvas" data-pdf-url="${escapeHtml(fileUrl)}" style="display:none;"></canvas>` : ''}
        `;

      return `
        <article class="publikasi-card" data-doc-index="${idx}">
          <div class="publikasi-card-cover">
            ${coverHtml}
          </div>

          <div class="publikasi-card-body">
            <div class="publikasi-card-meta-top">
              <span class="publikasi-cat-badge">${escapeHtml(cat.label)}</span>
              <span class="publikasi-year-badge">${escapeHtml(year)}</span>
            </div>

            <h2 class="publikasi-card-title">${escapeHtml(title)}</h2>

            <div class="publikasi-card-author">
              <svg viewBox="0 0 24 24"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
              <span>${escapeHtml(author)}</span>
            </div>

            <p class="publikasi-card-desc">${escapeHtml(desc)}</p>

            <div class="publikasi-card-specs">
              <span class="publikasi-spec-item">
                <svg viewBox="0 0 24 24"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                ${escapeHtml(fileInfo)}
              </span>
              ${totalPages ? `
              <span class="publikasi-spec-item">
                <svg viewBox="0 0 24 24"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                ${escapeHtml(totalPages)}
              </span>` : ''}
            </div>

            <div class="publikasi-card-actions">
              <a href="${escapeHtml(readOnlineUrl)}" class="btn-publikasi-read" target="_blank" ${externalDoc ? 'rel="noopener noreferrer"' : ''} style="text-decoration: none;">
                <svg viewBox="0 0 24 24" width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
                <span>Baca Online</span>
              </a>
              ${fileUrl ? `
              <a href="${escapeHtml(fileUrl)}" class="btn-publikasi-download" target="_blank" rel="noopener noreferrer" ${externalDoc ? '' : `download="${escapeHtml(standardDownloadName)}"`}>
                <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.2"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                <span>${externalDoc ? 'Sumber Asli' : 'Unduh PDF'}</span>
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

    renderPdfCovers();
  }

  async function loadPublikasi() {
    let rawItems = [];
    try {
      const response = await fetch(getApiUrl(), { cache: 'no-store' });
      if (!response.ok) throw new Error(`HTTP ${response.status}`);
      const json = await response.json();
      if (json && json.success && json.data && Array.isArray(json.data.items)) {
        rawItems = json.data.items;
      } else {
        rawItems = getFallbackItems();
      }
    } catch (_) {
      rawItems = getFallbackItems();
    }

    state.items = sortNewestFirst(rawItems);
    renderCategoryFilters();
    renderYearFilter();
    renderGrid();
  }

  document.addEventListener('DOMContentLoaded', () => {
    const params = new URLSearchParams(window.location.search);
    const paramCat = params.get('kategori') || params.get('category');
    const paramYear = params.get('tahun') || params.get('year');

    if (paramCat) {
      const normalized = slugify(paramCat);
      if (normalized === 'laporan' || normalized.startsWith('laporan-')) {
        state.activeCategory = 'laporan';
      } else if (normalized === 'riset-studi' || normalized.includes('penelitian') || normalized.includes('kajian')) {
        state.activeCategory = 'hasil-penelitian-kajian';
      } else if (normalized === 'kurikulum-modul' || normalized === 'brosur-panduan' || normalized.includes('buku') || normalized.includes('modul')) {
        state.activeCategory = 'buku-modul';
      } else {
        state.activeCategory = normalized;
      }
    }
    if (paramYear && /^\d{4}$/.test(paramYear.trim())) {
      state.activeYear = paramYear.trim();
    }

    const searchInput = document.getElementById('publikasiSearchInput');
    if (searchInput) {
      searchInput.addEventListener('input', (e) => {
        state.searchQuery = e.target.value || '';
        renderGrid();
      });
    }

    const yearSelect = document.getElementById('publikasiYearFilter');
    if (yearSelect) {
      yearSelect.addEventListener('change', (e) => {
        state.activeYear = e.target.value || 'all';
        renderGrid();
      });
    }

    loadPublikasi();
  });
})();
