/**
 * ACF EDUHUB — Program Layanan Interactions & Dynamic Renderer
 * Terhubung langsung dengan Portal Admin (localStorage: acf_programs_data)
 */

/**
 * Auto-adjust program card image wrapper and img to match the genuine aspect ratio of the uploaded photo.
 */
function adjustProgramImgRatio(img) {
  if (!img) return;
  const wrap = img.closest ? img.closest('.program-card-img-wrap') : img.parentElement;
  if (!wrap) return;

  const nw = img.naturalWidth;
  const nh = img.naturalHeight;
  if (nw && nh && nh > 0) {
    const ratio = nw / nh;
    wrap.style.aspectRatio = `${nw} / ${nh}`;
    img.style.aspectRatio = `${nw} / ${nh}`;
    img.style.objectFit = 'cover';
    img.style.width = '100%';
    img.style.height = '100%';

    if (ratio < 0.88) {
      wrap.classList.add('is-portrait');
      wrap.classList.remove('is-landscape', 'is-square');
    } else if (ratio > 1.15) {
      wrap.classList.add('is-landscape');
      wrap.classList.remove('is-portrait', 'is-square');
    } else {
      wrap.classList.add('is-square');
      wrap.classList.remove('is-portrait', 'is-landscape');
    }
  }
}
window.adjustProgramImgRatio = adjustProgramImgRatio;

window.addEventListener('load', () => {
  document.querySelectorAll('.program-card-img').forEach(img => {
    if (img.complete && img.naturalWidth) {
      adjustProgramImgRatio(img);
    } else {
      img.addEventListener('load', () => adjustProgramImgRatio(img));
    }
  });
});

