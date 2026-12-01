/**
 * ACF EDUHUB — Form Kerjasama & Relawan Handler Script
 * Terintegrasi Otomatis ke Google Spreadsheet & WhatsApp
 */

// ==============================================================================
const GOOGLE_SCRIPT_URL = 'https://script.google.com/macros/s/AKfycbxHogNgF83p0j_yoCfs81vGq5quUcry2oyUyJDZvEv_Ce69xq2tCetHze7MS29NKw__oQ/exec';

document.addEventListener('DOMContentLoaded', () => {

  // Helper untuk mengirim data ke Google Sheets
  async function kirimKeGoogleSheets(formDataObj) {
    if (!GOOGLE_SCRIPT_URL || GOOGLE_SCRIPT_URL.includes('CONTOH_GANTI') || GOOGLE_SCRIPT_URL.trim() === '') {
      console.warn('URL Google Apps Script belum dikonfigurasi.');
      return;
    }

    try {
      const urlParams = new URLSearchParams();
      const formData = new FormData();
      for (const key in formDataObj) {
        urlParams.append(key, formDataObj[key]);
        formData.append(key, formDataObj[key]);
      }

      // Kirim via POST & URL query param agar data pasti terbaca oleh Apps Script
      const targetUrl = GOOGLE_SCRIPT_URL + '?' + urlParams.toString();
      await fetch(targetUrl, {
        method: 'POST',
        body: formData,
        mode: 'no-cors'
      });
      console.log('Data berhasil dikirim ke Google Spreadsheet!');
    } catch (err) {
      console.error('Gagal mengirim ke Google Spreadsheet:', err);
    }
  }

  // ----------------------------------------------------------------------------
  // ----------------------------------------------------------------------------
  // Auto-Select Program Berdasarkan URL Query Parameter (?program=... / ?fokus=...)
  // ----------------------------------------------------------------------------
  function escapeHTML(str) {
    if (!str) return '';
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#039;');
  }

  function handlePreselectedProgram() {
    try {
      const urlParams = new URLSearchParams(window.location.search);
      const rawProgram = urlParams.get('program') || urlParams.get('fokus') || urlParams.get('p') || '';
      if (!rawProgram) return;

      const cleanQuery = decodeURIComponent(rawProgram).trim();
      if (!cleanQuery) return;

      const normalize = (s) => String(s || '')
        .toLowerCase()
        .replace(/[\u2013\u2014-]/g, ' ')
        .replace(/[^\w\s]/g, '')
        .replace(/\s+/g, ' ')
        .trim();

      const normQuery = normalize(cleanQuery);
      const checkboxes = Array.from(document.querySelectorAll('input[name="fokusProgram"]'));
      let matchedCheckbox = null;

      // 1. Exact match / normalized exact match
      matchedCheckbox = checkboxes.find(cb => normalize(cb.value) === normQuery);

      // 2. Contains match (either checkbox contains query or query contains checkbox)
      if (!matchedCheckbox) {
        matchedCheckbox = checkboxes.find(cb => {
          const normVal = normalize(cb.value);
          return normVal.includes(normQuery) || normQuery.includes(normVal);
        });
      }

      // 3. Keyword matching jika query panjang
      if (!matchedCheckbox) {
        const keywords = normQuery.split(' ').filter(w => w.length > 3);
        if (keywords.length > 0) {
          matchedCheckbox = checkboxes.find(cb => {
            const normVal = normalize(cb.value);
            return keywords.some(k => normVal.includes(k));
          });
        }
      }

      const grid = document.querySelector('.pill-checkbox-grid');
      let finalTitle = cleanQuery;

      if (matchedCheckbox) {
        matchedCheckbox.checked = true;
        matchedCheckbox.dispatchEvent(new Event('change', { bubbles: true }));
        finalTitle = matchedCheckbox.value;

        const parentItem = matchedCheckbox.closest('.pill-checkbox-item');
        if (parentItem) {
          parentItem.classList.add('program-auto-selected');
        }
      } else if (grid) {
        // Jika program baru/kustom yang dibuat melalui portal admin dan belum ada di checkbox default
        const newLabel = document.createElement('label');
        newLabel.className = 'pill-checkbox-item program-auto-selected';
        newLabel.innerHTML = `
          <input type="checkbox" name="fokusProgram" value="${escapeHTML(cleanQuery)}" checked>
          <span class="pill-checkbox-label">${escapeHTML(cleanQuery)}</span>
        `;
        grid.appendChild(newLabel);
      }

      // Tampilkan banner notifikasi bahwa program telah terpilih otomatis
      if (grid && finalTitle) {
        let alertBanner = document.getElementById('preselectedProgramBanner');
        if (!alertBanner) {
          alertBanner = document.createElement('div');
          alertBanner.id = 'preselectedProgramBanner';
          alertBanner.className = 'program-selected-banner';
          grid.parentNode.insertBefore(alertBanner, grid);
        }
        alertBanner.innerHTML = `
          <span class="banner-badge"><svg viewBox="0 0 24 24" width="13" height="13" fill="none" stroke="currentColor" stroke-width="3" style="display:inline; vertical-align:-1px;"><polyline points="20 6 9 17 4 12"/></svg> Terpilih Otomatis</span>
          <span>Program pilihan Anda: <strong>${escapeHTML(finalTitle)}</strong> telah otomatis tercentang di bawah.</span>
        `;
      }

      // Scroll halus ke formulir agar user langsung fokus pada isian form
      setTimeout(() => {
        const targetElement = document.getElementById('preselectedProgramBanner') || document.querySelector('.pill-checkbox-grid') || document.getElementById('formMitraProgram');
        if (targetElement) {
          targetElement.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
      }, 300);

    } catch (err) {
      console.warn('Gagal memproses pre-selected program:', err);
    }
  }

  handlePreselectedProgram();

  // ----------------------------------------------------------------------------
  // 1. Dynamic Toggle untuk Opsi "Lainnya"
  // ----------------------------------------------------------------------------
  const jenisInstansiSelect = document.getElementById('jenisInstansi');
  const jenisInstansiLainnyaWrapper = document.getElementById('jenisInstansiLainnyaWrapper');
  const jenisInstansiLainnyaInput = document.getElementById('jenisInstansiLainnya');

  if (jenisInstansiSelect && jenisInstansiLainnyaWrapper) {
    jenisInstansiSelect.addEventListener('change', () => {
      const val = jenisInstansiSelect.value;
      if (val === 'Komunitas / Lainnya' || val.toLowerCase().includes('lainnya')) {
        jenisInstansiLainnyaWrapper.style.display = 'block';
        if (jenisInstansiLainnyaInput) {
          jenisInstansiLainnyaInput.required = true;
          jenisInstansiLainnyaInput.focus();
        }
      } else {
        jenisInstansiLainnyaWrapper.style.display = 'none';
        if (jenisInstansiLainnyaInput) {
          jenisInstansiLainnyaInput.required = false;
          jenisInstansiLainnyaInput.value = '';
        }
      }
    });
  }

  // Toggle "Lainnya" Input untuk Bentuk Dukungan Utama
  const jenisKemitraanSelect = document.getElementById('jenisKemitraan');
  const jenisKemitraanLainnyaWrapper = document.getElementById('jenisKemitraanLainnyaWrapper');
  const jenisKemitraanLainnyaInput = document.getElementById('jenisKemitraanLainnya');

  if (jenisKemitraanSelect && jenisKemitraanLainnyaWrapper) {
    jenisKemitraanSelect.addEventListener('change', () => {
      const val = jenisKemitraanSelect.value;
      if (val === 'Lainnya' || val.toLowerCase().includes('lainnya')) {
        jenisKemitraanLainnyaWrapper.style.display = 'block';
        if (jenisKemitraanLainnyaInput) {
          jenisKemitraanLainnyaInput.required = true;
          jenisKemitraanLainnyaInput.focus();
        }
      } else {
        jenisKemitraanLainnyaWrapper.style.display = 'none';
        if (jenisKemitraanLainnyaInput) {
          jenisKemitraanLainnyaInput.required = false;
          jenisKemitraanLainnyaInput.value = '';
        }
      }
    });
  }

  // Toggle "Lainnya" Input untuk Target Waktu Pelaksanaan
  const estimasiWaktuSelect = document.getElementById('estimasiWaktu');
  const estimasiWaktuLainnyaWrapper = document.getElementById('estimasiWaktuLainnyaWrapper');
  const estimasiWaktuLainnyaInput = document.getElementById('estimasiWaktuLainnya');

  if (estimasiWaktuSelect && estimasiWaktuLainnyaWrapper) {
    estimasiWaktuSelect.addEventListener('change', () => {
      const val = estimasiWaktuSelect.value;
      if (val === 'Lainnya' || val.toLowerCase().includes('lainnya')) {
        estimasiWaktuLainnyaWrapper.style.display = 'block';
        if (estimasiWaktuLainnyaInput) {
          estimasiWaktuLainnyaInput.required = true;
          estimasiWaktuLainnyaInput.focus();
        }
      } else {
        estimasiWaktuLainnyaWrapper.style.display = 'none';
        if (estimasiWaktuLainnyaInput) {
          estimasiWaktuLainnyaInput.required = false;
          estimasiWaktuLainnyaInput.value = '';
        }
      }
    });
  }

  const profesiSelect = document.getElementById('profesiRelawan');
  const profesiLainnyaWrapper = document.getElementById('profesiRelawanLainnyaWrapper');
  const profesiLainnyaInput = document.getElementById('profesiRelawanLainnya');

  if (profesiSelect && profesiLainnyaWrapper) {
    profesiSelect.addEventListener('change', () => {
      const val = profesiSelect.value;
      if (val === 'Lainnya' || val.toLowerCase().includes('lainnya')) {
        profesiLainnyaWrapper.style.display = 'block';
        if (profesiLainnyaInput) {
          profesiLainnyaInput.required = true;
          profesiLainnyaInput.focus();
        }
      } else {
        profesiLainnyaWrapper.style.display = 'none';
        if (profesiLainnyaInput) {
          profesiLainnyaInput.required = false;
          profesiLainnyaInput.value = '';
        }
      }
    });
  }

  // Toggle "Lainnya" Input untuk Ketersediaan Waktu Relawan
  const komitmenWaktuSelect = document.getElementById('komitmenWaktu');
  const komitmenWaktuLainnyaWrapper = document.getElementById('komitmenWaktuLainnyaWrapper');
  const komitmenWaktuLainnyaInput = document.getElementById('komitmenWaktuLainnya');

  if (komitmenWaktuSelect && komitmenWaktuLainnyaWrapper) {
    komitmenWaktuSelect.addEventListener('change', () => {
      const val = komitmenWaktuSelect.value;
      if (val === 'Lainnya' || val.toLowerCase().includes('lainnya')) {
        komitmenWaktuLainnyaWrapper.style.display = 'block';
        if (komitmenWaktuLainnyaInput) {
          komitmenWaktuLainnyaInput.required = true;
          komitmenWaktuLainnyaInput.focus();
        }
      } else {
        komitmenWaktuLainnyaWrapper.style.display = 'none';
        if (komitmenWaktuLainnyaInput) {
          komitmenWaktuLainnyaInput.required = false;
          komitmenWaktuLainnyaInput.value = '';
        }
      }
    });
  }

  // ----------------------------------------------------------------------------
  // 2. Handle Form Mitra Program
  // ----------------------------------------------------------------------------
  const formMitra = document.getElementById('formMitraProgram');
  const modalMitra = document.getElementById('modalSuksesMitra');

  if (formMitra) {
    formMitra.addEventListener('submit', async (e) => {
      e.preventDefault();

      const submitBtn = formMitra.querySelector('button[type="submit"]');
      const originalBtnText = submitBtn ? submitBtn.innerHTML : '';
      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = `<span>Menyimpan data...</span>`;
      }

      // Collect data
      const namaInstansi = document.getElementById('namaInstansi')?.value.trim() || '';
      let jenisInstansi = document.getElementById('jenisInstansi')?.value || '';
      const jenisInstansiLainnya = document.getElementById('jenisInstansiLainnya')?.value.trim() || '';
      if ((jenisInstansi === 'Komunitas / Lainnya' || jenisInstansi.toLowerCase().includes('lainnya')) && jenisInstansiLainnya) {
        jenisInstansi = `Lainnya (${jenisInstansiLainnya})`;
      }

      const kotaInstansi = document.getElementById('kotaInstansi')?.value.trim() || '';
      const namaPIC = document.getElementById('namaPIC')?.value.trim() || '';
      const jabatanPIC = document.getElementById('jabatanPIC')?.value.trim() || '';
      const emailPIC = document.getElementById('emailPIC')?.value.trim() || '';
      const noWA = document.getElementById('noWA')?.value.trim() || '';
      let jenisKemitraan = document.getElementById('jenisKemitraan')?.value || '';
      const jenisKemitraanLainnya = document.getElementById('jenisKemitraanLainnya')?.value.trim() || '';
      if ((jenisKemitraan === 'Lainnya' || jenisKemitraan.toLowerCase().includes('lainnya')) && jenisKemitraanLainnya) {
        jenisKemitraan = `Lainnya (${jenisKemitraanLainnya})`;
      }
      let estimasiWaktu = document.getElementById('estimasiWaktu')?.value || '';
      const estimasiWaktuLainnya = document.getElementById('estimasiWaktuLainnya')?.value.trim() || '';
      if ((estimasiWaktu === 'Lainnya' || estimasiWaktu.toLowerCase().includes('lainnya')) && estimasiWaktuLainnya) {
        estimasiWaktu = `Lainnya (${estimasiWaktuLainnya})`;
      }
      const pesan = document.getElementById('pesanKemitraan')?.value.trim() || '';

      // Selected programs
      const selectedPrograms = [];
      document.querySelectorAll('input[name="fokusProgram"]:checked').forEach(cb => {
        selectedPrograms.push(cb.value);
      });

      // Data payload untuk Spreadsheet
      const payloadMitra = {
        formType: 'Mitra Program',
        namaInstansi,
        jenisInstansi,
        kotaInstansi,
        namaPIC,
        jabatanPIC,
        emailPIC,
        noWA,
        fokusProgram: selectedPrograms.join(', ') || '-',
        jenisKemitraan,
        estimasiWaktu,
        pesan: pesan || '-'
      };

      // Simpan ke database MySQL Backend & Google Sheets secara bersamaan
      const dbPromise = (window.ACF_API && window.ACF_API.mitra)
        ? window.ACF_API.mitra.create({
            namaInstansi,
            jenisInstansi: jenisInstansi || '-',
            kotaInstansi: kotaInstansi || '-',
            namaPIC,
            jabatanPIC: jabatanPIC || '-',
            email: emailPIC || '-',
            noWA,
            fokusProgram: selectedPrograms.join(', ') || '-',
            jenisKemitraan: jenisKemitraan || '-',
            estimasiWaktu: estimasiWaktu || '-',
            pesan: pesan || '-'
          })
        : Promise.resolve(null);

      const sheetsPromise = kirimKeGoogleSheets(payloadMitra);

      const results = await Promise.allSettled([dbPromise, sheetsPromise]);
      if (results[0].status === 'rejected') {
        console.warn('Gagal menyimpan data mitra ke database admin:', results[0].reason);
      }

      // Tanggal Submit Real-time
      const tanggalSubmit = new Intl.DateTimeFormat('id-ID', {
        day: '2-digit',
        month: 'long',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      }).format(new Date()).replace(/\./g, ':') + ' WIB';

      // Construct WhatsApp message URL
      const waBtn = document.getElementById('modalWaBtnMitra');
      if (waBtn) {
        const programMitraText = selectedPrograms.length > 0 ? selectedPrograms.join(', ') : (jenisKemitraan || 'Mitra Program');
        const text = encodeURIComponent(
          `Halo Tim Kemitraan ACF Eduhub,\n\n` +
          `Saya telah mengirimkan formulir kemitraan di website:\n` +
          `• *Tanggal Submit*: ${tanggalSubmit}\n` +
          `• *Atas Nama*: ${namaPIC} (${namaInstansi})\n` +
          `• *Sebagai Mitra Program*: ${programMitraText}\n\n` +
          `Mohon konfirmasi dan informasi langkah selanjutnya. Terima kasih!`
        );
        waBtn.href = `https://wa.me/6285179797661?text=${text}`;
      }

      // Reset button & Show Modal
      if (submitBtn) {
        submitBtn.disabled = false;
        submitBtn.innerHTML = originalBtnText;
      }

      if (modalMitra) {
        modalMitra.classList.add('active');
      }

      formMitra.reset();
      if (jenisInstansiLainnyaWrapper) {
        jenisInstansiLainnyaWrapper.style.display = 'none';
      }
      if (jenisKemitraanLainnyaWrapper) {
        jenisKemitraanLainnyaWrapper.style.display = 'none';
      }
      if (estimasiWaktuLainnyaWrapper) {
        estimasiWaktuLainnyaWrapper.style.display = 'none';
      }
    });
  }

  // ----------------------------------------------------------------------------
  // 3. Handle Form Relawan (Sahabat Eduhub)
  // ----------------------------------------------------------------------------
  const formRelawan = document.getElementById('formRelawanEduhub');
  const modalRelawan = document.getElementById('modalSuksesRelawan');

  if (formRelawan) {
    formRelawan.addEventListener('submit', async (e) => {
      e.preventDefault();

      const submitBtn = formRelawan.querySelector('button[type="submit"]');
      const originalBtnText = submitBtn ? submitBtn.innerHTML : '';
      if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = `<span>Menyimpan pendaftaran...</span>`;
      }

      // Collect data
      const namaLengkap = document.getElementById('namaRelawan')?.value.trim() || '';
      const email = document.getElementById('emailRelawan')?.value.trim() || '';
      const noWA = document.getElementById('noWARelawan')?.value.trim() || '';
      const domisili = document.getElementById('domisiliRelawan')?.value.trim() || '';
      let profesi = document.getElementById('profesiRelawan')?.value || '';
      const profesiLainnya = document.getElementById('profesiRelawanLainnya')?.value.trim() || '';
      if ((profesi === 'Lainnya' || profesi.toLowerCase().includes('lainnya')) && profesiLainnya) {
        profesi = `Lainnya (${profesiLainnya})`;
      }

      let komitmenWaktu = document.getElementById('komitmenWaktu')?.value || '';
      const komitmenWaktuLainnya = document.getElementById('komitmenWaktuLainnya')?.value.trim() || '';
      if ((komitmenWaktu === 'Lainnya' || komitmenWaktu.toLowerCase().includes('lainnya')) && komitmenWaktuLainnya) {
        komitmenWaktu = `Lainnya (${komitmenWaktuLainnya})`;
      }
      const keahlianUtama = document.getElementById('keahlianUtama')?.value.trim() || '';
      const motivasi = document.getElementById('motivasiRelawan')?.value.trim() || '';

      // Selected roles
      const selectedRoles = [];
      document.querySelectorAll('input[name="peranRelawan"]:checked').forEach(cb => {
        selectedRoles.push(cb.value);
      });

      // Data payload untuk Spreadsheet
      const payloadRelawan = {
        formType: 'Relawan',
        namaRelawan: namaLengkap,
        namaLengkap,
        email,
        emailRelawan: email,
        noWA,
        noWARelawan: noWA,
        domisili,
        domisiliRelawan: domisili,
        profesi,
        profesiRelawan: profesi,
        peranRelawan: selectedRoles.join(', ') || '-',
        komitmenWaktu,
        keahlianUtama: keahlianUtama || '-',
        motivasi: motivasi || '-'
      };

      // Simpan ke database MySQL Backend & Google Sheets secara bersamaan
      const dbPromise = (window.ACF_API && window.ACF_API.relawan)
        ? window.ACF_API.relawan.create({
            namaLengkap,
            domisili: domisili || '-',
            profesi: profesi || '-',
            email,
            noWA,
            peranRelawan: selectedRoles.join(', ') || '-',
            komitmenWaktu: komitmenWaktu || '-',
            keahlianUtama: keahlianUtama || '-',
            motivasi: motivasi || '-'
          })
        : Promise.resolve(null);

      const sheetsPromise = kirimKeGoogleSheets(payloadRelawan);

      const results = await Promise.allSettled([dbPromise, sheetsPromise]);
      if (results[0].status === 'rejected') {
        console.warn('Gagal menyimpan data relawan ke database admin:', results[0].reason);
      }

      // Tanggal Submit Real-time
      const tanggalSubmit = new Intl.DateTimeFormat('id-ID', {
        day: '2-digit',
        month: 'long',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      }).format(new Date()).replace(/\./g, ':') + ' WIB';

      // Construct WhatsApp message URL
      const waBtn = document.getElementById('modalWaBtnRelawan');
      if (waBtn) {
        const peranRelawanText = selectedRoles.length > 0 ? selectedRoles.join(', ') : 'Sahabat Eduhub';
        const text = encodeURIComponent(
          `Halo Tim Sahabat Eduhub (ACF Eduhub),\n\n` +
          `Saya telah mengirimkan formulir pendaftaran relawan di website:\n` +
          `• *Tanggal Submit*: ${tanggalSubmit}\n` +
          `• *Atas Nama*: ${namaLengkap}\n` +
          `• *Sebagai Relawan*: ${peranRelawanText}\n\n` +
          `Mohon konfirmasi dan informasi langkah selanjutnya. Terima kasih!`
        );
        waBtn.href = `https://wa.me/6285179797661?text=${text}`;
      }

      // Reset button & Show Modal
      if (submitBtn) {
        submitBtn.disabled = false;
        submitBtn.innerHTML = originalBtnText;
      }

      if (modalRelawan) {
        modalRelawan.classList.add('active');
      }

      formRelawan.reset();
      if (profesiLainnyaWrapper) {
        profesiLainnyaWrapper.style.display = 'none';
      }
      if (komitmenWaktuLainnyaWrapper) {
        komitmenWaktuLainnyaWrapper.style.display = 'none';
      }
    });
  }

  // ----------------------------------------------------------------------------
  // 4. Modal Close Helper
  // ----------------------------------------------------------------------------
  window.closeModal = (modalId) => {
    const modal = document.getElementById(modalId);
    if (modal) {
      modal.classList.remove('active');
    }
  };

  // Close modal when clicking outside
  document.querySelectorAll('.success-modal-overlay').forEach(overlay => {
    overlay.addEventListener('click', (e) => {
      if (e.target === overlay) {
        overlay.classList.remove('active');
      }
    });
  });
});

