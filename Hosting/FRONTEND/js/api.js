/**
 * ACF EDUHUB — CENTRALIZED REST API CLIENT
 * Connects Frontend directly to MySQL Backend API with offline fallback
 */

(function (window) {
  'use strict';

  // Base API URL Resolver
  function resolveApiBaseUrl() {
    // 1. Check if user or environment defined custom API URL
    if (window.ACF_CUSTOM_API_URL) {
      return window.ACF_CUSTOM_API_URL.replace(/\/+$/, '');
    }

    const loc = window.location;
    const pathname = loc.pathname || '';

    // Jika dibuka lewat Live Server (port 5500, 5501, 3000, 5173, dsb) atau file://
    if ((loc.port && loc.port !== '80' && loc.port !== '443') || loc.protocol === 'file:') {
      const devHost = (loc.hostname === '127.0.0.1') ? '127.0.0.1' : 'localhost';
      return `http://${devHost}/Intership-ACF/BACKEND/api`;
    }

    // Jika URL memuat /FRONTEND/ (akurat di root domain, subfolder /acf, maupun localhost)
    if (pathname.includes('/FRONTEND/')) {
      const appBase = pathname.split('/FRONTEND/')[0].replace(/\/+$/, '');
      return `${loc.origin}${appBase}/BACKEND/api`;
    }

    // Jika berjalan di Laragon virtual host (*.test atau *.local)
    if (loc.hostname.endsWith('.test') || loc.hostname.endsWith('.local')) {
      return `${loc.origin}/BACKEND/api`;
    }

    // Jika berjalan di localhost port 80 / standard (XAMPP / Laragon)
    if (loc.hostname === 'localhost' || loc.hostname === '127.0.0.1') {
      const match = pathname.match(/^(.*?\/(?:Intership-ACF|intership-acf|acf))(?:\/|$)/i);
      if (match) {
        return `${loc.origin}${match[1]}/BACKEND/api`;
      }
      return `${loc.origin}/Intership-ACF/BACKEND/api`;
    }

    // Default production fallback
    return `${loc.origin}/BACKEND/api`;
  }

  const BASE_URL = resolveApiBaseUrl();

  /**
   * Generic Fetch Wrapper with JSON handling
   */
  async function apiFetch(endpoint, options = {}) {
    const url = `${BASE_URL}/${endpoint}`;
    const defaultHeaders = {
      'Accept': 'application/json'
    };

    if (!(options.body instanceof FormData)) {
      defaultHeaders['Content-Type'] = 'application/json';
    }

    const csrfToken = sessionStorage.getItem('acf_csrf_token') || localStorage.getItem('acf_csrf_token') || '';
    const sessionToken = sessionStorage.getItem('acf_session_token') || '';
    if (sessionToken) {
      defaultHeaders['Authorization'] = `Bearer ${sessionToken}`;
    }
    const methodUpper = (options.method || 'GET').toUpperCase();
    if (csrfToken && ['POST', 'PUT', 'PATCH', 'DELETE'].includes(methodUpper)) {
      defaultHeaders['X-CSRF-Token'] = csrfToken;
    }

    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10000);

    const config = {
      credentials: 'include',
      signal: options.signal || controller.signal,
      ...options,
      headers: {
        ...defaultHeaders,
        ...(options.headers || {})
      }
    };

    try {
      const response = await fetch(url, config);
      clearTimeout(timeoutId);
      const text = await response.text();
      let data;
      try {
        data = text ? JSON.parse(text) : {};
      } catch (jsonErr) {
        throw new Error(text ? `Respon server tidak valid: ${text.substring(0, 120)}` : `Respon server kosong (HTTP ${response.status})`);
      }
      if (!response.ok) {
        throw new Error(data.message || `HTTP Error ${response.status}`);
      }
      return data;
    } catch (err) {
      clearTimeout(timeoutId);
      console.warn(`[ACF API Warning] Endpoint '${endpoint}' error:`, err.message);
      throw err;
    }
  }

  // ACF API Client Object
  const ACF_API = {
    BASE_URL,

    // ==========================================
    // 1. AUTHENTICATION
    // ==========================================
    auth: {
      async login(username, password) {
        const res = await apiFetch('auth.php?action=login', {
          method: 'POST',
          body: JSON.stringify({ username, password })
        });
        if (res.success && res.data) {
          if (res.data.csrf_token) {
            sessionStorage.setItem('acf_csrf_token', res.data.csrf_token);
            localStorage.setItem('acf_csrf_token', res.data.csrf_token);
          }
          if (res.data.session_token) {
            sessionStorage.setItem('acf_session_token', res.data.session_token);
          }
          localStorage.setItem('acf_admin_auth', JSON.stringify(res.data));
        }
        return res;
      },

      async check() {
        try {
          const res = await apiFetch('auth.php?action=check', { method: 'GET' });
          if (res.success && res.data && res.data.authenticated) {
            if (res.data.csrf_token) {
              sessionStorage.setItem('acf_csrf_token', res.data.csrf_token);
              localStorage.setItem('acf_csrf_token', res.data.csrf_token);
            }
            if (res.data.session_token) {
              sessionStorage.setItem('acf_session_token', res.data.session_token);
            }
            localStorage.setItem('acf_admin_auth', JSON.stringify(res.data));
          } else {
            sessionStorage.removeItem('acf_csrf_token');
            sessionStorage.removeItem('acf_session_token');
            localStorage.removeItem('acf_csrf_token');
            localStorage.removeItem('acf_admin_auth');
          }
          return res;
        } catch (err) {
          return {
            success: false,
            data: { authenticated: false }
          };
        }
      },

      async logout() {
        try {
          await apiFetch('auth.php?action=logout', { method: 'POST' });
        } catch (err) {
          console.log('Logout API warning:', err.message);
        } finally {
          sessionStorage.removeItem('acf_csrf_token');
          sessionStorage.removeItem('acf_session_token');
          localStorage.removeItem('acf_csrf_token');
          localStorage.removeItem('acf_admin_auth');
        }
        return { success: true, message: 'Logout berhasil' };
      },

      async listCollaborators() {
        return apiFetch('auth.php?action=collaborators', { method: 'GET' });
      },

      async createCollaborator(payload) {
        return apiFetch('auth.php?action=create_collaborator', {
          method: 'POST',
          body: JSON.stringify(payload)
        });
      },

      async updateCollaborator(payload) {
        return apiFetch('auth.php?action=update_collaborator', {
          method: 'POST',
          body: JSON.stringify(payload)
        });
      },

      async deleteCollaborator(id) {
        return apiFetch('auth.php?action=delete_collaborator', {
          method: 'POST',
          body: JSON.stringify({ id })
        });
      }
    },

    // ==========================================
    // 2. CATEGORIES
    // ==========================================
    categories: {
      async getAll() {
        try {
          const res = await apiFetch('categories.php', { method: 'GET' });
          if (res.success && Array.isArray(res.data)) {
            return res.data;
          }
          return [];
        } catch (err) {
          console.error('Gagal mengambil kategori:', err);
          return [];
        }
      },

      async create(label, slug) {
        const res = await apiFetch('categories.php', {
          method: 'POST',
          body: JSON.stringify({ label, slug })
        });
        return res.data;
      },

      async delete(slug) {
        const res = await apiFetch(`categories.php?slug=${encodeURIComponent(slug)}`, {
          method: 'DELETE'
        });
        return res;
      }
    },

    // ==========================================
    // 3. ARTICLES (KABAR)
    // ==========================================
    articles: {
      async getAll(params = {}) {
        const q = new URLSearchParams();
        if (params.status) q.append('status', params.status);
        if (params.category) q.append('category', params.category);
        if (params.search) q.append('search', params.search);
        if (params.limit) q.append('limit', params.limit);
        if (params.offset) q.append('offset', params.offset);

        const qs = q.toString() ? `?${q.toString()}` : '';
        try {
          const res = await apiFetch(`articles.php${qs}`, { method: 'GET' });
          if (res.success && Array.isArray(res.data)) {
            return res.data;
          }
          return [];
        } catch (err) {
          console.error('Gagal mengambil artikel dari server:', err);
          return [];
        }
      },

      async getById(id) {
        const res = await apiFetch(`articles.php?id=${encodeURIComponent(id)}`, { method: 'GET' });
        return res.data;
      },

      async create(articleData) {
        const res = await apiFetch('articles.php', {
          method: 'POST',
          body: JSON.stringify(articleData)
        });
        return res.data;
      },

      async update(id, articleData) {
        const res = await apiFetch(`articles.php?id=${encodeURIComponent(id)}`, {
          method: 'PUT',
          body: JSON.stringify({ id, ...articleData })
        });
        return res.data;
      },

      async delete(id) {
        const res = await apiFetch(`articles.php?id=${encodeURIComponent(id)}`, {
          method: 'DELETE'
        });
        return res;
      },

      async uploadImage(file) {
        const formData = new FormData();
        formData.append('image', file);
        const res = await apiFetch('upload.php', {
          method: 'POST',
          body: formData
        });
        return res.data;
      }
    },

    // ==========================================
    // 4. MITRA (PARTNERSHIPS)
    // ==========================================
    mitra: {
      async getAll(params = {}) {
        const q = new URLSearchParams();
        if (params.status) q.append('status', params.status);
        if (params.search) q.append('search', params.search);

        const qs = q.toString() ? `?${q.toString()}` : '';
        try {
          const res = await apiFetch(`mitra.php${qs}`, { method: 'GET' });
          if (res.success && Array.isArray(res.data)) {
            return res.data;
          }
          return [];
        } catch (err) {
          console.error('Gagal mengambil data kemitraan dari server:', err);
          return [];
        }
      },

      async create(mitraData) {
        const res = await apiFetch('mitra.php', {
          method: 'POST',
          body: JSON.stringify(mitraData)
        });
        return res.data;
      },

      async updateStatus(id, status, catatanAdmin = '') {
        const res = await apiFetch(`mitra.php?id=${encodeURIComponent(id)}`, {
          method: 'PATCH',
          body: JSON.stringify({ id, status, catatanAdmin })
        });
        return res;
      },

      async delete(id) {
        const res = await apiFetch(`mitra.php?id=${encodeURIComponent(id)}`, {
          method: 'DELETE',
          body: JSON.stringify({ id })
        });
        return res;
      }
    },

    // ==========================================
    // 5. RELAWAN (SAHABAT EDUHUB)
    // ==========================================
    relawan: {
      async getAll(params = {}) {
        const q = new URLSearchParams();
        if (params.status) q.append('status', params.status);
        if (params.search) q.append('search', params.search);

        const qs = q.toString() ? `?${q.toString()}` : '';
        try {
          const res = await apiFetch(`relawan.php${qs}`, { method: 'GET' });
          if (res.success && Array.isArray(res.data)) {
            return res.data;
          }
          return [];
        } catch (err) {
          console.error('Gagal mengambil data relawan dari server:', err);
          return [];
        }
      },

      async create(relawanData) {
        const res = await apiFetch('relawan.php', {
          method: 'POST',
          body: JSON.stringify(relawanData)
        });
        return res.data;
      },

      async updateStatus(id, status, catatanAdmin = '') {
        const res = await apiFetch(`relawan.php?id=${encodeURIComponent(id)}`, {
          method: 'PATCH',
          body: JSON.stringify({ id, status, catatanAdmin })
        });
        return res;
      },

      async delete(id) {
        const res = await apiFetch(`relawan.php?id=${encodeURIComponent(id)}`, {
          method: 'DELETE',
          body: JSON.stringify({ id })
        });
        return res;
      }
    },

    // ==========================================
    // 6. DONATION PRAYERS
    // ==========================================
    prayers: {
      async getAll(limit = 20) {
        try {
          const res = await apiFetch(`prayers.php?limit=${limit}`, { method: 'GET' });
          return res.success ? res.data : [];
        } catch (err) {
          return [];
        }
      },

      async create(prayerData) {
        try {
          const res = await apiFetch('prayers.php', {
            method: 'POST',
            body: JSON.stringify(prayerData)
          });
          return res.data;
        } catch (err) {
          return {
            id: Date.now(),
            name: prayerData.isAnonymous ? 'Hamba Allah' : (prayerData.name || 'Hamba Allah'),
            prayerText: prayerData.prayerText,
            timeDisplay: 'Baru saja'
          };
        }
      }
    },

    // ==========================================
    // 7. STATS & METRICS
    // ==========================================
    stats: {
      async get() {
        try {
          const res = await apiFetch('stats.php', { method: 'GET' });
          return res.data;
        } catch (err) {
          return {
            mitra: { total: 0, pending: 0 },
            relawan: { total: 0, pending: 0 },
            forms: { total: 0, pending: 0 },
            articles: { total: 0, published: 0 }
          };
        }
      }
    },

    // ==========================================
    // 8. FLIPBOOKS (Dokumen 3D Flipbook)
    // ==========================================
    flipbooks: {
      async getAll(params = {}) {
        try {
          const query = new URLSearchParams(params).toString();
          const res = await apiFetch(`flipbooks.php${query ? '?' + query : ''}`, { method: 'GET' });
          return res.data?.items || [];
        } catch (err) {
          console.warn('Gagal memuat flipbook dari API, fallback ke default:', err);
          return [
            {
              id: 1,
              judul: 'Profil Lembaga ACF Eduhub',
              deskripsi: 'Dokumen Resmi Profil & Portofolio Dampak Yayasan',
              file_url: '../assets/tentang/Profil Lembaga - ACF Eduhub.pdf',
              file_name: 'Profil Lembaga - ACF Eduhub.pdf',
              file_size: 35036553,
              total_pages: 31,
              target_halaman: 'kisah-kami.html',
              posisi: 'bawah_deskripsi_sejarah',
              button_label: 'Profil Lembaga ACF Eduhub',
              status: 'Aktif'
            }
          ];
        }
      },

      async getByPage(pageName) {
        try {
          const res = await apiFetch(`flipbooks.php?page=${encodeURIComponent(pageName)}`, { method: 'GET' });
          return res.data;
        } catch (err) {
          return null;
        }
      },

      async getById(id) {
        const res = await apiFetch(`flipbooks.php?id=${id}`, { method: 'GET' });
        return res.data;
      },

      async upload(formData) {
        const res = await apiFetch('flipbooks.php', {
          method: 'POST',
          body: formData
        });
        return res;
      },

      async create(data) {
        const res = await apiFetch('flipbooks.php', {
          method: 'POST',
          body: JSON.stringify(data)
        });
        return res;
      },

      async update(id, data) {
        let updateId = id;
        let updateData = data;
        if (typeof id === 'object' && id !== null) {
          updateId = id.id;
          updateData = { ...id };
        } else if (typeof data === 'object' && data !== null) {
          updateData = { id: updateId, ...data };
        } else {
          updateData = { id: updateId };
        }
        const res = await apiFetch(`flipbooks.php?id=${updateId}`, {
          method: 'PUT',
          body: JSON.stringify(updateData)
        });
        return res;
      },

      async delete(id) {
        const res = await apiFetch(`flipbooks.php?id=${id}`, {
          method: 'DELETE',
          body: JSON.stringify({ id })
        });
        return res;
      }
    }
  };

  // Attach to global window object
  window.ACF_API = ACF_API;

})(typeof window !== 'undefined' ? window : this);