const DEFAULT_PROGRAMS = [
  {
    id: 'PRG-01',
    categoryId: 'kategori-1',
    categoryNum: 4,
    categoryTitle: 'Keberlanjutan Unit Pendidikan',
    categoryDesc: 'Penguatan kelembagaan dan pendanaan mandiri untuk memastikan sekolah-sekolah di wilayah prasejahtera dapat beroperasi secara berkelanjutan dengan kualitas prima.',
    divisi: 'Sekolah Juara',
    title: 'Program Beasiswa & Keberlanjutan Sekolah Juara',
    cover: '../assets/unit-pendidikan/Sekolah Juara.jpg',
    quote: 'Mendukung kuota beasiswa dan kebutuhan operasional Sekolah Juara agar akses pendidikan berkualitas tetap terjangkau bagi anak dari keluarga kurang mampu, di tengah proses menuju kemandirian finansial sekolah.',
    buktiKapasitas: 'Saat ini menopang 518 siswa penerima beasiswa dari total 1.662 siswa di 10 Sekolah Juara — bagian dari model cross-subsidy yang berjalan sejak ACF mengelola langsung jaringan ini pada 2023.',
    kebutuhanDukungan: 'Dana penuh/sebagian (per kursi beasiswa), In-kind',
    metric: '10 Sekolah Juara di Indonesia',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-01'
  },
  {
    id: 'PRG-02',
    categoryId: 'kategori-1',
    categoryNum: 4,
    categoryTitle: 'Keberlanjutan Unit Pendidikan',
    categoryDesc: 'Penguatan kelembagaan dan pendanaan mandiri untuk memastikan sekolah-sekolah di wilayah prasejahtera dapat beroperasi secara berkelanjutan dengan kualitas prima.',
    divisi: 'Sekolah Daya Setara',
    title: 'Kesejahteraan Guru & Operasional Sekolah Daya Setara',
    cover: '../assets/unit-pendidikan/Sekolah Daya Setara (1).JPG',
    quote: 'Mendukung kesejahteraan tutor/guru dan kebutuhan operasional PKBM Sekolah Daya Setara — seluruh 150 warga belajar yang dilayani saat ini adalah penerima beasiswa penuh, menjadikan dukungan mitra krusial bagi keberlangsungan layanan yang ada.',
    buktiKapasitas: 'Melayani 150 warga belajar (100% beasiswa, tanpa siswa reguler berbayar) di beberapa titik PKBM (Lembang, Ngamprah, Pangandaran, Sukabumi, Indramayu, Jayapura).',
    kebutuhanDukungan: 'Dana sebagian, In-kind',
    metric: '150 Warga Belajar (100% Beasiswa)',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-02'
  },
  {
    id: 'PRG-03',
    categoryId: 'kategori-2',
    categoryNum: 1,
    categoryTitle: 'Tanggap Bencana & Pemulihan',
    categoryDesc: 'Respons cepat terintegrasi mencakup dukungan psikososial anak, pelatihan psikososial guru terdampak, hingga bantuan dasar pangan, sandang, dan hunian darurat.',
    divisi: 'Guruverse.ID & ACF Educare (lintas-divisi)',
    title: 'Layanan Pascabencana',
    cover: '../assets/layanan-program/IMG_6436.jpg',
    quote: 'Respons pascabencana yang terintegrasi — mencakup dukungan psikososial untuk anak-anak korban, pelatihan psikososial untuk guru di lokasi terdampak, serta penyaluran bantuan dasar berupa pangan, sandang, dan papan/hunian sementara.',
    buktiKapasitas: '100 guru terlatih di Aceh Tamiang; respons darurat dan sekolah darurat sedang berjalan di Flores NTT pascagempa Agustus 2026, berkolaborasi dengan Sharing Happiness.',
    kebutuhanDukungan: 'Dana penuh, In-kind (pangan, sandang, papan)',
    metric: '100 Guru Terlatih & Respons Flores NTT',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-03'
  },
  {
    id: 'PRG-04',
    categoryId: 'kategori-3',
    categoryNum: 2,
    categoryTitle: 'Kesejahteraan Ekosistem Sekolah',
    categoryDesc: 'Dukungan terpadu berkelanjutan bagi guru honorer, tenaga penunjang, dan keluarga prasejahtera di sekitar lingkungan sekolah sepanjang tahun.',
    divisi: 'ACF Educare (Donasi Pendidikan)',
    title: 'Kesejahteraan Ekosistem Sekolah',
    cover: '../assets/donasi/Kado Lebaran Penjaga Sekolah.jpg',
    quote: 'Dukungan berkelanjutan bagi tenaga yang menopang ekosistem sekolah — guru honorer, penjaga sekolah, dan keluarga prasejahtera di lingkungan sekolah. Ramadhan menjadi salah satu momentum kampanye, bukan satu-satunya waktu penyaluran.',
    buktiKapasitas: 'Ramadhan 2026 — 345 paket tersalur di 21 wilayah untuk guru honorer, penjaga sekolah, dan keluarga dhuafa.',
    kebutuhanDukungan: 'Dana penuh, In-kind',
    metric: '345 Paket Tersalur (21 Wilayah)',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-04'
  },
  {
    id: 'PRG-05',
    categoryId: 'kategori-4',
    categoryNum: 3,
    categoryTitle: 'Kemanusiaan Internasional',
    categoryDesc: 'Penyaluran bantuan kemanusiaan dan kebutuhan dasar bagi anak-anak di wilayah krisis serta konflik global.',
    divisi: 'ACF Educare (Donasi Pendidikan)',
    title: 'Bantuan Kemanusiaan Internasional',
    cover: '../assets/layanan-program/photo_2026-11-17_16-09-25.jpg',
    quote: 'Penyaluran bantuan dasar bagi anak-anak di wilayah konflik, dihimpun dari keluarga besar ACF Eduhub dan donatur publik.',
    buktiKapasitas: 'Tahap 1 (1 September 2026) — makanan hangat untuk 260 anak di 2 shelter pengungsian Gaza, bekerja sama dengan Baitul Mal Muamalat.',
    kebutuhanDukungan: 'Dana penuh',
    metric: 'Makanan Hangat 260 Anak (Gaza)',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-05'
  },
  {
    id: 'PRG-06',
    categoryId: 'kategori-5',
    categoryNum: 5,
    categoryTitle: 'Forum & Advokasi Pendidikan',
    categoryDesc: 'Membangun ruang diskursus kebijakan, publikasi riset implementasi di lapangan, dan advokasi arah tren pendidikan nasional.',
    divisi: 'Guruverse.ID',
    title: 'Education Outlook — Forum Tahunan Pendidikan',
    cover: '../assets/layanan-program/Web Banner Education Maret 2026-03.jpg',
    quote: 'Forum hybrid tahunan yang menghadirkan pembuat kebijakan, akademisi, dan praktisi pendidikan untuk membahas arah dan tren pendidikan nasional.',
    buktiKapasitas: 'Edisi 2026 digelar hybrid di Bandung, 6 Desember 2025, dihadiri perwakilan Kemendikdasmen, DPR RI Komisi X, dan UPI, diikuti ratusan pendidik.',
    kebutuhanDukungan: 'Dana sebagian (sponsorship), In-kind (venue, media)',
    metric: 'Edisi 2026 Hybrid Bandung',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-06'
  },
  {
    id: 'PRG-07',
    categoryId: 'kategori-6',
    categoryNum: 6,
    categoryTitle: 'Kepemimpinan & Manajemen Sekolah',
    categoryDesc: 'Layanan konsultasi dan pendampingan manajemen sekolah, strategi SPMB/PPDB, serta studi kelayakan pendirian unit pendidikan.',
    divisi: 'Guruverse.ID',
    title: 'Konsultasi & Pendampingan Manajemen Sekolah',
    cover: '../assets/layanan-program/Workshop SPMB.jpg',
    quote: 'Layanan konsultasi fleksibel bagi sekolah atau yayasan lain — mencakup manajemen sekolah, strategi PPDB/SPMB, hingga studi kelayakan (feasibility study) pendirian atau pengembangan sekolah. Tim yang menangani menyesuaikan kebutuhan spesifik klien.',
    buktiKapasitas: 'Pernah dijalankan lewat Ceria Training Center (Bengkel Manajemen Sekolah & SPMB), didukung pengalaman langsung ACF mengelola jaringan 10 Sekolah Juara dan 7 Sekolah Daya Setara.',
    kebutuhanDukungan: 'Jasa konsultasi berbayar (revenue line ACF, di bawah Guruverse.ID)',
    metric: 'Pengalaman 10 Sekolah Juara & 7 Sekolah Daya Setara',
    actionLink: 'jadi-mitra-program.html',
    actionText: 'Jadi Mitra Program',
    status: 'Terbit',
    createdAt: '2026-01-07'
  }
];

document.addEventListener('DOMContentLoaded', () => {
  // Sinkronisasi pembaruan data program ke localStorage
  try {
    const CACHE_VERSION = 'v2_sekolah_juara_beasiswa_2026';
    if (localStorage.getItem('acf_programs_data_version') !== CACHE_VERSION) {
      let stored = localStorage.getItem('acf_programs_data');
      if (stored) {
        let list = JSON.parse(stored);
        if (Array.isArray(list)) {
          let updated = false;
          list = list.map(item => {
            if (item.id === 'PRG-01') {
              item.quote = 'Mendukung kuota beasiswa dan kebutuhan operasional Sekolah Juara agar akses pendidikan berkualitas tetap terjangkau bagi anak dari keluarga kurang mampu, di tengah proses menuju kemandirian finansial sekolah.';
              item.buktiKapasitas = 'Saat ini menopang 518 siswa penerima beasiswa dari total 1.662 siswa di 10 Sekolah Juara — bagian dari model cross-subsidy yang berjalan sejak ACF mengelola langsung jaringan ini pada 2023.';
              item.kebutuhanDukungan = 'Dana penuh/sebagian (per kursi beasiswa), In-kind';
              updated = true;
            }
            return item;
          });
          if (updated) {
            localStorage.setItem('acf_programs_data', JSON.stringify(list));
          }
        }
      }
      localStorage.setItem('acf_programs_data_version', CACHE_VERSION);
    }
  } catch (e) {}

  const sidebarDrawer = document.getElementById('sidebarNavDrawer');
  const sidebarOverlay = document.getElementById('sidebarNavOverlay');
  const programContainer = document.getElementById('programCategoriesContainer');
  const bannerDesc = document.getElementById('programBannerDesc');

  function getScrollOffset() {
    const mainNav = document.getElementById('mainNavbar');
    const navH = mainNav ? mainNav.offsetHeight : 70;
    return navH + 16;
  }

  function smoothScrollTo(targetEl) {
    if (!targetEl) return;
    const targetPos = targetEl.getBoundingClientRect().top + window.pageYOffset - getScrollOffset();
    window.scrollTo({ top: targetPos, behavior: 'smooth' });
  }

  // Smooth scroll handler for any anchor links on the page
  function bindAnchorLinks() {
    const inPageLinks = document.querySelectorAll('a[href^="#"]');
    inPageLinks.forEach(link => {
      link.addEventListener('click', (e) => {
        const targetId = link.getAttribute('href');
        if (targetId && targetId.length > 1 && targetId.startsWith('#')) {
          const targetEl = document.querySelector(targetId);
          if (targetEl) {
            e.preventDefault();
            const closeBtn = document.getElementById('sidebarCloseBtn');
            if (sidebarDrawer && sidebarDrawer.classList.contains('active') && closeBtn) {
              closeBtn.click();
            }
            smoothScrollTo(targetEl);
            if (history.pushState) {
              history.pushState(null, null, targetId);
            }
          }
        }
      });
    });
  }

  // Render Programs dynamically from localStorage
  function getMitraActionLink(prg) {
    const base = prg.actionLink || 'jadi-mitra-program.html';
    if (base.includes('jadi-mitra-program') || base.includes('form-mitra')) {
      const cleanUrl = base.split('#')[0];
      const sep = cleanUrl.includes('?') ? '&' : '?';
      if (!cleanUrl.includes('program=')) {
        return `${cleanUrl}${sep}program=${encodeURIComponent(prg.title || '')}#formMitraProgram`;
      }
      return `${cleanUrl}#formMitraProgram`;
    }
    return base;
  }

  async function renderDynamicPrograms() {
    if (!programContainer) return;

    let programs = null;

    // Sinkronisasi data real-time dari MySQL Backend API jika online
    if (window.ACF_API && window.ACF_API.programs) {
      try {
        const serverPrograms = await window.ACF_API.programs.getAll({ status: 'Terbit' });
        if (Array.isArray(serverPrograms) && serverPrograms.length > 0) {
          programs = serverPrograms;
        }
      } catch (err) {
        console.warn('Program API offline, fallback ke cache lokal:', err);
      }
    }

    if (!programs) {
      try {
        const stored = localStorage.getItem('acf_programs_data');
        if (stored) {
          programs = JSON.parse(stored);
        }
      } catch (e) {}
    }

    // Inisialisasi awal ke localStorage jika belum ada data
    if (!programs || !Array.isArray(programs) || programs.length === 0) {
      programs = [...DEFAULT_PROGRAMS];
      try {
        localStorage.setItem('acf_programs_data', JSON.stringify(programs));
      } catch (e) {}
    } else {
      // Auto-sync jika PRG-01 masih memuat data lama di cache browser
      const p1 = programs.find(p => p.id === 'PRG-01');
      if (p1 && (p1.quote.includes('100% bebas biaya') || p1.buktiKapasitas.includes('Mengelola 10 cabang'))) {
        p1.quote = 'Mendukung kuota beasiswa dan kebutuhan operasional Sekolah Juara agar akses pendidikan berkualitas tetap terjangkau bagi anak dari keluarga kurang mampu, di tengah proses menuju kemandirian finansial sekolah.';
        p1.buktiKapasitas = 'Saat ini menopang 518 siswa penerima beasiswa dari total 1.662 siswa di 10 Sekolah Juara — bagian dari model cross-subsidy yang berjalan sejak ACF mengelola langsung jaringan ini pada 2023.';
        p1.kebutuhanDukungan = 'Dana penuh/sebagian (per kursi beasiswa), In-kind';
        try { localStorage.setItem('acf_programs_data', JSON.stringify(programs)); } catch (e) {}
      }
    }

    // Filter hanya program yang berstatus Terbit
    const published = programs.filter(p => p.status === 'Terbit');

    if (published.length === 0) {
      programContainer.innerHTML = `
        <div class="container" style="text-align: center; padding: 80px 20px; color: #64748B;">
          <p style="font-size: 1.15rem; font-weight: 600; margin-bottom: 8px;">Belum ada program layanan yang dipublikasikan saat ini.</p>
          <p style="font-size: 0.9rem;">Admin dapat mempublikasikan program melalui Portal Admin ACF Eduhub.</p>
        </div>
      `;
      return;
    }

    // Kelompokkan berdasarkan Kategori
    const categoryMap = new Map();
    published.forEach(p => {
      const catKey = p.categoryId || 'kategori-1';
      if (!categoryMap.has(catKey)) {
        categoryMap.set(catKey, {
          id: catKey,
          num: p.categoryNum || (categoryMap.size + 1),
          title: (p.categoryTitle || '').replace(/\s*\(\d+\s*Program\)/i, '').trim(),
          desc: p.categoryDesc || '',
          programs: []
        });
      }
      categoryMap.get(catKey).programs.push(p);
    });

    // Urutkan kategori: Sosial dulu (kategori-2, kategori-3, kategori-4) lalu Pendidikan (kategori-1, kategori-5, kategori-6)
    const categoryOrder = ['kategori-2', 'kategori-3', 'kategori-4', 'kategori-1', 'kategori-5', 'kategori-6'];
    const sortedCategories = Array.from(categoryMap.values()).sort((a, b) => {
      const idxA = categoryOrder.indexOf(a.id);
      const idxB = categoryOrder.indexOf(b.id);
      const rankA = idxA !== -1 ? idxA : 100 + (a.num || 0);
      const rankB = idxB !== -1 ? idxB : 100 + (b.num || 0);
      return rankA - rankB;
    });

    let html = '';
    sortedCategories.forEach((cat, idx) => {
      const displayNum = idx + 1;
      const programCount = cat.programs.length;
      const countSuffix = ` (${programCount} Program)`;
      const fullTitle = `${cat.title}${countSuffix}`;

      html += `
        <!-- Kategori: ${fullTitle} -->
        <section class="program-category-section" id="${cat.id}">
          <div class="container">
            <div class="category-block-header reveal visible">
              <div class="category-block-num">${displayNum}</div>
              <div>
                <h2 class="category-block-title">${fullTitle}</h2>
                <p class="category-block-desc">${cat.desc}</p>
              </div>
            </div>

            <div class="programs-subgrid">
              ${cat.programs.map((prg, idx) => `
                <!-- Program Card: ${prg.title} -->
                <div class="program-detail-card reveal visible" id="program-${prg.id || idx}">
                  <div class="program-card-img-wrap">
                    <img src="${prg.cover || '../assets/unit-pendidikan/Sekolah Juara.jpg'}" alt="${prg.title}" class="program-card-img" loading="lazy" onload="window.adjustProgramImgRatio && window.adjustProgramImgRatio(this)" onerror="this.onerror=null; this.src='../assets/logo-acf/LOGO_ACF-removebg-preview.png';">
                  </div>
                  <div class="program-card-content">
                    <div>
                      <div class="program-card-header-meta">
                        <span class="program-divisi-tag">Divisi: ${prg.divisi || 'ACF Eduhub'}</span>
                      </div>
                      <h4>${prg.title}</h4>
                      <div class="program-quote-box">
                        ${prg.quote || ''}
                      </div>
                      <div class="program-meta-list">
                        ${prg.buktiKapasitas ? `<div class="program-meta-row"><strong>Bukti Kapasitas:</strong> ${prg.buktiKapasitas}</div>` : ''}
                        ${prg.kebutuhanDukungan ? `<div class="program-meta-row"><strong>Kebutuhan Dukungan:</strong> ${prg.kebutuhanDukungan}</div>` : ''}
                      </div>
                      <div class="program-card-footer">
                        <div class="program-metric-item">
                          <span class="metric-bullet"></span>
                          <span>${prg.metric || 'Program Aktif ACF'}</span>
                        </div>
                        <div class="program-card-actions">
                          <a href="${prg.proposalUrl ? prg.proposalUrl : `jadi-mitra-program.html?program=${encodeURIComponent(prg.title || '')}&kebutuhan=proposal#formMitraProgram`}" class="btn-unduh-proposal" ${prg.proposalUrl ? `target="_blank" rel="noopener noreferrer" download="${(prg.title || 'proposal-program').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '')}.pdf"` : ''}>
                            <svg viewBox="0 0 24 24" width="15" height="15" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                            Unduh Proposal
                          </a>
                          <a href="${getMitraActionLink(prg)}" class="btn-jadi-mitra-program">
                            ${prg.actionText || 'Jadi Mitra Program'} <span class="arrow-icon">&rarr;</span>
                          </a>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              `).join('')}
            </div>
          </div>
        </section>
      `;
    });

    programContainer.innerHTML = html;

    // Menyesuaikan rasio dan dimensi kotak gambar program secara otomatis
    programContainer.querySelectorAll('.program-card-img').forEach(img => {
      if (img.complete && img.naturalWidth) {
        adjustProgramImgRatio(img);
      } else {
        img.addEventListener('load', () => adjustProgramImgRatio(img));
      }
    });

    // Update banner teks metrik jika ada
    if (bannerDesc) {
      bannerDesc.textContent = `Inisiatif holistik ACF Eduhub yang mencakup ${published.length} program berdampak tinggi untuk ekosistem pendidikan yang tangguh dan merata.`;
    }

    // Bind scroll reveal observer jika ada
    const reveals = programContainer.querySelectorAll('.reveal');
    if ('IntersectionObserver' in window) {
      const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
          if (entry.isIntersecting) {
            entry.target.classList.add('visible');
          }
        });
      }, { threshold: 0.1 });
      reveals.forEach(el => observer.observe(el));
    } else {
      reveals.forEach(el => el.classList.add('visible'));
    }

    // Re-bind in-page links
    bindAnchorLinks();
  }

  
  // Update otomatis jika data diubah dari Portal Admin di tab lain
  window.addEventListener('storage', (e) => {
    if (e.key === 'acf_programs_data') {
      renderDynamicPrograms();
    }
  });

  // Jalankan render program dinamis
  renderDynamicPrograms();

  // Inisialisasi animasi masuk tulisan banner program dari bawah (slide-up)
  initProgramBannerAnimation();

  // Handle deep link hash on page load if valid
  if (window.location.hash && window.location.hash.length > 1) {
    try {
      const target = document.querySelector(window.location.hash);
      if (target) {
        setTimeout(() => {
          smoothScrollTo(target);
        }, 200);
      }
    } catch (err) {}
  }

/**
 * Program Banner Content Entrance Animation (Slide up from bottom)
 * Mengaktifkan efek teks masuk dari bawah dan dapat berulang saat di-scroll kembali ke atas.
 */
function initProgramBannerAnimation() {
  const banner = document.querySelector('.program-header-banner');
  if (!banner) return;

  const animatedElements = banner.querySelectorAll('.section-label, .program-banner-title, .program-banner-desc');
  if (animatedElements.length === 0) return;

  function triggerBannerAnimation() {
    animatedElements.forEach(el => {
      el.style.animation = 'none';
      void el.offsetHeight; // force reflow
      el.style.animation = '';
    });
    banner.classList.add('is-animated');
  }

  // Initial trigger
  triggerBannerAnimation();

  if ('IntersectionObserver' in window) {
    let hasLeft = false;
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          if (hasLeft) {
            triggerBannerAnimation();
          }
        } else {
          hasLeft = true;
          banner.classList.remove('is-animated');
        }
      });
    }, { threshold: 0.15 });

    observer.observe(banner);
  }
}

});
