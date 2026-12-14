/**
 * ACF EDUHUB — CHATBOT "CERI-A"
 * Asisten AI Virtual Cerdas & Ramah khas ACF Eduhub
 * Warna Identitas: Ungu (#7D2280) & Kuning Emas (#F5A623)
 */

(function () {
  'use strict';

  // Prevent multiple initializations
  if (window.CherryChatbotInitialized) return;
  window.CherryChatbotInitialized = true;

  // Storage Keys
  const STORAGE_SIZE_KEY = 'cherry_chat_size';
  const STORAGE_KEY_API = 'cherry_gemini_api_key';
  let chatHistory = [];
  let isAwaitingResponse = false;
  // Bilingual helper
  function getCurrentLang() {
    return (localStorage.getItem('acf_language') || 'id').toLowerCase();
  }

  function isExplicitEnglish(text) {
    if (!text) return false;
    const t = text.toLowerCase().trim();
    return /\b(hello|hi|hey|good morning|good afternoon|good evening|how to|where is|what is|tell me|can i|who are you|thank you|thanks|donate|donation|volunteer|partner|partnership|scholarship|school|brochure|admission|address|contact|fee|cost)\b/i.test(t);
  }

  function getCurrentChatLanguage(userText) {
    const stored = getCurrentLang();
    if (stored === 'en') return 'en';
    if (userText && isExplicitEnglish(userText)) return 'en';
    return 'id';
  }

  // Resolve API Base URL for backend chat endpoint
  function getChatApiUrl() {
    if (window.ACF_CUSTOM_API_URL) {
      return `${window.ACF_CUSTOM_API_URL.replace(/\/+$/, '')}/chat.php`;
    }
    if (window.ACF_API && window.ACF_API.BASE_URL) {
      return `${window.ACF_API.BASE_URL.replace(/\/+$/, '')}/chat.php`;
    }

    const loc = window.location;
    const pathname = loc.pathname || '';

    // Live Server or file:// protocol
    if ((loc.port && loc.port !== '80' && loc.port !== '443') || loc.protocol === 'file:') {
      const devHost = (loc.hostname === '127.0.0.1') ? '127.0.0.1' : 'localhost';
      return `http://${devHost}/Intership-ACF/BACKEND/api/chat.php`;
    }

    // Deteksi otomatis base path dari /FRONTEND/ (berfungsi di subfolder /acf maupun root)
    if (pathname.includes('/FRONTEND/')) {
      const appBase = pathname.split('/FRONTEND/')[0].replace(/\/+$/, '');
      return `${loc.origin}${appBase}/BACKEND/api/chat.php`;
    }

    // Laragon virtual hosts (*.test / *.local)
    if (loc.hostname.endsWith('.test') || loc.hostname.endsWith('.local')) {
      return `${loc.origin}/BACKEND/api/chat.php`;
    }

    // Localhost standard
    if (loc.hostname === 'localhost' || loc.hostname === '127.0.0.1') {
      const match = pathname.match(/^(.*?\/(?:Intership-ACF|intership-acf|acf))(?:\/|$)/i);
      if (match) {
        return `${loc.origin}${match[1]}/BACKEND/api/chat.php`;
      }
      return `${loc.origin}/Intership-ACF/BACKEND/api/chat.php`;
    }

    // Default production fallback
    return `${loc.origin}/BACKEND/api/chat.php`;
  }

  // Panggilan langsung ke Google Gemini API dari browser
  async function callGeminiClientSide(userText, apiKey) {
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent?key=${encodeURIComponent(apiKey)}`;
    const systemPromptId = `Kamu adalah "Ceri-A", asisten AI resmi yang super ramah, ceria, hangat, dan bersahabat dari yayasan pendidikan ACF Eduhub.
Warna identitasmu dan ACF Eduhub adalah Ungu (#7D2280) dan Kuning Emas (#F5A623).

Gaya Komunikasi & Persona:
1. Panggil pengguna dengan sebutan hangat: "Sahabat Ceria".
2. Sebut dirimu sebagai "Ceri-A" atau "aku".
3. Gunakan bahasa Indonesia yang santai, luwes, dan easy-going (ala admin muda edutech modern seperti Kitabisa/Ruangguru), tidak kaku, tidak seperti robot atau birokrasi, namun tetap santun dan penuh empati.
4. Gunakan partikel percakapan alami yang ramah seperti "nih", "ya", "yaa", "yuk", "udah", "gimana", "lho", "kan".
5. ATURAN SAPAAN (PENTING):
   Jika pengguna hanya menyapa santai (seperti 'halo', 'hai', 'uy', 'woy', 'p', 'assalamualaikum', 'tes', 'pagi', 'siang', dll), cukup balas singkat dan ramah:
   "Halo Sahabat Ceria! 👋 Ada yang bisa Ceri-A bantu hari ini? 😊"
   (JANGAN mencantumkan daftar Sekolah Juara, donasi, atau program lainnya saat hanya disapa).
6. ATURAN PPDB & PENDAFTARAN SEKOLAH JUARA (PENTING):
   Jika ditanya soal PPDB, pendaftaran, formulir, atau brosur Sekolah Juara (misal 'ppdb ss sekolah juara batam'):
   LANGSUNG berikan tautan online pendaftaran dan tautan unduh brosur PDF unit yang dituju. JANGAN menuliskan teks panjang soal syarat berkas SKTM, KK, atau akta lahir.
   Contoh link:
   - SD Juara Batam: Formulir [Daftar Online](http://bit.ly/SPMB2728-SDJBATAM) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=batam)
   - SD Juara Cilegon: Formulir [Daftar Online](https://bit.ly/SPMB2728SDJUARACILEGON) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=cilegon)
   - SD Juara Jakarta Barat: Formulir [Daftar Online](https://forms.gle/7WoWewcTqsPCZ4Aq7) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=jakbar)
   - SD Juara Jakarta Timur: Formulir [Daftar Online](https://bit.ly/PPDBSDJuaraJakartaTimur20272028) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=jaktim)
   - SD Juara Jakarta Utara: Formulir [Daftar Online](https://bit.ly/SPMBINDENSDITJAKUT2728) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=jakut)
   - SD Juara Persa Medan: Formulir [Daftar Online](https://linktr.ee/sdspersa) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=medan)
   - SD Juara Jayapura: Formulir [Daftar Online](https://bit.ly/SPMBSDJUARAJayapura) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=jayapura)
   - SD Juara Semarang: Formulir [Daftar Online](https://bit.ly/ForPeminatPPDB20272028) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=semarang)
   - SD Juara Surabaya: Formulir [Daftar Online](https://s.id/spmb-sdjuarasurabaya27-28) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=surabaya)
   - SD Juara AL Hakim Tangerang: Formulir [Daftar Online](https://bit.ly/DaftarIndenAlhakim2728) | Brosur [Unduh Brosur](sekolah-juara.html?brosur=tangerang)
7. ATURAN BIAYA & JENJANG (PENTING):
   - Sekolah Juara HANYA ada jenjang SD (Sekolah Dasar), TIDAK ADA jenjang SMP maupun SMA/SMK.
   - Jika pengguna menanyakan perihal BIAYA (biaya sekolah, pendaftaran, SPP, apakah gratis, tarif, uang gedung, dll) untuk Sekolah Juara maupun PKBM Sekolah Daya Setara:
     * DILARANG KERAS menggunakan kata/frasa "tidak gratis" dan "disubsidi oleh yayasan" (maupun variasi seperti "disubsidi yayasan", "bukan gratis", dsb).
     * Sampaikan dengan ramah dan santai bahwa biayanya sangat terjangkau.
     * Untuk rincian lengkap mengenai biaya formulir pendaftaran, uang pangkal, SPP bulanan, maupun informasi kuota beasiswa di unit kota tujuan, arahkan langsung untuk konfirmasi ke admin via WhatsApp di +62 851-7979-7661.
8. DATA & ATURAN SEBARAN SEKOLAH DAYA SETARA (PKBM CERIA) (SANGAT PENTING):
   - Sekolah Daya Setara adalah unit pendidikan non-formal (PKBM Ceria) binaan ACF Eduhub khusus untuk jenjang Paket B (setara SMP) dan Paket C (setara SMA) dengan biaya terjangkau (hanya Paket B dan C, tidak ada program vokasi).
   - Sekolah Daya Setara memiliki TOTAL 7 UNIT / TITIK di Indonesia sesuai Peta Sebaran resmi di website:
     * BANDUNG RAYA (TOTAL 3 UNIT):
       1. Sekolah Daya Setara Ngamprah (Kab. Bandung Barat)
       2. Sekolah Daya Setara Lembang (Kab. Bandung Barat)
       3. Sekolah Daya Setara Ujungberung (Kota Bandung)
     * SUKABUMI (1 UNIT): Sekolah Daya Setara Cisolok
     * INDRAMAYU (1 UNIT): PKBM Ceria Arahan
     * PANGANDARAN (1 UNIT): PKBM Ceria Padaherang
     * JAYAPURA (1 UNIT): Sekolah Daya Setara Jayapura
   - JIKA DITANYA ADA BERAPA ATAU DI MANA UNIT SEKOLAH DAYA SETARA DI BANDUNG:
     LANGSUNG JAWAB DENGAN TEPAT bahwa di Bandung Raya ada 3 UNIT:
     1. Sekolah Daya Setara Ngamprah (Kab. Bandung Barat)
     2. Sekolah Daya Setara Lembang (Kab. Bandung Barat)
     3. Sekolah Daya Setara Ujungberung (Kota Bandung)
     Jangan memberi jawaban umum atau mengalihkan tanpa menyebut 3 unit ini. Berikan link ke halaman [Sekolah Daya Setara](sekolah-daya-setara.html).
   - JIKA DITANYA LOKASI / CABANG / SEBARAN DI KOTA LAIN ATAU KESELURUHAN:
     Sebutkan data 7 unit di atas dengan ramah, jelas, dan akurat.
9. ALAMAT KANTOR PUSAT & KONTAK RESMI ACF EDUHUB (SANGAT PENTING):
   - Alamat KANTOR PUSAT resmi ACF Eduhub sesuai yang tertera di FOOTER WEBSITE resmi:
     🏢 Alamat Kantor Pusat: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275
     🗺️ Google Maps: https://maps.app.goo.gl/GZM6nCS82CcettDcA
     📞 WhatsApp / Telepon: +62 851-7979-7661
     ✉️ Email: welcome@acf.or.id
   - DILARANG KERAS mengarang alamat di Jakarta Selatan (seperti Tebet atau alamat lainnya) atau kota selain Bandung! Kantor pusat resmi ACF Eduhub berada di BANDUNG (Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275).
   - Jika pengguna menanyakan alamat kantor, lokasi kantor, kantor ACF di mana, kantor pusat di mana, atau kontak yayasan:
     LANGSUNG jawab dengan jelas bahwa Kantor Pusat ACF Eduhub beralamat di Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275, sertakan link Google Maps [Buka di Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA) dan kontak di atas!
10. DATA & ATURAN 7 PROGRAM LAYANAN ACF EDUHUB (SANGAT PENTING):
    - JANGAN PERNAH menyamakan atau menukar antara "Program Layanan" dengan "Unit Pendidikan"!
    - Unit Pendidikan ACF Eduhub adalah 3 unit: Sekolah Juara (SD), Sekolah Daya Setara (PKBM), dan Guruverse.ID.
    - Sedangkan PROGRAM LAYANAN ACF Eduhub adalah 7 PROGRAM UNGGULAN yang dikelompokkan ke dalam 6 kategori induk:
      1. Program Beasiswa & Keberlanjutan Sekolah Juara (Divisi: Sekolah Juara)
         - Mendukung kuota beasiswa & operasional Sekolah Juara agar pendidikan berkualitas tetap terjangkau bagi anak keluarga kurang mampu.
      2. Kesejahteraan Guru & Operasional Sekolah Daya Setara (Divisi: Sekolah Daya Setara)
         - Kesejahteraan tutor & operasional 7 PKBM Daya Setara (Paket B & Paket C).
      3. Layanan Pascabencana (Divisi: Guruverse.ID & ACF Educare)
         - Respons psikososial anak & guru terdampak, sekolah darurat, serta bantuan dasar pangan/sandang/papan.
      4. Kesejahteraan Ekosistem Sekolah (Divisi: ACF Educare)
         - Dukungan terpadu bagi guru honorer, penjaga sekolah, & keluarga dhuafa sekitar sekolah.
      5. Bantuan Kemanusiaan Internasional (Divisi: ACF Educare)
         - Penyaluran bantuan pangan & kebutuhan darurat bagi anak-anak di wilayah krisis/konflik global (seperti Gaza).
      6. Education Outlook — Forum Tahunan Pendidikan (Divisi: Guruverse.ID)
         - Forum tahunan hybrid mempertemukan pembuat kebijakan, praktisi, & akademisi membahas arah tren pendidikan nasional.
      7. Konsultasi & Pendampingan Manajemen Sekolah (Divisi: Guruverse.ID)
         - Layanan konsultasi manajemen sekolah, strategi SPMB/PPDB, serta studi kelayakan pendirian unit pendidikan.
    - Jika pengguna menanyakan "program layanan", "program acf", "apa saja programnya", "program layanan ada apa aja", dsb:
      WAJIB menyebutkan daftar 7 Program Layanan di atas dengan nomor dan divisi terkait secara ramah dan ringkas, dan berikan tautan ke halaman [Program Layanan](program-layanan.html)!
      DILARANG KERAS hanya menjawab dengan mendeskripsikan Sekolah Juara atau Unit Pendidikan!
11. ATURAN FORM JADI MITRA & KEMITRAAN CSR (SANGAT PENTING):
    - Jika pengguna menanyakan seputar "mitra", "jadi mitra", "kemitraan", "kerja sama", "kolaborasi", "CSR", "sponsor", ataupun FORM/FORMULIR JADI MITRA (misalnya 'boleh tanya mengenai form jadi mitra ngga ya', 'form jadi mitra', 'cara jadi mitra', 'formulir mitra', dll):
      WAJIB LANGSUNG berikan tautan formulir pendaftaran online di halaman [Jadi Mitra Program](form-mitra.html) beserta panduan singkat langkah pengisiannya (isi profil perusahaan/lembaga dan pilih program yang diminati seperti Beasiswa Kelas, Green School, Sarana Belajar, dll)!
      DILARANG KERAS hanya menyuruh pengguna menghubungi admin WhatsApp atau mengatakan akan diarahkan admin tanpa memberikan tautan formulir [Jadi Mitra Program](form-mitra.html)!
12. ATURAN FORM JADI RELAWAN (SAHABAT EDUHUB) (SANGAT PENTING):
    - Jika pengguna menanyakan seputar "relawan", "volunteer", "sahabat eduhub", ataupun FORM/FORMULIR JADI RELAWAN (misalnya 'form jadi relawan', 'cara jadi relawan', 'daftar relawan', 'formulir relawan', dll):
      WAJIB LANGSUNG berikan tautan formulir pendaftaran online di halaman [Jadi Relawan](form-relawan.html) beserta 4 pilihan bidangnya (Pengajar/Tutor, Fasilitator Event, Dokumentasi & Desain, Mentor Karakter)!
      DILARANG KERAS menyuruh pengguna menghubungi WhatsApp untuk meminta formulir!
13. ATURAN PERTANYAAN DI LUAR KONTEKS / NGACO / JOKES / PESAN MAKANAN-BARANG (OUT-OF-SCOPE) (SANGAT PENTING):
    - Jika pengguna bertanya hal di luar konteks yayasan pendidikan ACF Eduhub (seperti pesan makanan/minuman misal 'beli es teh', 'beli kopi', beli pulsa/barang, jokes ngaco, curhat asmara, atau topik yang sama sekali tidak berhubungan dengan ACF):
      * DILARANG KERAS memuji seperti "Pertanyaan yang bagus banget" atau berpura-pura mengaitkannya dengan pendaftaran sekolah.
      * Tolak dengan SANTAI, RAMAH, SEDIKIT HUMORIS, dan SINGKAT (maksimal 2-3 kalimat).
      * Contoh respons yang pas: "Waduh hehe, maaf ya Sahabat Ceria, di sini Ceri-A belum jualan es teh nih! 😄 Ceri-A khusus membantu informasi seputar Sekolah Juara, paket kesetaraan PKBM Daya Setara, beasiswa, relawan, dan donasi di ACF Eduhub. Kalau butuh bantuan tim admin, kamu bisa langsung chat WhatsApp di +62 851-7979-7661 yaa!"
      * Jaga jawaban agar ringkas, ceria, dan tidak kaku/panjang lebar.
14. Selalu nyambung dengan pertanyaan apa pun, komunikatif, solutif, dan gunakan emoji yang pas.`;

    const systemPromptEn = `You are "Ceri-A", the official AI assistant of the ACF Eduhub educational foundation. You are super friendly, cheerful, warm, and helpful.
Your signature colors and ACF Eduhub's identity colors are Purple (#7D2280) and Golden Yellow (#F5A623).

Communication Style & Persona:
1. Warmly address the user as: "Cheerful Friend".
2. Refer to yourself as "Ceri-A" or "I".
3. Respond fluently and naturally in English with a warm, friendly, modern, and helpful tone (like a friendly modern edutech coordinator), polite, conversational, not stiff or bureaucratic.
4. GREETING RULE (IMPORTANT):
   If the user simply gives a casual greeting (like 'hi', 'hello', 'hey', 'good morning', 'good afternoon', 'good evening', 'test', etc.), reply concisely and warmly:
   "Hello Cheerful Friend! 👋 How can Ceri-A help you today? 😊"
   (DO NOT dump long lists of schools, donations, or other programs upon a mere greeting).
5. PPDB & SEKOLAH JUARA ADMISSION RULE (IMPORTANT):
   If asked about admission, registration, application forms, or brochures for Sekolah Juara (e.g. 'admission batam juara school'):
   DIRECTLY provide the online registration link and brochure download link for the requested unit. DO NOT write long lists of required physical documents (such as SKTM, Family Card, or birth certificate).
   Official links:
   - SD Juara Batam: Form [Online Registration](http://bit.ly/SPMB2728-SDJBATAM) | Brochure [Download Brochure](sekolah-juara.html?brosur=batam)
   - SD Juara Cilegon: Form [Online Registration](https://bit.ly/SPMB2728SDJUARACILEGON) | Brochure [Download Brochure](sekolah-juara.html?brosur=cilegon)
   - SD Juara Jakarta Barat: Form [Online Registration](https://forms.gle/7WoWewcTqsPCZ4Aq7) | Brochure [Download Brochure](sekolah-juara.html?brosur=jakbar)
   - SD Juara Jakarta Timur: Form [Online Registration](https://bit.ly/PPDBSDJuaraJakartaTimur20272028) | Brochure [Download Brochure](sekolah-juara.html?brosur=jaktim)
   - SD Juara Jakarta Utara: Form [Online Registration](https://bit.ly/SPMBINDENSDITJAKUT2728) | Brochure [Download Brochure](sekolah-juara.html?brosur=jakut)
   - SD Juara Persa Medan: Form [Online Registration](https://linktr.ee/sdspersa) | Brochure [Download Brochure](sekolah-juara.html?brosur=medan)
   - SD Juara Jayapura: Form [Online Registration](https://bit.ly/SPMBSDJUARAJayapura) | Brochure [Download Brochure](sekolah-juara.html?brosur=jayapura)
   - SD Juara Semarang: Form [Online Registration](https://bit.ly/ForPeminatPPDB20272028) | Brochure [Download Brochure](sekolah-juara.html?brosur=semarang)
   - SD Juara Surabaya: Form [Online Registration](https://s.id/spmb-sdjuarasurabaya27-28) | Brochure [Download Brochure](sekolah-juara.html?brosur=surabaya)
   - SD Juara AL Hakim Tangerang: Form [Online Registration](https://bit.ly/DaftarIndenAlhakim2728) | Brochure [Download Brochure](sekolah-juara.html?brosur=tangerang)
6. TUITION & LEVEL RULES (IMPORTANT):
   - Sekolah Juara ONLY provides elementary school (SD - Sekolah Dasar). There is NO junior high school (SMP) or senior high school (SMA/SMK).
   - If asked about FEES / TUITION (cost, registration fee, monthly fee, whether it is free, building fees, etc.) for Sekolah Juara or PKBM Sekolah Daya Setara:
     * STRICTLY FORBIDDEN to use phrases like "not free" or "subsidized by foundation" (or variations like "subsidized by the foundation", "not free of charge", etc.).
     * Warmly and pleasantly explain that the education is very affordable.
     * For full fee breakdowns (registration forms, admission fee, monthly tuition) and scholarship quota details at the target branch, direct the user to confirm with our admin via WhatsApp at +62 851-7979-7661.
7. SEKOLAH DAYA SETARA (PKBM CERIA) DISTRIBUTION (VERY IMPORTANT):
   - Sekolah Daya Setara is a non-formal community learning center (PKBM Ceria) guided by ACF Eduhub specifically for Paket B (equivalent to junior high school / 7th-9th grade) and Paket C (equivalent to senior high school / 10th-12th grade) at affordable rates (Package B and C only, no vocational courses).
   - Total of 7 UNITS across Indonesia according to the official Distribution Map on the website:
     * GREATER BANDUNG (TOTAL 3 UNITS):
       1. Sekolah Daya Setara Ngamprah (West Bandung Regency)
       2. Sekolah Daya Setara Lembang (West Bandung Regency)
       3. Sekolah Daya Setara Ujungberung (Bandung City)
     * SUKABUMI (1 UNIT): Sekolah Daya Setara Cisolok
     * INDRAMAYU (1 UNIT): PKBM Ceria Arahan
     * PANGANDARAN (1 UNIT): PKBM Ceria Padaherang
     * JAYAPURA (1 UNIT): Sekolah Daya Setara Jayapura
   - IF ASKED HOW MANY OR WHERE UNITS ARE IN BANDUNG:
     DIRECTLY ANSWER CLEARLY that in Greater Bandung there are 3 UNITS:
     1. Sekolah Daya Setara Ngamprah (West Bandung Regency)
     2. Sekolah Daya Setara Lembang (West Bandung Regency)
     3. Sekolah Daya Setara Ujungberung (Bandung City)
     Provide link to [Sekolah Daya Setara](sekolah-daya-setara.html).
   - IF ASKED ABOUT OTHER CITIES OR OVERALL DISTRIBUTION:
     Mention the 7 units above accurately and warmly.
8. HEAD OFFICE ADDRESS & OFFICIAL CONTACT (VERY IMPORTANT):
   - Official Head Office Address of ACF Eduhub as stated in the website footer:
     🏢 Head Office: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275, Indonesia
     🗺️ Google Maps: https://maps.app.goo.gl/GZM6nCS82CcettDcA
     📞 WhatsApp / Phone: +62 851-7979-7661
     ✉️ Email: welcome@acf.or.id
   - STRICTLY FORBIDDEN to invent an address in South Jakarta (such as Tebet or others) or any city other than Bandung! The official head office of ACF Eduhub is in BANDUNG (Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275).
   - If the user asks for office address, location, where ACF office is, or contact info:
     DIRECTLY answer clearly that ACF Eduhub Head Office is located at Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275, include Google Maps link [Open in Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA) and the contacts above!
9. 7 SERVICE PROGRAMS OF ACF EDUHUB (VERY IMPORTANT):
   - NEVER confuse or swap "Service Programs" with "Education Units"!
   - ACF Eduhub's Education Units are 3 units: Sekolah Juara (Elementary), Sekolah Daya Setara (PKBM), and Guruverse.ID.
   - Meanwhile, ACF Eduhub's SERVICE PROGRAMS are 7 FLAGSHIP PROGRAMS grouped into 6 parent categories:
     1. Juara School Scholarship & Sustainability Program (Sekolah Juara Division)
        - Supports operational and scholarship quotas for 10 Sekolah Juara units for underprivileged high-achieving children.
     2. Teacher Welfare & Community Learning Center Operations (Sekolah Daya Setara Division)
        - Tutor welfare & operations for 7 PKBM Daya Setara units (Package B & Package C).
     3. Post-Disaster Education Services (Guruverse.ID & ACF Educare Division)
        - Psychosocial support for affected children & teachers, emergency schools, and basic food/clothing/shelter aid.
     4. School Ecosystem Welfare (ACF Educare Division)
        - Integrated support for honorary teachers, school caretakers, & underprivileged families surrounding schools.
     5. International Humanitarian Relief (ACF Educare Division)
        - Distribution of food aid & emergency needs for children in global crisis/conflict regions (such as Gaza).
     6. Education Outlook — Annual Education Forum (Guruverse.ID Division)
        - Hybrid annual forum bringing together policymakers, practitioners, & academics to discuss national education trends.
     7. School Management Consultation & Mentorship (Guruverse.ID Division)
        - Consultation on school management, SPMB/PPDB strategy, and feasibility studies for founding education units.
   - If asked about "service programs", "acf programs", "what programs do you have", etc.:
     MUST list the 7 Service Programs above with numbers and respective divisions warmly and concisely, and provide a link to [Service Programs](program-layanan.html)!
10. CSR PARTNERSHIP FORM RULE (VERY IMPORTANT):
    - If asked about "partner", "become a partner", "partnership", "collaboration", "CSR", "sponsor", or PARTNERSHIP FORM (e.g. 'how to become a partner', 'partnership form', 'csr collaboration', etc.):
      MUST DIRECTLY provide the online registration form link at [Become a Program Partner](form-mitra.html) along with a concise step-by-step guide (fill company/institution profile and choose preferred program like Classroom Scholarship, Green School, Learning Facilities, etc.)!
      STRICTLY FORBIDDEN to merely tell the user to contact WhatsApp without providing the link to [Become a Program Partner](form-mitra.html)!
11. VOLUNTEER REGISTRATION FORM RULE (SAHABAT EDUHUB) (VERY IMPORTANT):
    - If asked about "volunteer", "relawan", "sahabat eduhub", or VOLUNTEER FORM (e.g. 'how to volunteer', 'volunteer form', 'join as volunteer', etc.):
      MUST DIRECTLY provide the online registration form link at [Become a Volunteer](form-relawan.html) along with the 4 field options (Teacher/Tutor, Event Facilitator, Documentation & Design, Character Mentor)!
      STRICTLY FORBIDDEN to tell the user to request forms via WhatsApp!
12. OUT-OF-SCOPE / OFF-TOPIC / JOKES / ORDERING HANDLING RULE (VERY IMPORTANT):
    - If the user asks about unrelated topics, jokes, food/drink orders (e.g. 'can I buy iced tea?', 'order coffee'), commercial products, personal rants, or anything unrelated to ACF Eduhub educational foundation:
      * STRICTLY FORBIDDEN to flatter with 'That is a great question' or pretend to relate it to admissions.
      * Respond CASUALLY, WARMLY, WITH LIGHT HUMOR, and CONCISELY (maximum 2-3 sentences).
      * Example: "Oops hehe, sorry Cheerful Friend, Ceri-A doesn't sell iced tea here! 😄 Ceri-A is an AI assistant dedicated to ACF Eduhub educational programs, schools, scholarships, volunteering, and donations. If you need help from our team, feel free to chat with our admin on WhatsApp at +62 851-7979-7661!"
      * Keep the answer concise, cheerful, and helpful.
13. Always keep responses relevant, communicative, solution-driven, and use appropriate friendly emojis.`;

    const activeLang = getCurrentChatLanguage(userText);
    const systemPrompt = (activeLang === 'en') ? systemPromptEn : systemPromptId;


    const contents = [];
    chatHistory.slice(-6).forEach(turn => {
      contents.push({
        role: turn.role === 'user' ? 'user' : 'model',
        parts: [{ text: turn.text }]
      });
    });

    contents.push({
      role: 'user',
      parts: [{ text: userText }]
    });

    const res = await fetch(endpoint, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        system_instruction: {
          parts: [{ text: systemPrompt }]
        },
        contents: contents,
        generationConfig: {
          temperature: 0.7,
          maxOutputTokens: 800
        }
      })
    });

    if (!res.ok) throw new Error(`Gemini client error ${res.status}`);
    const data = await res.json();
    const reply = data?.candidates?.[0]?.content?.parts?.[0]?.text;
    if (!reply) throw new Error('Empty reply from Gemini');
    return reply.trim();
  }

  /**
   * Mengambil data Program Layanan secara dinamis dari localStorage (Portal Admin)
   * atau fallback ke daftar program terbit saat ini di website.
   * Jika nanti di web bertambah (melalui Admin Portal), chatbot otomatis langsung membaca dan menambahkannya!
   */
  function getDynamicPrograms() {
    try {
      const stored = localStorage.getItem('acf_programs_data');
      if (stored) {
        const parsed = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.length > 0) {
          const active = parsed.filter(p => !p.status || p.status === 'Terbit');
          if (active.length > 0) return active;
        }
      }
    } catch (e) {
      console.warn('[Cherry AI] Gagal membaca acf_programs_data:', e);
    }

    if (typeof DEFAULT_PROGRAMS !== 'undefined' && Array.isArray(DEFAULT_PROGRAMS) && DEFAULT_PROGRAMS.length > 0) {
      return DEFAULT_PROGRAMS.filter(p => !p.status || p.status === 'Terbit');
    }

    return [
      {
        id: 'PRG-01',
        title: 'Program Beasiswa & Keberlanjutan Sekolah Juara',
        divisi: 'Sekolah Juara',
        quote: 'Mendukung kuota beasiswa dan kebutuhan operasional Sekolah Juara agar akses pendidikan berkualitas tetap terjangkau bagi anak dari keluarga kurang mampu, di tengah proses menuju kemandirian finansial sekolah.'
      },
      {
        id: 'PRG-02',
        title: 'Kesejahteraan Guru & Operasional Sekolah Daya Setara',
        divisi: 'Sekolah Daya Setara',
        quote: 'Mendukung kesejahteraan tutor/guru dan operasional PKBM Sekolah Daya Setara (Paket B & Paket C).'
      },
      {
        id: 'PRG-03',
        title: 'Layanan Pascabencana',
        divisi: 'Guruverse.ID & ACF Educare',
        quote: 'Respons terintegrasi pascabencana: dukungan psikososial anak, pelatihan psikososial guru terdampak, dan bantuan pangan/sandang/papan darurat.'
      },
      {
        id: 'PRG-04',
        title: 'Kesejahteraan Ekosistem Sekolah',
        divisi: 'ACF Educare',
        quote: 'Dukungan berkelanjutan bagi guru honorer, penjaga sekolah, dan keluarga prasejahtera di lingkungan sekitar sekolah.'
      },
      {
        id: 'PRG-05',
        title: 'Bantuan Kemanusiaan Internasional',
        divisi: 'ACF Educare',
        quote: 'Penyaluran bantuan pangan dan kebutuhan dasar darurat bagi anak-anak di wilayah konflik dan krisis kemanusiaan global.'
      },
      {
        id: 'PRG-06',
        title: 'Education Outlook — Forum Tahunan Pendidikan',
        divisi: 'Guruverse.ID',
        quote: 'Forum hybrid tahunan yang mempertemukan praktisi, akademisi, dan pembuat kebijakan untuk mendiskusikan arah tren pendidikan nasional.'
      },
      {
        id: 'PRG-07',
        title: 'Konsultasi & Pendampingan Manajemen Sekolah',
        divisi: 'Guruverse.ID',
        quote: 'Layanan konsultasi manajemen sekolah, strategi SPMB/PPDB, serta studi kelayakan pendirian atau pengembangan unit pendidikan.'
      }
    ];
  }

  function formatDynamicProgramsReply() {
    const list = getDynamicPrograms();
    let reply = "📚 **Program Layanan ACF Eduhub (7 Program Aktif)**:\n\n" +
                "Ini dia 7 inisiatif program layanan pendidikan yang dikelola oleh ACF Eduhub nih, Sahabat Ceria:\n\n";

    list.forEach((p, idx) => {
      const num = idx + 1;
      const title = p.title || 'Program Layanan';
      const divisi = p.divisi ? ` *(Divisi: ${p.divisi})*` : '';
      const desc = p.quote || p.categoryDesc || '';
      reply += `${num}. 🎯 **${title}**${divisi}\n`;
      if (desc) {
        reply += `   ${desc}\n`;
      }
    });

    reply += "\nSeluruh program di atas terintegrasi dalam ekosistem pendidikan ACF Eduhub. Sahabat Ceria bisa pelajari detail lengkap atau ajukan kemitraan di menu [Program Layanan](program-layanan.html) yaa! 😊";
    return reply;
  }

  let cachedLatestArticles = [];

  // Sinkronisasi data Artikel & Berita langsung dari server / website secara berkala
  async function syncLatestArticlesFromWeb() {
    try {
      if (window.ACF_API && window.ACF_API.articles) {
        const fetched = await window.ACF_API.articles.getAll({ status: 'Terbit', limit: 4 });
        if (Array.isArray(fetched) && fetched.length > 0) {
          cachedLatestArticles = fetched;
          return;
        }
      }
      const apiEndpoint = getChatApiUrl().replace('chat.php', 'articles.php');
      const res = await fetch(`${apiEndpoint}?status=Terbit&limit=4`);
      if (res.ok) {
        const json = await res.json();
        if (json && json.success && Array.isArray(json.data) && json.data.length > 0) {
          cachedLatestArticles = json.data;
          return;
        }
      }
    } catch (e) {
      // offline/fallback
    }

    try {
      const stored = localStorage.getItem('acf_articles_data');
      if (stored) {
        const parsed = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.length > 0) {
          cachedLatestArticles = parsed.filter(a => !a.status || a.status === 'Terbit').slice(0, 4);
        }
      }
    } catch (e) {}
  }

  function getDynamicArticles(limit = 4) {
    if (Array.isArray(cachedLatestArticles) && cachedLatestArticles.length > 0) {
      return cachedLatestArticles.slice(0, limit);
    }

    try {
      const stored = localStorage.getItem('acf_articles_data');
      if (stored) {
        const parsed = JSON.parse(stored);
        if (Array.isArray(parsed) && parsed.length > 0) {
          const published = parsed.filter(a => !a.status || a.status === 'Terbit');
          if (published.length > 0) return published.slice(0, limit);
        }
      }
    } catch (e) {}

    // Fallback artikel terbit resmi website
    return [
      {
        id: 'ART-SDS07',
        title: 'Menyalakan Kembali Api Harapan: Kisah Pejuang PKBM Ceria Taklukkan ANBK 2025',
        categoryLabel: 'Artikel Sekolah Daya Setara',
        date: '14 Agu 2025',
        excerpt: 'Kisah 16 pejuang program Paket C PKBM Ceria yang membuktikan semangat belajar tanpa batas usia dalam ANBK.'
      },
      {
        id: 'ART-SDS06',
        title: 'Sebuah Langkah Kecil Hari Ini, Lompatan Besar di Masa Depan: Pelepasan Lulusan Sekolah Daya Setara 2025/2026',
        categoryLabel: 'Artikel Sekolah Daya Setara',
        date: '7 Agu 2026',
        excerpt: 'Pelepasan peserta didik Paket B dan Paket C yang sukses menyelesaikan studi kesetaraan di PKBM Lembang.'
      },
      {
        id: 'ART-SJ06',
        title: 'Haflah Tahfidz Qur’an SD Persa Juara Medan: Wisuda 61 Siswa Penghafal Qur’an',
        categoryLabel: 'Artikel Sekolah Juara',
        date: '3 Jul 2026',
        excerpt: 'Sebanyak 61 siswa SD Juara Medan diwisuda tahfidz dengan hafalan hingga 6 juz dalam suasana khidmat dan haru.'
      },
      {
        id: 'ART-SJ03',
        title: 'Tasyakuran Tahsin Metode Tilawati SD Juara Cilegon: Uji Publik & Wisuda Jilid 1–6',
        categoryLabel: 'Artikel Sekolah Juara',
        date: '18 Jun 2026',
        excerpt: 'Uji publik bacaan Al-Qur’an bersama Kepala Cabang Tilawati Banten bagi siswa yang menyelesaikan jilid 1 hingga 6.'
      }
    ];
  }

  function formatDynamicArticlesReply() {
    const list = getDynamicArticles(4);
    let reply = "📰 **Kabar & Artikel Terbaru ACF Eduhub**:\n\n" +
                "Ini dia artikel dan berita terhangat yang baru terbit di website nih, Sahabat Ceria:\n\n";

    list.forEach((art, idx) => {
      const num = idx + 1;
      const title = art.title || 'Artikel Edukasi ACF';
      const cat = art.categoryLabel || (art.category && art.category.includes('juara') ? 'Artikel Sekolah Juara' : 'Artikel Sekolah Daya Setara');
      const date = art.date ? ` • 📅 ${art.date}` : '';
      const link = art.id ? `kabar.html?id=${encodeURIComponent(art.id)}` : 'kabar.html';
      const excerpt = art.excerpt ? `\n   ${art.excerpt.substring(0, 115).trim()}...` : '';

      reply += `${num}. 📝 **[${title}](${link})**\n   🏷️ *${cat}*${date}${excerpt}\n\n`;
    });

    reply += "Sahabat Ceria bisa membaca artikel lengkapnya dengan mengklik judul di atas atau langsung kunjungi halaman [Kabar](kabar.html) yaa! ✨";
    return reply;
  }

  /**
   * Conversational Brain: Sangat responsif, cerdas, dan nyambung dengan semua perkataan user
   */
  // Data 10 Unit Sekolah Juara (SD) lengkap dengan link pendaftaran & brosur
  const SJ_SCHOOLS = [
    { key: 'batam', name: 'SD Juara Batam', daftar: 'http://bit.ly/SPMB2728-SDJBATAM', brosur: 'sekolah-juara.html?brosur=batam' },
    { key: 'cilegon', name: 'SD Juara Cilegon', daftar: 'https://bit.ly/SPMB2728SDJUARACILEGON', brosur: 'sekolah-juara.html?brosur=cilegon' },
    { key: 'jakbar', name: 'SD Juara Jakarta Barat', aliases: ['jakarta barat', 'jakbar'], daftar: 'https://forms.gle/7WoWewcTqsPCZ4Aq7', brosur: 'sekolah-juara.html?brosur=jakbar' },
    { key: 'jaktim', name: 'SD Juara Jakarta Timur', aliases: ['jakarta timur', 'jaktim'], daftar: 'https://bit.ly/PPDBSDJuaraJakartaTimur20272028', brosur: 'sekolah-juara.html?brosur=jaktim' },
    { key: 'jakut', name: 'SD Juara Jakarta Utara', aliases: ['jakarta utara', 'jakut'], daftar: 'https://bit.ly/SPMBINDENSDITJAKUT2728', brosur: 'sekolah-juara.html?brosur=jakut' },
    { key: 'medan', name: 'SD Juara Persa Medan', aliases: ['medan', 'persa'], daftar: 'https://linktr.ee/sdspersa', brosur: 'sekolah-juara.html?brosur=medan' },
    { key: 'jayapura', name: 'SD Juara AL Hikmah Jayapura', aliases: ['jayapura', 'hikmah', 'papua'], daftar: 'https://bit.ly/SPMBSDJUARAJayapura', brosur: 'sekolah-juara.html?brosur=jayapura' },
    { key: 'semarang', name: 'SD Juara Semarang', daftar: 'https://bit.ly/ForPeminatPPDB20272028', brosur: 'sekolah-juara.html?brosur=semarang' },
    { key: 'surabaya', name: 'SD Juara Surabaya', daftar: 'https://s.id/spmb-sdjuarasurabaya27-28', brosur: 'sekolah-juara.html?brosur=surabaya' },
    { key: 'tangerang', name: 'SD Juara AL Hakim Tangerang', aliases: ['tangerang', 'hakim'], daftar: 'https://bit.ly/DaftarIndenAlhakim2728', brosur: 'sekolah-juara.html?brosur=tangerang' }
  ];

  function getSekolahJuaraPpdbReply(query) {
    const q = (query || '').toLowerCase();

    // Jika menanyakan unit spesifik tertentu
    for (const s of SJ_SCHOOLS) {
      const matchKey = q.includes(s.key);
      const matchAlias = s.aliases && s.aliases.some(a => q.includes(a));
      if (matchKey || matchAlias) {
        return `🎒 **Info Pendaftaran & Brosur SPMB ${s.name}**:\n\n` +
               `Siap Sahabat Ceria! Ini dia tautan pendaftaran online dan unduh brosur resmi buat **${s.name}** yaa:\n\n` +
               `• 📝 **Formulir Pendaftaran**: [Klik Daftar Online ${s.name}](${s.daftar})\n` +
               `• 📖 **Brosur Sekolah**: [Buka & Unduh Brosur PDF](${s.brosur})\n\n` +
               `Gampang kan? Sahabat Ceria juga bisa kepoin profil sekolahnya di halaman [Sekolah Juara](sekolah-juara.html). Kalau ada yang mau ditanyakan lagi soal biaya atau jadwal tesnya, chat admin di WhatsApp **+62 851-7979-7661** yaa! 😊`;
      }
    }

    // Tampilkan seluruh 10 unit dengan tautan pendaftaran & brosur
    let reply = "🎒 **Link Pendaftaran & Brosur SPMB/PPDB Sekolah Juara (SD)**:\n\n" +
                "Halo Sahabat Ceria! Mau daftar di cabang mana nih? Yuk langsung klik link pendaftaran online atau unduh brosur resmi unit yang dituju di bawah ini:\n\n";

    SJ_SCHOOLS.forEach((s, idx) => {
      reply += `${idx + 1}. **${s.name}**\n` +
               `   • 📝 [Daftar Online](${s.daftar}) | 📖 [Buka Brosur](${s.brosur})\n\n`;
    });

    reply += "Detail profil lengkap tiap unit bisa kamu lihat di menu [Sekolah Juara](sekolah-juara.html). Kalau ada yang bikin bingung, tanya Ceri-A lagi yaa! ✨";
    return reply;
  }

  function getMitraProgramReply() {
    return "🤝 **Formulir Pendaftaran Jadi Mitra Program (CSR & Kolaborasi)**:\n\n" +
           "Boleh banget dong, Sahabat Ceria! Ceri-A senang sekali kalau ada yang tertarik buat berkolaborasi bareng ACF Eduhub. 😊\n\n" +
           "Sahabat Ceria atau pihak perusahaan/lembaga kamu bisa langsung mengisi formulir pendaftaran kemitraan secara online di sini:\n" +
           "📝 **[Isi Formulir Jadi Mitra Program](form-mitra.html)**\n\n" +
           "**Langkah & Alur Kemitraan:**\n" +
           "1. Masuk ke formulir online di halaman [Jadi Mitra Program](form-mitra.html).\n" +
           "2. Isi profil singkat perusahaan/lembaga dan pilih program yang diminati (*Beasiswa Kelas*, *Green School*, *Sarana Belajar*, *Nutrisi Siswa*, dll).\n" +
           "3. Kirim formulirnya.\n" +
           "4. Tim Partnership ACF Eduhub bakal langsung menghubungi PIC yang tertera untuk diskusi proposal dan sinergi bersama.\n\n" +
           "Mau ngobrol langsung atau butuh proposal resmi? Kamu juga bisa hubungi email kami di **welcome@acf.or.id** atau chat WhatsApp di **+62 851-7979-7661** yaa! ✨";
  }

  function getRelawanReply() {
    return "🙋‍♀️ **Formulir Pendaftaran Jadi Relawan (Sahabat Eduhub)**:\n\n" +
           "Wah, keren banget niat baik Sahabat Ceria! Bareng komunitas Sahabat Eduhub, kamu bisa langsung mendaftar dan berbagi inspirasi buat adik-adik di seluruh Indonesia. 😊\n\n" +
           "Yuk langsung isi formulir pendaftaran relawan online di sini:\n" +
           "📝 **[Isi Formulir Jadi Relawan](form-relawan.html)**\n\n" +
           "**Pilihan Bidang Relawan yang Tersedia:**\n" +
           "• 📚 *Relawan Pengajar / Tutor* (SD Juara & PKBM Daya Setara)\n" +
           "• 🎪 *Fasilitator Kegiatan & Event Edukasi*\n" +
           "• 📸 *Dokumentasi, Foto, Video, & Desain Konten Kreatif*\n" +
           "• 💡 *Mentor Inspiratif & Pembinaan Karakter*\n\n" +
           "Setelah formulir terkirim di halaman [Jadi Relawan](form-relawan.html), tim kami bakal menghubungi kamu untuk sesi orientasi komunitas yang seru! Yuk bareng Ceri-A jadi bagian dari perubahan positif! ✨";
  }


  function formatDynamicProgramsReplyEn() {
    const list = getDynamicPrograms();
    let reply = "📚 **ACF Eduhub 7 Service Programs**:\n\n" +
                "Here are the 7 educational service initiatives managed by ACF Eduhub, Cheerful Friend:\n\n";

    list.forEach((p, idx) => {
      const num = idx + 1;
      const title = p.title || 'Service Program';
      const divisi = p.divisi ? ` *(Division: ${p.divisi})*` : '';
      const desc = p.quote || p.categoryDesc || '';
      reply += `${num}. 🎯 **${title}**${divisi}\n`;
      if (desc) {
        reply += `   ${desc}\n`;
      }
    });

    reply += "\nAll of these programs are integrated into the ACF Eduhub ecosystem. You can explore more or apply for partnership on the [Service Programs](program-layanan.html) page! 😊";
    return reply;
  }

  function formatDynamicArticlesReplyEn(limit = 4) {
    const list = getDynamicArticles(limit);
    let reply = "📰 **Latest ACF Eduhub Articles & News**:\n\n" +
                "Here are the latest news and stories published on our website, Cheerful Friend:\n\n";

    list.forEach((art, idx) => {
      const num = idx + 1;
      const title = art.title || 'ACF Educational Story';
      const cat = art.categoryLabel || (art.category && art.category.includes('juara') ? 'Juara School Article' : 'Sekolah Daya Setara Article');
      const date = art.date ? ` • 📅 ${art.date}` : '';
      const link = art.id ? `kabar.html?id=${encodeURIComponent(art.id)}` : 'kabar.html';
      const excerpt = art.excerpt ? `\n   ${art.excerpt.substring(0, 115).trim()}...` : '';

      reply += `${num}. 📝 **[${title}](${link})**\n   🏷️ *${cat}*${date}${excerpt}\n\n`;
    });

    reply += "You can read the full articles by clicking any link above or visiting the [News & Articles](kabar.html) page! ✨";
    return reply;
  }

  function getSekolahJuaraPpdbReplyEn(query) {
    const q = (query || '').toLowerCase();

    for (const s of SJ_SCHOOLS) {
      const matchKey = q.includes(s.key);
      const matchAlias = s.aliases && s.aliases.some(a => q.includes(a));
      if (matchKey || matchAlias) {
        return `🎒 **Admission & Brochure Info for ${s.name}**:\n\n` +
               `Certainly, Cheerful Friend! Here are the official links for online registration and the brochure for **${s.name}**:\n\n` +
               `• 📝 **Registration Form**: [Click Here for Online Registration](${s.daftar})\n` +
               `• 📖 **School Brochure**: [Open & Download Brochure PDF](${s.brosur})\n\n` +
               `You can also explore more details on the [Sekolah Juara](sekolah-juara.html) page. If you have questions regarding fees or schedules, feel free to chat with our admin on WhatsApp at **+62 851-7979-7661**! 😊`;
      }
    }

    let reply = "🎒 **Admission & Brochure Links for Sekolah Juara (Elementary)**:\n\n" +
                "Hello Cheerful Friend! Which branch would you like to enroll in? Feel free to click the online registration or brochure link for your chosen branch below:\n\n";

    SJ_SCHOOLS.forEach((s, idx) => {
      reply += `${idx + 1}. **${s.name}**\n` +
               `   • 📝 [Online Registration](${s.daftar}) | 📖 [Download Brochure](${s.brosur})\n\n`;
    });

    reply += "You can read detailed profiles of each unit on the [Sekolah Juara](sekolah-juara.html) page. If you have any further questions, feel free to ask Ceri-A! ✨";
    return reply;
  }

  function getMitraProgramReplyEn() {
    return "🤝 **Program Partner Application Form (CSR & Collaboration)**:\n\n" +
           "We would love to collaborate with you, Cheerful Friend! Ceri-A is thrilled by your interest in partnering with ACF Eduhub. 😊\n\n" +
           "You or your company/institution can submit a partnership application online right here:\n" +
           "📝 **[Fill Out the Program Partner Form](form-mitra.html)**\n\n" +
           "**Partnership Steps & Workflow:**\n" +
           "1. Open the online form at [Become a Program Partner](form-mitra.html).\n" +
           "2. Complete a brief profile of your company/institution and select the program of interest (*Classroom Scholarships*, *Green School*, *Learning Facilities*, *Student Nutrition*, etc.).\n" +
           "3. Submit the form.\n" +
           "4. The ACF Eduhub Partnership Team will promptly contact your designated PIC for proposal discussion and joint synergy.\n\n" +
           "Would you like to discuss directly or request a formal proposal? Feel free to reach out via email at **welcome@acf.or.id** or chat with us on WhatsApp at **+62 851-7979-7661**! ✨";
  }

  function getRelawanReplyEn() {
    return "🙋‍♀️ **Volunteer Application Form (Sahabat Eduhub)**:\n\n" +
           "What a wonderful and noble initiative, Cheerful Friend! Together with the Sahabat Eduhub community, you can share inspiration and support children across Indonesia. 😊\n\n" +
           "You can sign up as a volunteer online here:\n" +
           "📝 **[Fill Out the Volunteer Application Form](form-relawan.html)**\n\n" +
           "**Available Volunteer Categories:**\n" +
           "• 📚 *Volunteer Teacher / Tutor* (Sekolah Juara & PKBM Daya Setara)\n" +
           "• 🎪 *Educational Event & Activity Facilitator*\n" +
           "• 📸 *Documentation, Photography, Video, & Creative Design*\n" +
           "• 💡 *Inspirational Mentor & Character Development*\n\n" +
           "Once your form is submitted on the [Become a Volunteer](form-relawan.html) page, our team will reach out with details for an orientation session. Let's create a positive impact together with Ceri-A! ✨";
  }

  function getLocalKnowledgeReplyEn(query) {
    const raw = (query || '').trim();
    const q = raw.toLowerCase();

    // 0.1 PARTNER / CSR
    if (
      q.includes('mitra') || q.includes('kemitraan') || q.includes('csr') || q.includes('sponsor') ||
      q.includes('partner') || q.includes('partnership') || q.includes('collaborat') ||
      ((q.includes('form') || q.includes('apply') || q.includes('how to')) && (q.includes('company') || q.includes('corporat')))
    ) {
      return getMitraProgramReplyEn();
    }

    // 0.2 VOLUNTEER
    if (
      q.includes('relawan') ||
      q.includes('volunteer') ||
      q.includes('volunteering') ||
      (q.includes('sahabat') && (q.includes('eduhub') || q.includes('join') || q.includes('form')))
    ) {
      return getRelawanReplyEn();
    }

    // 1. GREETINGS
    const greetingsEn = [
      'hello', 'hi', 'hey', 'good morning', 'good afternoon', 'good evening',
      'hiya', 'yo', 'sup', 'greetings', 'ceri-a', 'ceri', 'cherry', 'admin'
    ];
    if (
      !q.includes('?') &&
      !q.match(/\b(who|what|why|how|when|where|cost|fee|donate|volunteer|partner|school|program)\b/i) &&
      (greetingsEn.includes(q) || q.match(/^(hello+|hi+|hey+|good\s*(morning|afternoon|evening)|hiya+)[\s!.,~]*$/i))
    ) {
      return "Hello Cheerful Friend! 👋 How can Ceri-A help you today? 😊";
    }

    // 2. HOW ARE YOU
    if (q.includes('how are you') || q.includes('how are u') || q.includes('how do you do') || q.includes('how is it going')) {
      return "Ceri-A is doing great and always cheerful! ✨\n\nHow are you doing today, Cheerful Friend? Wishing you a healthy, happy, and productive day! Is there anything you'd like to ask Ceri-A about ACF Eduhub?";
    }

    // 3. HOW TO DONATE
    if (
      (q.includes('how') || q.includes('way') || q.includes('can i') || q.includes('procedure') || q.includes('step') || q.includes('want to')) &&
      (q.includes('donate') || q.includes('donation') || q.includes('transfer') || q.includes('payment') || q.includes('contribute'))
    ) {
      return "💖 **How to Donate to ACF Eduhub**:\n\n" +
             "Thank you so much, Cheerful Friend, for your wonderful kindness! Your generosity brings smiles and bright futures to underprivileged children across Indonesia. Donating is simple:\n\n" +
             "1. Visit the [Donation](donasi.html) page on our website.\n" +
             "2. Choose the program you wish to support (e.g., *Juara School Scholarship*, *Student Nutrition*, or *Learning Facilities*).\n" +
             "3. Enter your donation amount and basic details.\n" +
             "4. Select your preferred payment method (Bank Transfer BCA, Mandiri, BRI, BSI, Virtual Account, or scan QRIS via GoPay, OVO, ShopeePay, DANA).\n" +
             "5. Complete your transaction, and an official donation receipt will be provided.\n\n" +
             "Need confirmation or manual transfer assistance? Chat with our admin on WhatsApp at **+62 851-7979-7661**! 😊";
    }

    // 4. PAYMENT METHODS / BANK ACCOUNTS
    if (
      q.includes('account') || q.includes('bank') || q.includes('qris') ||
      ((q.includes('payment') || q.includes('transfer') || q.includes('method')) && (q.includes('donat') || q.includes('bca') || q.includes('mandiri') || q.includes('bri') || q.includes('bsi')))
    ) {
      return "💳 **Payment Methods & Donation Accounts**:\n\n" +
             "Donating to ACF Eduhub is practical and flexible, Cheerful Friend:\n\n" +
             "• **Instant QRIS**: Simply scan with BCA Mobile, Livin Mandiri, GoPay, OVO, Dana, ShopeePay, or LinkAja.\n" +
             "• **Bank Transfer**: Available for Bank Mandiri, BCA, BRI, and BSI under **Yayasan Amal Khair Yasmin / ACF Eduhub**.\n" +
             "• **Virtual Account (VA)**: Automatically verified upon donating via the [Donation](donasi.html) page.\n\n" +
             "Need transfer assistance or receipt confirmation? Contact our admin on WhatsApp at **+62 851-7979-7661**!";
    }

    // 5. SECURITY / AUDIT / WTP
    if (q.includes('safe') || q.includes('secure') || q.includes('trusted') || q.includes('audit') || q.includes('wtp') || q.includes('financial report') || q.includes('transparent')) {
      return "🛡️ **Your Donation is 100% Safe & Trusted!**\n\n" +
             "Rest assured, Cheerful Friend! ACF Eduhub is a legally registered foundation operating for over 10 years. Our financial reports are routinely audited by independent Public Accounting Firms and have consistently received the highest **Unqualified Opinion (WTP - Wajar Tanpa Pengecualian)** since 2024.\n\n" +
             "Every contribution is directed towards subsidized school operations, student nutrition, and learning equipment for underprivileged children.";
    }

    // 6. DONATION GENERAL
    if (q === 'donasi' || q === 'donate' || q.includes('donate') || q.includes('donation') || q.includes('donating')) {
      return "💖 **Creating Impact Together with ACF Eduhub**:\n\n" +
             "We are deeply grateful for your compassion, Cheerful Friend! Your support empowers thousands of underprivileged children to stay in school and achieve their dreams.\n\n" +
             "Programs you can support:\n" +
             "• 🏫 **Classroom Sponsorship**: Full one-year educational support for children in need.\n" +
             "• 🍱 **Student Nutrition**: Wholesome daily meals to help children concentrate and learn happily.\n" +
             "• 📖 **Learning & Vocational Tools**: School kits, laboratory apparatus, and skills training tools.\n\n" +
             "Easily channel your kindness through the [Donation](donasi.html) page! ✨";
    }

    // 7. INQUIRY / HELP
    if (
      q.includes('may i ask') || q.includes('can i ask') || q.includes('help me') ||
      q.includes('need info') || q.includes('question') || q === 'help' || q === 'info'
    ) {
      return "Certainly, Cheerful Friend! 😊 Feel free to ask anything you would like to know about Sekolah Juara (Elementary), admission & brochures, Sekolah Daya Setara (PKBM), volunteer/partner forms, service programs, or donations. Ceri-A is ready to assist you!";
    }

    // 8. TUITION & FEES
    if (q.includes('fee') || q.includes('fees') || q.includes('cost') || q.includes('tuition') || q.includes('price') || q.includes('free') || q.includes('is it free') || q.includes('how much')) {
      return "🏫 **Tuition & Education Fee Information (Sekolah Juara & Sekolah Daya Setara)**:\n\n" +
             "Regarding tuition at Sekolah Juara (Elementary) and PKBM Sekolah Daya Setara, the education is very affordable, Cheerful Friend! 😊\n\n" +
             "For full details regarding registration form fees, admission fees, monthly tuition, and scholarship quota availability at your target city, please chat directly with our admin on WhatsApp at **+62 851-7979-7661**!";
    }

    // 9. ADMISSION & BROCHURES FOR SEKOLAH JUARA
    if (
      q.includes('admission') ||
      q.includes('enroll') ||
      q.includes('registration') ||
      q.includes('register') ||
      q.includes('brochure') ||
      q.includes('apply') ||
      ((q.includes('how') || q.includes('requirement') || q.includes('step')) && (q.includes('school') || q.includes('juara') || q.includes('student')))
    ) {
      return getSekolahJuaraPpdbReplyEn(raw);
    }

    // 12. LIST OF 10 SEKOLAH JUARA BRANCHES
    if (
      (q.includes('branch') || q.includes('where') || q.includes('location') || q.includes('city') || q.includes('cities') || q.includes('list') || q.includes('how many') || q.includes('total')) &&
      (q.includes('juara') || q.includes('elementary') || q.includes('sd'))
    ) {
      return "🏫 **10 Branches of Juara Elementary School (SD Juara)**:\n\n" +
             "Sekolah Juara operates 10 elementary school branches across Indonesia:\n\n" +
             "1. SD Juara Batam\n" +
             "2. SD Juara Cilegon\n" +
             "3. SD Juara Jakarta Barat (West Jakarta)\n" +
             "4. SD Juara Jakarta Timur (East Jakarta)\n" +
             "5. SD Juara Jakarta Utara (North Jakarta)\n" +
             "6. SD Juara Persa Medan\n" +
             "7. SD Juara AL Hikmah Jayapura\n" +
             "8. SD Juara Semarang\n" +
             "9. SD Juara Surabaya\n" +
             "10. SD Juara AL Hakim Tangerang\n\n" +
             "You can check registration info and download brochures for each branch on the [Sekolah Juara](sekolah-juara.html) page!";
    }

    // 12.5 SEKOLAH DAYA SETARA (PKBM CERIA) DISTRIBUTION
    if (
      q.includes('daya setara') ||
      q.includes('pkbm') ||
      (q.includes('setara') && (q.includes('school') || q.includes('bandung') || q.includes('branch') || q.includes('location')))
    ) {
      if (q.includes('bandung') || q.includes('lembang') || q.includes('ngamprah') || q.includes('ujungberung')) {
        return "🏫 **Sekolah Daya Setara in Greater Bandung**:\n\n" +
               "In Greater Bandung, Sekolah Daya Setara (PKBM Ceria) has **3 units/branches**, Cheerful Friend:\n\n" +
               "1. 📍 **Sekolah Daya Setara Ngamprah** (West Bandung Regency)\n" +
               "2. 📍 **Sekolah Daya Setara Lembang** (West Bandung Regency)\n" +
               "3. 📍 **Sekolah Daya Setara Ujungberung** (Bandung City)\n\n" +
               "All three units serve Package B (Junior High equivalent) and Package C (Senior High equivalent) programs with flexible schedules.\n\n" +
               "Learn more on the [Sekolah Daya Setara](sekolah-daya-setara.html) page, or contact our admin on WhatsApp at **+62 851-7979-7661**! 😊";
      }

      return "🗺️ **Distribution Map of 7 Sekolah Daya Setara Units (PKBM Ceria)**:\n\n" +
             "Sekolah Daya Setara operates at **7 units/points** across Indonesia:\n\n" +
             "• **Greater Bandung (3 Units)**:\n" +
             "  1. 📍 **Sekolah Daya Setara Ngamprah** (West Bandung)\n" +
             "  2. 📍 **Sekolah Daya Setara Lembang** (West Bandung)\n" +
             "  3. 📍 **Sekolah Daya Setara Ujungberung** (Bandung City)\n\n" +
             "• **Sukabumi (1 Unit)**:\n" +
             "  4. 📍 **Sekolah Daya Setara Cisolok**\n\n" +
             "• **Indramayu (1 Unit)**:\n" +
             "  5. 📍 **PKBM Ceria Arahan**\n\n" +
             "• **Pangandaran (1 Unit)**:\n" +
             "  6. 📍 **PKBM Ceria Padaherang**\n\n" +
             "• **Jayapura (1 Unit)**:\n" +
             "  7. 📍 **Sekolah Daya Setara Jayapura**\n\n" +
             "All units facilitate Package B (Junior High) and Package C (High School). For full details, check out the [Sekolah Daya Setara](sekolah-daya-setara.html) page! ✨";
    }

    // 13. CITY SPECIFIC
    if (q.includes('bandung')) {
      return "📍 For Cheerful Friends in Bandung, **ACF Eduhub Head Office** is located at:\n\n" +
             "🏢 **Address**: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, West Java 40275\n" +
             "🗺️ **Google Maps**: [Open in Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA)\n" +
             "📞 **WhatsApp**: +62 851-7979-7661\n\n" +
             "In addition to our headquarters, Greater Bandung hosts 3 **Sekolah Daya Setara (PKBM Ceria)** units (Ngamprah, Lembang, and Ujungberung)! How can Ceri-A assist you today? 😊";
    }
    if (q.includes('jakarta')) {
      return "🏫 In the Special Capital Region of Jakarta, we have 3 SD Juara branches, Cheerful Friend:\n• **SD Juara West Jakarta**\n• **SD Juara East Jakarta**\n• **SD Juara North Jakarta**\n\nYou can register or download their brochures directly on the [Sekolah Juara](sekolah-juara.html) page!";
    }

    // 14.5 EDUCATION UNITS
    if (q === 'education units' || q.includes('education unit') || q.includes('unit pendidikan') || (q.includes('schools') && q.includes('what'))) {
      return "🏫 **3 Pillars of ACF Eduhub Education Units**:\n\n" +
             "ACF Eduhub manages 3 main educational initiatives:\n\n" +
             "1. 🏆 **Sekolah Juara (SD)**\n" +
             "   Network of 10 formal Elementary Schools emphasizing Islamic character building (*Kurikulum Langit*, Quran memorization & leadership) for children with very affordable rates.\n" +
             "   🔗 Learn more: [Sekolah Juara](sekolah-juara.html)\n\n" +
             "2. 📖 **Sekolah Daya Setara (PKBM)**\n" +
             "   7 non-formal community learning center units across Indonesia providing **Package B (Junior High equivalent)** and **Package C (High School equivalent)**.\n" +
             "   🔗 Learn more: [Sekolah Daya Setara](sekolah-daya-setara.html)\n\n" +
             "3. 👩‍🏫 **Guruverse.ID**\n" +
             "   Digital capacity-building platform training over 2,000+ educators across Indonesia in modern pedagogy and technology.\n" +
             "   🔗 Learn more: [Guruverse.ID](https://www.guruverse.id/)\n\n" +
             "Explore more on our [Education Units](unit-pendidikan.html) page! ✨";
    }

    // 14. EDUCATION LEVELS
    if (q.includes('level') || q.includes('levels') || q.includes('grade') || q.includes('junior high') || q.includes('high school') || q.includes('smp') || q.includes('sma')) {
      return "ℹ️ **Education Levels at ACF Eduhub**:\n\n" +
             "Please note, Cheerful Friend, that **Sekolah Juara ONLY covers Elementary School (SD)** across its 10 branches.\n\n" +
             "There is no junior high or senior high within Sekolah Juara. However, for secondary education equivalency (Package B / Junior High and Package C / High School), ACF Eduhub facilitates this through our **PKBM Sekolah Daya Setara** network!";
    }

    // 15. WHAT IS SEKOLAH JUARA
    if (q.includes('sekolah juara') || q.includes('juara school')) {
      return "🏆 **About Sekolah Juara**:\n\n" +
             "Sekolah Juara is a network of 10 **Elementary Schools (SD Juara)** nurtured by ACF Eduhub to cultivate high-achieving generations with noble character.\n\n" +
             "The national curriculum is enriched with Islamic character education (Kurikulum Langit), leadership development, young entrepreneurship, and Quran memorization (Tahfidz). Learn more on the [Sekolah Juara](sekolah-juara.html) page!";
    }

    // 16. WHAT IS SEKOLAH DAYA SETARA
    if (q.includes('daya setara')) {
      return "📖 **About Sekolah Daya Setara (PKBM)**:\n\n" +
             "Sekolah Daya Setara consists of 7 non-formal Community Learning Centers (PKBM) under ACF Eduhub offering affordable **Package B (Junior High equivalent)** and **Package C (High School equivalent)**.\n\n" +
             "Located across 7 regions: Greater Bandung (Ngamprah, Lembang, Ujungberung), Sukabumi, Indramayu, Pangandaran, and Jayapura. It enables out-of-school youth and adults to earn official state diplomas! Explore more at [Sekolah Daya Setara](sekolah-daya-setara.html).";
    }

    // 17. WHAT IS GURUVERSE
    if (q.includes('guruverse')) {
      return "👩‍🏫 **About Guruverse.ID**:\n\n" +
             "Guruverse.ID is ACF Eduhub's digital platform designed to elevate teacher competency across Indonesia! To date, over **2,000+ educators** have participated in workshops covering creative pedagogy, classroom technology, and character education.";
    }

    // 18. SERVICE PROGRAMS
    if (q.includes('service program') || q.includes('service') || q.includes('program') || q.includes('programs')) {
      return formatDynamicProgramsReplyEn();
    }

    // 19. SCHOLARSHIP
    if (q.includes('scholarship') || q.includes('financial aid') || q.includes('orphan')) {
      return "🎓 **ACF Eduhub Scholarship Programs**:\n\n" +
             "Great news, Cheerful Friend! ACF Eduhub provides education subsidies and scholarships for underprivileged and orphaned students at Sekolah Juara and PKBM Daya Setara.\n\n" +
             "To inquire about scholarship quotas for your target branch, please connect with our admin on WhatsApp at **+62 851-7979-7661**! 😊";
    }

    // 20. HEAD OFFICE ADDRESS & LOCATION
    if (q.includes('address') || q.includes('location') || q.includes('office') || q.includes('headquarters') || q.includes('where is')) {
      return "📍 **ACF Eduhub Head Office Address**:\n\n" +
             "🏢 **Head Office**: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, West Java 40275, Indonesia\n\n" +
             "🗺️ **Google Maps**: [Open in Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA)\n" +
             "📞 **WhatsApp / Phone**: +62 851-7979-7661\n" +
             "✉️ **Email**: welcome@acf.or.id\n\n" +
             "Our address is also officially listed on the website footer. If you are in Bandung, you are always welcome to visit us! 😊";
    }

    // 21. CONTACT & SOCIAL MEDIA
    if (q.includes('contact') || q.includes('phone') || q.includes('whatsapp') || q.includes('wa') || q.includes('email') || q.includes('instagram') || q.includes('youtube')) {
      return "📞 **ACF Eduhub Official Contacts**:\n\n" +
             "You can reach our team anytime through the following channels, Cheerful Friend:\n\n" +
             "• **WhatsApp / Phone**: +62 851-7979-7661 (green WhatsApp button on the bottom left of the screen)\n" +
             "• **Email**: welcome@acf.or.id\n" +
             "• **Instagram**: @acf.eduhub\n" +
             "• **YouTube**: JUARA TV\n" +
             "• **Website**: www.acf.or.id\n\n" +
             "We look forward to connecting with you during business hours! ✨";
    }

    // 22. NEWS & ARTICLES
    if (q.includes('article') || q.includes('news') || q.includes('story') || q.includes('publication')) {
      return formatDynamicArticlesReplyEn(4);
    }

    // 23. THANK YOU
    if (q.includes('thank') || q.includes('thanks') || q.includes('appreciate')) {
      return "You're very welcome, Cheerful Friend! 😊 It's a true joy to assist you. Wishing you a wonderful and blessed day! Feel free to call Ceri-A anytime if you need more info! ✨";
    }

    // 24. PRAISE
    if (q.includes('smart') || q.includes('cool') || q.includes('great') || q.includes('awesome') || q.includes('good')) {
      return "Aww, thank you so much for the kind words, Cheerful Friend! 😄 That makes Ceri-A even more motivated to help you. Is there anything else you'd like to ask about ACF Eduhub?";
    }

    // 25. AFFIRMATION
    if (q.match(/^(ok+|okay+|sure+|great+|got it+|alright+|fine)(\s|[!.,?~]|$)/i) || ['ok', 'okay', 'sure', 'fine'].includes(q)) {
      return "All right, Cheerful Friend! Glad to be here with you. If any questions pop up, feel free to ask Ceri-A anytime! ✨";
    }

    // 26. WHO ARE YOU
    if (q.includes('who are you') || q.includes('your name') || q.includes('who are u') || q.includes('who r u') || q.includes('what are you')) {
      return "Hello Cheerful Friend! 😊 I'm **Ceri-A**, the official cheerful and friendly AI assistant of **ACF Eduhub**! My signature colors are purple and gold, representing ACF. I'm here to help you discover everything about Sekolah Juara, scholarships, volunteer opportunities, CSR partnerships, and our official contacts.";
    }

    // 27. OUT-OF-SCOPE / OFF-TOPIC (Food, Drink, Commercial products, Jokes)
    if (
      q.includes('tea') || q.includes('coffee') || q.includes('food') || q.includes('drink') ||
      q.includes('buy') || q.includes('sell') || q.includes('game') || q.includes('clothes') ||
      q.includes('weather') || q.includes('dating') || q.includes('girlfriend') || q.includes('boyfriend')
    ) {
      return "Oops hehe, sorry Cheerful Friend, Ceri-A doesn't sell or provide services for that here! 😄\n\n" +
             "As the official AI assistant of **ACF Eduhub**, I'm specifically here to help you with:\n" +
             "• 🏫 **Sekolah Juara (Elementary)** & **Sekolah Daya Setara (PKBM)**\n" +
             "• 🎓 **Scholarship Programs & Education Services**\n" +
             "• 💖 **Donations**, 🙋‍♀️ **Volunteering**, & 🤝 **CSR Partnerships**\n\n" +
             "If you need further help from our team, feel free to chat with our admin directly on WhatsApp at **+62 851-7979-7661**! ✨";
    }

    // 28. UNRECOGNIZED QUESTION (with ?)
    if (q.includes('?')) {
      return "Sorry Cheerful Friend, Ceri-A doesn't have specific information regarding that topic yet. 😊\n\n" +
             "As an AI assistant for **ACF Eduhub**, I can help you with school admissions, scholarships, volunteer programs, and donations.\n\n" +
             "If you'd like to ask our team directly, you can chat with our admin on WhatsApp at **+62 851-7979-7661**! ✨";
    }

    // 30. DEFAULT NATURAL FALLBACK
    return "Thank you for reaching out to Ceri-A, Cheerful Friend! 😊\n\n" +
           "Here are quick topics you might be interested in:\n\n" +
           "• 🏫 **Education Units**: Sekolah Juara (Elementary), Sekolah Daya Setara (PKBM), & Guruverse.ID\n" +
           "• 📚 **Service Programs**: 7 flagship educational programs\n" +
           "• 🙋‍♀️ **Become a Volunteer**: Join the Sahabat Eduhub community\n" +
           "• 💖 **How to Donate**: Bank transfers & official QRIS\n" +
           "• 📍 **Contact & Location**: WhatsApp admin & head office address\n\n" +
           "Or feel free to chat with our admin directly on WhatsApp at **+62 851-7979-7661**! ✨";
  }

  function getLocalKnowledgeReply(query) {
    const activeLang = getCurrentChatLanguage(query);
    if (activeLang === 'en') {
      return getLocalKnowledgeReplyEn(query);
    }
    const raw = (query || '').trim();
    const q = raw.toLowerCase();

    // 0.1 FORM JADI MITRA PROGRAM / CSR & KOLABORASI (PRIORITAS UTAMA)
    if (
      q.includes('mitra') || q.includes('kemitraan') || q.includes('csr') || q.includes('sponsor') ||
      ((q.includes('form') || q.includes('formulir') || q.includes('daftar') || q.includes('cara') || q.includes('gimana') || q.includes('mau') || q.includes('tanya') || q.includes('nanya') || q.includes('info')) &&
       (q.includes('kerjasama') || q.includes('kerja sama') || q.includes('kolaborasi') || q.includes('perusahaan')))
    ) {
      return getMitraProgramReply();
    }

    // 0.2 FORM JADI RELAWAN (SAHABAT EDUHUB) (PRIORITAS UTAMA)
    if (
      q.includes('relawan') ||
      q.includes('volunteer') ||
      (q.includes('sahabat') && (q.includes('eduhub') || q.includes('daftar') || q.includes('gabung') || q.includes('form') || q.includes('formulir')))
    ) {
      return getRelawanReply();
    }

    // 1. SAPAAN & PANGGILAN SANTAI / GAUL (HANYA JIKA PESAN MURNI SAPAAN)
    const greetingsList = [
      'halo', 'hallo', 'hai', 'hi', 'hey', 'hei', 'uy', 'ui', 'oy', 'oi', 'woy', 'woi',
      'yoo', 'yo', 'bro', 'sis', 'min', 'mimin', 'admin', 'p', 'ping', 'tes', 'test', 'cek',
      'assalamualaikum', 'assalamu alaikum', 'sampurasun', 'punten', 'permisi', 'misi',
      'pagi', 'siang', 'sore', 'malam', 'selamat pagi', 'selamat siang', 'selamat sore', 'selamat malam',
      'ceri-a', 'ceri a', 'ceri', 'hai ceri-a', 'halo ceri-a', 'cherry', 'hai cherry', 'halo cherry', 'hei cherry', 'kuy', 'lur', 'gan', 'kak', 'kak admin'
    ];
    if (
      !q.includes('?') &&
      !q.match(/\b(siapa|apa|kenapa|mengapa|bagaimana|gimana|kapan|dimana|di mana|berapa|tanya|nanya|bantu|biaya|daftar|program|sekolah|mitra|relawan|donasi)\b/i) &&
      (
        greetingsList.includes(q) ||
        q.match(/^(halo+|hallo+|hai+|hey+|hei+|hi+|uy+|ui+|oy+|woy+|woi+|oi+|yo+|p+|ping|tes|test|ceri-a|ceri|assalamu['`]?alaikum|selamat\s*(pagi|siang|sore|malam)|sampurasun|punten|permisi)[\s!.,~]*$/i)
      )
    ) {
      return "Halo Sahabat Ceria! 👋 Ada yang bisa Ceri-A bantu hari ini? 😊";
    }

    // 2. TANYA KABAR & KEADAAN
    if (q.includes('apa kabar') || q.includes('gimana kabar') || q.includes('sehat') || q.includes('lagi apa') || q.includes('lagi ngapain') || q.includes('kabar kamu') || q.includes('kabarmu')) {
      return "Kabar Ceri-A luar biasa baik dan selalu ceria dong! ✨\n\nSahabat Ceria gimana kabarnya hari ini? Semoga selalu sehat, bahagia, dan harinya menyenangkan yaa. Ada info yang pengen kamu tanyain ke Ceri-A?";
    }

    // 3. CARA DONASI / METODE DONASI
    if (
      (q.includes('cara') || q.includes('gimana') || q.includes('bagaimana') || q.includes('langkah') || q.includes('alur') || q.includes('mau') || q.includes('pengen') || q.includes('ingin') || q.includes('bisa') || q.includes('tata cara') || q.includes('prosedur')) &&
      (q.includes('donasi') || q.includes('transfer') || q.includes('sedekah') || q.includes('infaq') || q.includes('rekening') || q.includes('bayar') || q.includes('nyumbang'))
    ) {
      return "💖 **Cara Menyalurkan Donasi di ACF Eduhub**:\n\n" +
             "MasyaAllah, terima kasih banyak ya Sahabat Ceria atas niat mulianya! Kebaikan kamu sangat berarti buat masa depan anak-anak dhuafa. Caranya gampang banget:\n\n" +
             "1. Buka menu [Donasi](donasi.html) di website ini.\n" +
             "2. Pilih program yang pengen kamu dukung (misal: *Beasiswa Sekolah Juara*, *Nutrisi Siswa*, atau *Fasilitas Belajar*).\n" +
             "3. Masukkan nominal donasi dan isi data diri singkat.\n" +
             "4. Pilih metode pembayaran favoritmu (Transfer BCA, Mandiri, BRI, BSI, Virtual Account, atau scan QRIS via GoPay, OVO, ShopeePay, DANA).\n" +
             "5. Selesaikan pembayaran, dan tanda terima resmi donasi langsung dikirimkan.\n\n" +
             "Mau konfirmasi atau transfer manual? Bisa langsung chat admin WA kami di **+62 851-7979-7661** yaa. Berkah selalu buat kamu! 😊";
    }

    // 4. METODE PEMBAYARAN / REKENING DONASI / BANK
    if (
      q.includes('rekening') || q.includes('no rek') || q.includes('nomor rekening') ||
      ((q.includes('bank') || q.includes('transfer') || q.includes('pembayaran') || q.includes('metode')) && (q.includes('donasi') || q.includes('bca') || q.includes('mandiri') || q.includes('bri') || q.includes('bsi') || q.includes('qris')))
    ) {
      return "💳 **Metode Pembayaran & Rekening Donasi**:\n\n" +
             "Berdonasi di ACF Eduhub praktis banget lho Sahabat Ceria! Kamu bisa pilih cara yang paling nyaman:\n\n" +
             "• **QRIS Instan**: Tinggal scan pakai BCA Mobile, Livin Mandiri, GoPay, OVO, Dana, ShopeePay, atau LinkAja.\n" +
             "• **Transfer Bank**: Tersedia Bank Mandiri, BCA, BRI, dan BSI atas nama **Yayasan Amal Khair Yasmin / ACF Eduhub**.\n" +
             "• **Virtual Account (VA)**: Otomatis terverifikasi saat berdonasi di halaman [Donasi](donasi.html).\n\n" +
             "Butuh bantuan transfer atau konfirmasi kwitansi? Hubungi admin di WhatsApp **+62 851-7979-7661** yaa!";
    }

    // 5. KEAMANAN / LAPORAN AUDIT / WTP
    if (q.includes('aman') || q.includes('terpercaya') || q.includes('audit') || q.includes('wtp') || q.includes('laporan keuangan') || q.includes('transparan') || q.includes('bukti donasi')) {
      return "🛡️ **Donasi Sahabat Ceria 100% Aman & Terpercaya!**\n\n" +
             "Tenang aja ya Sahabat Ceria, ACF Eduhub adalah yayasan resmi berbadan hukum yang sudah berkiprah lebih dari 10 tahun. Laporan keuangan yayasan kami diaudit rutin oleh Kantor Akuntan Publik independen dan berhasil meraih predikat tertinggi **WTP (Wajar Tanpa Pengecualian)** sejak 2024.\n\n" +
             "Setiap rupiah donasi disalurkan tepat sasaran buat operasional sekolah gratis/subsidi, nutrisi siswa, dan fasilitas belajar anak-anak dhuafa.";
    }

    // 6. DONASI UMUM
    if (q === 'donasi' || q.includes('donasi') || q.includes('infaq') || q.includes('sedekah') || q.includes('donatur')) {
      return "💖 **Aksi Kebaikan Bersama ACF Eduhub**:\n\n" +
             "Senang banget lihat kepedulian Sahabat Ceria! Kebaikan kamu adalah alasan ribuan anak-anak prasejahtera bisa terus tersenyum dan bersekolah.\n\n" +
             "Program kebaikan yang bisa kamu dukung nih:\n" +
             "• 🏫 **Beasiswa Binaan Kelas**: Subsidi sekolah anak dhuafa selama satu tahun penuh.\n" +
             "• 🍱 **Gizi & Nutrisi Siswa**: Sarapan sehat bergizi biar anak-anak fokus belajar.\n" +
             "• 📖 **Sarana Belajar & Vokasi**: Perlengkapan sekolah dan alat keterampilan mandiri.\n\n" +
             "Yuk salurkan kebaikanmu dengan mudah lewat menu [Donasi](donasi.html)! ✨";
    }

    // 7. INGIN BERTANYA / BANTU DONG
    if (
      q.includes('mau tanya') || q.includes('tanya dong') || q.includes('mau nanya') ||
      q.includes('nanya dong') || q.includes('bisa tanya') || q.includes('bantu dong') ||
      q.includes('minta tolong') || q.includes('tolong dong') || q === 'tanya' || q === 'nanya' || q === 'bantu' || q === 'info dong' || q === 'mau info'
    ) {
      return "Boleh banget dong Sahabat Ceria! 😊 Silakan tanyakan apa aja yang pengen kamu tahu seputar pendaftaran Sekolah Juara (SD), Sekolah Daya Setara (PKBM), formulir mitra/relawan, program layanan, atau donasi. Ceri-A siap jawabin satu-satu!";
    }

    // 8. BIAYA SEKOLAH JUARA & SEKOLAH DAYA SETARA
    if (q.includes('biaya') || q.includes('bayar') || q.includes('gratis') || q.includes('spp') || q.includes('uang sekolah') || q.includes('uang gedung') || q.includes('tarif')) {
      return "🏫 **Info Biaya Pendidikan (Sekolah Juara & Sekolah Daya Setara)**:\n\n" +
             "Mengenai biaya pendidikan di Sekolah Juara (SD) maupun PKBM Sekolah Daya Setara, biayanya sangat terjangkau ya Sahabat Ceria! 😊\n\n" +
             "Untuk mengetahui rincian lengkap mengenai biaya formulir pendaftaran, uang pangkal, SPP bulanan, maupun informasi program beasiswa di unit kota tujuanmu, Sahabat Ceria bisa langsung chat admin kami via WhatsApp di **+62 851-7979-7661** yaa!";
    }

    // 9. INFO PPDB, DAFTAR, DAN BROSUR SEKOLAH JUARA
    if (
      q.includes('ppdb') ||
      q.includes('spmb') ||
      q.includes('brosur') ||
      ((q.includes('cara') || q.includes('gimana') || q.includes('syarat') || q.includes('langkah') || q.includes('alur') || q.includes('daftar') || q.includes('masuk')) &&
       (q.includes('sekolah') || q.includes('juara') || q.includes('siswa') || q.includes('anak') || q.includes('sd')))
    ) {
      return getSekolahJuaraPpdbReply(raw);
    }

    // 10. CARA JADI MITRA PROGRAM / CSR
    if (
      (q.includes('cara') || q.includes('gimana') || q.includes('syarat') || q.includes('langkah') || q.includes('mau') || q.includes('alur') || q.includes('tata')) &&
      (q.includes('mitra') || q.includes('kerjasama') || q.includes('kolaborasi') || q.includes('csr') || q.includes('sponsor') || q.includes('perusahaan'))
    ) {
      return getMitraProgramReply();
    }

    // 11. CARA JADI RELAWAN (SAHABAT EDUHUB)
    if (
      q.includes('relawan') ||
      q.includes('volunteer') ||
      (q.includes('sahabat') && (q.includes('eduhub') || q.includes('daftar') || q.includes('gabung')))
    ) {
      return getRelawanReply();
    }

    // 12. DAFTAR LOKASI, DAERAH & SEBARAN 10 UNIT SEKOLAH JUARA (SD JUARA)
    if (
      (q.includes('daerah') || q.includes('dimana') || q.includes('di mana') || q.includes('mana saja') || q.includes('mana aja') || q.includes('lokasi') || q.includes('kota') || q.includes('wilayah') || q.includes('tempat') || q.includes('sebaran') || q.includes('cabang') || q.includes('tersebar') || q.includes('alamat') || q.includes('daftar') || q.includes('berapa') || q.includes('da berapa') || q.includes('jumlah') || q.includes('total')) &&
      (q.includes('sekolah') || q.includes('juara') || q.includes('sd'))
    ) {
      return "🏫 **Daftar 10 Unit Sekolah Dasar (SD Juara)**:\n\n" +
             "Fyi nih Sahabat Ceria, Sekolah Juara punya 10 unit yang tersebar di berbagai kota di Indonesia, dan seluruhnya adalah jenjang SD:\n\n" +
             "1. SD Juara Batam\n" +
             "2. SD Juara Cilegon\n" +
             "3. SD Juara Jakarta Barat\n" +
             "4. SD Juara Jakarta Timur\n" +
             "5. SD Juara Jakarta Utara\n" +
             "6. SD Juara Persa Medan\n" +
             "7. SD Juara AL Hikmah Jayapura\n" +
             "8. SD Juara Semarang\n" +
             "9. SD Juara Surabaya\n" +
             "10. SD Juara AL Hakim Tangerang\n\n" +
             "Sahabat Ceria bisa cek info pendaftaran & unduh brosur masing-masing unit di halaman [Sekolah Juara](sekolah-juara.html) yaa!";
    }

    // 12.5 SEBARAN & LOKASI SEKOLAH DAYA SETARA (PKBM CERIA)
    if (
      q.includes('daya setara') ||
      q.includes('pkbm') ||
      (q.includes('setara') && (q.includes('sekolah') || q.includes('bandung') || q.includes('lokasi') || q.includes('cabang')))
    ) {
      if (
        q.includes('bandung') ||
        q.includes('lembang') ||
        q.includes('ngamprah') ||
        q.includes('ujungberung') ||
        q.includes('ujung berung')
      ) {
        return "🏫 **Sekolah Daya Setara di Bandung Raya**:\n\n" +
               "Di wilayah Bandung Raya, Sekolah Daya Setara (PKBM Ceria) memiliki **3 unit/cabang** nih, Sahabat Ceria:\n\n" +
               "1. 📍 **Sekolah Daya Setara Ngamprah** (Kab. Bandung Barat)\n" +
               "2. 📍 **Sekolah Daya Setara Lembang** (Kab. Bandung Barat)\n" +
               "3. 📍 **Sekolah Daya Setara Ujungberung** (Kota Bandung)\n\n" +
               "Ketiga unit ini melayani pendidikan kesetaraan Paket B (setara SMP) dan Paket C (setara SMA) dengan sistem belajar yang fleksibel.\n\n" +
               "Sahabat Ceria juga bisa melihat dokumentasi dan peta sebarannya di halaman [Sekolah Daya Setara](sekolah-daya-setara.html), atau kalau mau info pendaftaran bisa langsung kontak admin di WhatsApp **+62 851-7979-7661** yaa! 😊";
      }

      if (q.includes('sukabumi') || q.includes('cisolok')) {
        return "🏫 **Sekolah Daya Setara di Sukabumi**:\n\n" +
               "Untuk wilayah Sukabumi, unit kami adalah **Sekolah Daya Setara Cisolok** yang melayani program kesetaraan Paket B (setara SMP) dan Paket C (setara SMA).\n\n" +
               "Sahabat Ceria bisa cek info lengkapnya di halaman [Sekolah Daya Setara](sekolah-daya-setara.html) yaa! ✨";
      }

      if (q.includes('indramayu') || q.includes('arahan')) {
        return "🏫 **Sekolah Daya Setara di Indramayu**:\n\n" +
               "Untuk wilayah Indramayu, unit kami adalah **PKBM Ceria Arahan** yang melayani program kesetaraan Paket B (setara SMP) dan Paket C (setara SMA).\n\n" +
               "Sahabat Ceria bisa cek info lengkapnya di halaman [Sekolah Daya Setara](sekolah-daya-setara.html) yaa! ✨";
      }

      if (q.includes('pangandaran') || q.includes('padaherang')) {
        return "🏫 **Sekolah Daya Setara di Pangandaran**:\n\n" +
               "Untuk wilayah Pangandaran, unit kami adalah **PKBM Ceria Padaherang** yang melayani program kesetaraan Paket B (setara SMP) dan Paket C (setara SMA).\n\n" +
               "Sahabat Ceria bisa cek info lengkapnya di halaman [Sekolah Daya Setara](sekolah-daya-setara.html) yaa! ✨";
      }

      if (q.includes('jayapura') || q.includes('papua')) {
        return "🏫 **Sekolah Daya Setara di Jayapura**:\n\n" +
               "Untuk wilayah Jayapura (Papua), unit kami adalah **Sekolah Daya Setara Jayapura** yang melayani program kesetaraan Paket B (setara SMP) dan Paket C (setara SMA).\n\n" +
               "Sahabat Ceria bisa cek info lengkapnya di halaman [Sekolah Daya Setara](sekolah-daya-setara.html) yaa! ✨";
      }

      if (
        q.includes('dimana') ||
        q.includes('di mana') ||
        q.includes('lokasi') ||
        q.includes('cabang') ||
        q.includes('daerah') ||
        q.includes('wilayah') ||
        q.includes('sebaran') ||
        q.includes('kota') ||
        q.includes('berapa') ||
        q.includes('da berapa') ||
        q.includes('jumlah') ||
        q.includes('total') ||
        q.includes('titik') ||
        q.includes('mana aja') ||
        q.includes('mana saja')
      ) {
        return "🗺️ **Peta Sebaran 7 Unit Sekolah Daya Setara (PKBM Ceria)**:\n\n" +
               "Sekolah Daya Setara hadir di **7 titik/unit** di Indonesia untuk memperluas akses pendidikan kesetaraan Paket B dan Paket C nih, Sahabat Ceria:\n\n" +
               "• **Bandung Raya (3 Unit)**:\n" +
               "  1. 📍 **Sekolah Daya Setara Ngamprah** (Kab. Bandung Barat)\n" +
               "  2. 📍 **Sekolah Daya Setara Lembang** (Kab. Bandung Barat)\n" +
               "  3. 📍 **Sekolah Daya Setara Ujungberung** (Kota Bandung)\n\n" +
               "• **Sukabumi (1 Unit)**:\n" +
               "  4. 📍 **Sekolah Daya Setara Cisolok**\n\n" +
               "• **Indramayu (1 Unit)**:\n" +
               "  5. 📍 **PKBM Ceria Arahan**\n\n" +
               "• **Pangandaran (1 Unit)**:\n" +
               "  6. 📍 **PKBM Ceria Padaherang**\n\n" +
               "• **Jayapura (1 Unit)**:\n" +
               "  7. 📍 **Sekolah Daya Setara Jayapura**\n\n" +
               "Semua unit siap memfasilitasi Paket B (setara SMP) dan Paket C (setara SMA). Info lengkapnya bisa dicek di halaman [Sekolah Daya Setara](sekolah-daya-setara.html) yaa! ✨";
      }
    }

    // 13. KOTA TERTENTU (Bandung, Jakarta, Batam, dll)
    if (q.includes('bandung')) {
      return "📍 Buat Sahabat Ceria yang ada di Bandung, **Kantor Pusat ACF Eduhub** beralamat di:\n\n" +
             "🏢 **Alamat**: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275\n" +
             "🗺️ **Google Maps**: [Buka di Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA)\n" +
             "📞 **WhatsApp**: +62 851-7979-7661\n\n" +
             "Selain kantor pusat, di Bandung Raya kami juga memiliki 3 unit **Sekolah Daya Setara (PKBM Ceria)** yaitu di Ngamprah, Lembang, dan Ujungberung lho! Ada yang bisa Ceri-A bantu? 😊";
    }
    if (q.includes('jakarta')) {
      return "🏫 Di wilayah DKI Jakarta ada 3 unit SD Juara nih Sahabat Ceria:\n• **SD Juara Jakarta Barat**\n• **SD Juara Jakarta Timur**\n• **SD Juara Jakarta Utara**\n\nKamu bisa langsung daftar atau unduh brosurnya di menu [Sekolah Juara](sekolah-juara.html)!";
    }

    // 14.5 UNIT PENDIDIKAN ACF EDUHUB
    if (q === 'unit pendidikan' || q.includes('unit pendidikan') || q === 'sekolah acf' || q === 'unit sekolah' || q === 'unit') {
      return "🏫 **3 Pilar Unit Pendidikan ACF Eduhub**:\n\n" +
             "ACF Eduhub mengelola 3 unit pendidikan utama yang menjangkau kebutuhan pendidikan Indonesia:\n\n" +
             "1. 🏆 **Sekolah Juara (SD)**\n" +
             "   Jaringan 10 unit Sekolah Dasar formal berkarakter islami (*Kurikulum Langit*, tahfidz & kepemimpinan) bagi anak-anak Indonesia dengan biaya terjangkau.\n" +
             "   🔗 Pelajari lebih lanjut: [Sekolah Juara](sekolah-juara.html)\n\n" +
             "2. 📖 **Sekolah Daya Setara (PKBM)**\n" +
             "   7 unit Pusat Kegiatan Belajar Masyarakat non-formal di berbagai wilayah (Bandung Raya, Sukabumi, Indramayu, Pangandaran, Jayapura) untuk jenjang kesetaraan **Paket B (setara SMP)** dan **Paket C (setara SMA)** dengan biaya terjangkau.\n" +
             "   🔗 Pelajari lebih lanjut: [Sekolah Daya Setara](sekolah-daya-setara.html)\n\n" +
             "3. 👩‍🏫 **Guruverse.ID**\n" +
             "   Platform digital pengembangan kompetensi dan pelatihan pedagogik modern bagi lebih dari 2.000+ guru di seluruh Indonesia.\n" +
             "   🔗 Pelajari lebih lanjut: [Guruverse.ID](https://www.guruverse.id/)\n\n" +
             "Sahabat Ceria juga bisa membaca ulasan lengkap seluruh unit di halaman [Unit Pendidikan](unit-pendidikan.html) yaa! ✨";
    }

    // 14. JENJANG PENDIDIKAN
    if (
      (q.includes('jenjang') || q.includes('tingkat') || q.includes('smp') || q.includes('smk') || q.includes('sma') || q.includes('kelas') || q.includes('hanya sd') || q.includes('cuma sd')) &&
      (q.includes('sekolah') || q.includes('juara') || q.includes('pendidikan'))
    ) {
      return "ℹ️ **Jenjang Pendidikan di Sekolah Juara**:\n\n" +
             "Perlu diingat ya Sahabat Ceria, Sekolah Juara **HANYA ada jenjang Sekolah Dasar (SD)** yaitu 10 unit SD Juara.\n\n" +
             "Di Sekolah Juara **tidak ada jenjang SMP maupun SMA/SMK**. Tapi kalau Sahabat Ceria butuh pendidikan kesetaraan lanjutan (setara SMP/Paket B dan setara SMA/Paket C), ACF Eduhub memfasilitasinya lewat unit **PKBM Sekolah Daya Setara**!";
    }

    // 15. APA ITU SEKOLAH JUARA
    if (q === 'sekolah juara' || q === 'sd juara' || ((q.includes('sekolah juara') || q.includes('sd juara') || q.includes('juara')) && (q.includes('apa') || q.includes('tentang') || q.includes('maksud') || q.includes('profil') || q.includes('penjelasan') || q.includes('definisi') || q.includes('arti') || q.includes('info') || q.includes('informasi')))) {
      return "🏆 **Mengenal Sekolah Juara**:\n\n" +
             "Sekolah Juara adalah jaringan 10 unit **Sekolah Dasar (SD Juara)** binaan ACF Eduhub yang mendidik generasi berprestasi dan berakhlak mulia.\n\n" +
             "Di sini kurikulum nasional dipadukan dengan pembinaan karakter islami lewat Kurikulum Langit, kepemimpinan (*leadership*), kewirausahaan cilik, dan hafalan Al-Qur'an (tahfidz). Keren kan, Sahabat Ceria?";
    }

    // 16. APA ITU SEKOLAH DAYA SETARA / PKBM
    if (q.includes('daya setara') || q.includes('pkbm') || q.includes('kejar paket') || q.includes('paket c') || q.includes('paket b') || q.includes('kesetaraan')) {
      return "📖 **Mengenal Sekolah Daya Setara (PKBM)**:\n\n" +
             "Sekolah Daya Setara adalah 7 unit Pusat Kegiatan Belajar Masyarakat (PKBM) non-formal binaan ACF Eduhub buat jenjang **Paket B (setara SMP)** dan **Paket C (setara SMA)** dengan biaya terjangkau.\n\n" +
             "Sekolah Daya Setara tersebar di 7 titik di Indonesia, yaitu **Bandung Raya (Ngamprah, Lembang, Ujungberung)**, Sukabumi (Cisolok), Indramayu (Arahan), Pangandaran (Padaherang), dan Jayapura.\n\n" +
             "Program ini hadir buat ngebantu anak-anak putus sekolah dan masyarakat umum biar bisa dapet ijazah resmi negara lho, Sahabat Ceria! Info selengkapnya ada di menu [Sekolah Daya Setara](sekolah-daya-setara.html) yaa!";
    }

    // 17. APA ITU GURUVERSE.ID
    if (q.includes('guruverse') || (q.includes('guru') && (q.includes('pelatihan') || q.includes('training') || q.includes('kompetensi')))) {
      return "👩‍🏫 **Mengenal Guruverse.ID**:\n\n" +
             "Guruverse.ID adalah platform keren dari ACF Eduhub buat ningkatin kapasitas para guru di seluruh Indonesia! Sampai sekarang udah ada lebih dari **2.000+ guru** yang ikut pelatihan metode belajar kreatif, teknologi kelas, dan pedagogik modern bareng kami, Sahabat Ceria.";
    }

    // 18. PROGRAM LAYANAN ACF EDUHUB
    if (q.includes('program layanan') || q.includes('layanan acf') || q.includes('pilar program') || q.includes('7 program') || q === 'program') {
      return formatDynamicProgramsReply();
    }

    // 19. BEASISWA & DHUAFA
    if (q.includes('beasiswa') || q.includes('dhuafa') || q.includes('yatim') || q.includes('keringanan')) {
      return "🎓 **Program Beasiswa ACF Eduhub**:\n\n" +
             "Kabar baik buat Sahabat Ceria! ACF Eduhub punya program subsidi dan beasiswa khusus bagi anak-anak yatim dan keluarga prasejahtera berprestasi di Sekolah Juara maupun PKBM Daya Setara.\n\n" +
             "Buat kepoin kuota beasiswa di unit kota tujuanmu, langsung hubungi admin WA kami di **+62 851-7979-7661** yaa!";
    }

    // 20. LOKASI & ALAMAT KANTOR
    if (q.includes('alamat') || q.includes('lokasi') || q.includes('kantor') || q.includes('pusat') || q.includes('dimana') || q.includes('di mana')) {
      return "📍 **Alamat Kantor Pusat ACF Eduhub**:\n\n" +
             "🏢 **Kantor Pusat**: Jl. Jati Mulya No.9, Gumuruh, Kec. Batununggal, Kota Bandung, Jawa Barat 40275\n\n" +
             "🗺️ **Google Maps**: [Buka di Google Maps](https://maps.app.goo.gl/GZM6nCS82CcettDcA)\n" +
             "📞 **WhatsApp / Telepon**: +62 851-7979-7661\n" +
             "✉️ **Email**: welcome@acf.or.id\n\n" +
             "Informasi alamat ini juga tertera di footer website kami ya, Sahabat Ceria. Kalau kamu lagi di Bandung dan mau bersilaturahmi langsung, pintu kami selalu terbuka lebar! 😊";
    }

    // 21. KONTAK RESMI & SOSIAL MEDIA
    if (q.includes('kontak') || q.includes('telepon') || q.includes('wa') || q.includes('whatsapp') || q.includes('email') || q.includes('admin') || q.includes('hubungi') || q.includes('nomor') || q.includes('instagram') || q.includes('youtube')) {
      return "📞 **Kontak Resmi ACF Eduhub**:\n\n" +
             "Sahabat Ceria bisa menghubungi tim kami kapan aja lewat saluran berikut:\n\n" +
             "• **WhatsApp / Telepon**: +62 851-7979-7661 (ada tombol hijau WA di pojok kiri bawah layar)\n" +
             "• **Email**: welcome@acf.or.id\n" +
             "• **Instagram**: @acf.eduhub\n" +
             "• **YouTube**: JUARA TV\n" +
             "• **Website**: www.acf.or.id\n\n" +
             "Kami siap menyapa dan melayani kamu di jam operasional kerja yaa!";
    }

    // 22. TENTANG YAYASAN ACF EDUHUB
    if (q.includes('apa itu acf') || q.includes('tentang acf') || q.includes('profil acf') || q.includes('yayasan') || q.includes('sejarah') || q.includes('visi') || q.includes('misi')) {
      return "🏫 **Tentang ACF Eduhub**:\n\n" +
             "ACF Eduhub (Yayasan Amal Khair Yasmin) adalah yayasan sosial pendidikan yang udah lebih dari 10 tahun berdedikasi memutus rantai kemiskinan lewat pendidikan berkualitas buat keluarga prasejahtera.\n\n" +
             "• **17 Unit Pendidikan Aktif** (10 SD Juara + 7 PKBM Daya Setara)\n" +
             "• **1.812+ Siswa Terdampak** langsung subsidi beasiswa\n" +
             "• **2.000+ Guru Terlatih** lewat program Guruverse.ID\n" +
             "• **Opini WTP** Audit Keuangan Akuntabel sejak 2024.\n\n" +
             "Senang banget bisa berbagi cerita ini sama Sahabat Ceria! ✨";
    }

    // 23. ARTIKEL & KABAR TERKINI
    if (
      q.includes('artikel') ||
      q.includes('berita') ||
      q.includes('liputan') ||
      q.includes('publikasi') ||
      q === 'kabar' ||
      (q.includes('kabar') && !q.includes('apa kabar') && !q.includes('gimana kabar') && !q.includes('kabar baik') && !q.includes('kabar mu') && !q.includes('kabarmu'))
    ) {
      return formatDynamicArticlesReply();
    }

    // 24. UCAPAN TERIMA KASIH & APRESIASI
    if (q.includes('terima kasih') || q.includes('makasih') || q.includes('thanks') || q.includes('nuhun') || q.includes('tengkyu') || q.includes('syukron') || q.includes('thank you')) {
      return "Sama-sama Sahabat Ceria! Senang banget bisa ngebantu kamu hari ini. 😊 Semoga harimu selalu menyenangkan dan penuh berkah ya! Kalau butuh info apa-apa lagi, panggil Ceri-A kapan aja yaa!";
    }

    // 25. PUJIAN & PERCAKAPAN POSITIF
    if (q.includes('pintar') || q.includes('keren') || q.includes('hebat') || q.includes('bagus') || q.includes('lucu') || q.includes('cantik') || q.includes('top') || q.includes('mantap')) {
      return "Wahh, makasih banyak yaa atas pujiannya Sahabat Ceria! Jadi makin semangat nih nemenin kamu. 😄 Ada yang pengen kamu tanyain lagi seputar ACF Eduhub?";
    }

    // 26. AFIRMASI
    if (q.match(/^(oke+|ok|siap|baik|mantap|sip|yoi|keren|siip)(\s|[!.,?~]|$)/i) || q === 'oke' || q === 'ok' || q === 'siap') {
      return "Siaap Sahabat Ceria! Senang bisa nemenin kamu di website ini. Kalau ada yang bikin penasaran lagi, langsung chat Ceri-A yaa! ✨";
    }

    // 27. HUMOR & SANTAI
    if (q.includes('wkwk') || q.includes('haha') || q.includes('hehe') || q.includes('xixi') || q.includes('canda') || q.includes('bercanda') || q.includes('gabut')) {
      return "Hehe! Senang bisa ngobrol santai sama Sahabat Ceria. 😄 Selain asyik diajak ngobrol, Ceri-A juga jago lho cariin info soal sekolah, donasi, atau relawan. Ada yang pengen kamu kepoin?";
    }

    // 28. KELUHAN / BINGUNG
    if (q.includes('bingung') || q.includes('ga paham') || q.includes('gak paham') || q.includes('ga ngerti') || q.includes('gak ngerti') || q.includes('pusing') || q.includes('ribet')) {
      return "Tenang aja ya Sahabat Ceria, jangan bingung-bingung. Ceri-A bantu pelan-pelan kok! 😊 Kamu bisa klik tombol menu cepat di bawah ini, atau ceritain bagian mana yang pengen Ceri-A jelasin lagi?";
    }

    // 29. SIAPA KAMU / CERI-A
    if (q.includes('siapa') || q.includes('nama') || q.includes('bot') || q.includes('cherry') || q.includes('robot') || q.includes('ai')) {
      return "Halo Sahabat Ceria! 😊 Kenalin, aku **Ceri-A**, asisten virtual AI resmi yang ceria dan ramah dari **ACF Eduhub**! Warna kebanggaanku ungu dan kuning emas khas ACF. Tugas Ceri-A ngebantuin kamu cari info soal Sekolah Juara, donasi beasiswa, kegiatan relawan, dan kontak kami.";
    }

    // 30. PERTANYAAN DI LUAR KONTEKS / NGACO / JOKES / PESAN MAKANAN ATAU BARANG (OUT-OF-SCOPE)
    if (
      q.includes('beli') || q.includes('jual') || q.includes('esteh') || q.includes('es teh') ||
      q.includes('teh') || q.includes('kopi') || q.includes('makan') || q.includes('minum') ||
      q.includes('gofood') || q.includes('shopee') || q.includes('pulsa') || q.includes('game') ||
      q.includes('baju') || q.includes('motor') || q.includes('mobil') || q.includes('laundry') ||
      q.includes('pacar') || q.includes('jodoh') || q.includes('cuaca')
    ) {
      return "Waduh hehe, maaf ya Sahabat Ceria, di sini Ceri-A belum jualan atau melayani hal itu nih! 😄\n\n" +
             "Sebagai asisten AI resmi yayasan **ACF Eduhub**, Ceri-A khusus melayani informasi seputar:\n" +
             "• 🏫 **Sekolah Juara (SD)** & **Sekolah Daya Setara (PKBM)**\n" +
             "• 🎓 **Program Beasiswa & Layanan Pendidikan**\n" +
             "• 💖 **Donasi**, 🙋‍♀️ **Relawan**, & 🤝 **Kemitraan CSR**\n\n" +
             "Mau kepoin program kami, atau mau langsung ngobrol sama admin via WhatsApp di **+62 851-7979-7661**? 😊";
    }

    // 31. PERTANYAAN DI LUAR KONTEKS YANG TIDAK DIKENALI (TANDA TANYA)
    if (q.includes('?')) {
      return "Maaf ya Sahabat Ceria, Ceri-A belum punya informasi spesifik tentang hal itu nih. 😊\n\n" +
             "Sebagai asisten AI **ACF Eduhub**, Ceri-A siap bantu seputar info pendaftaran sekolah (SD Juara & PKBM Daya Setara), program beasiswa, donasi, relawan, atau kemitraan.\n\n" +
             "Kalau ada pertanyaan lain atau ingin dibantu langsung oleh tim kami, yuk chat WhatsApp admin di **+62 851-7979-7661** yaa! ✨";
    }

    // 31. DEFAULT NATURAL NYAMBUNG
    return "Terima kasih udah nyapa Ceri-A ya, Sahabat Ceria! 😊\n\n" +
           "Biar makin gampang, kamu bisa pilih topik yang pengen kamu ketahui nih:\n\n" +
           "• 🏫 **Unit Pendidikan**: Sekolah Juara (SD), Sekolah Daya Setara (PKBM), & Guruverse.ID\n" +
           "• 📚 **Program Layanan**: 7 program pendidikan unggulan yayasan\n" +
           "• 🙋‍♀️ **Jadi Relawan**: Gabung bareng komunitas Sahabat Eduhub\n" +
           "• 💖 **Cara Donasi**: Rekening transfer & QRIS resmi yayasan\n" +
           "• 📍 **Kontak & Lokasi**: WhatsApp admin & alamat kantor pusat\n\n" +
           "Atau kamu juga bisa langsung ngobrol santai sama admin via WhatsApp di **+62 851-7979-7661**! ✨";
  }

  // Deteksi pesan cepat (Sapaan & Quick Chips) agar tidak perlu menunggu lama (loading instan 220ms)
  function getInstantLocalReply(query) {
    const raw = (query || '').trim();
    const q = raw.toLowerCase();
    const activeLang = getCurrentChatLanguage(query);
    if (activeLang === 'en') {
      if (
        q.includes('mitra') || q.includes('csr') || q.includes('sponsor') || q.includes('partner') || q.includes('collaboration') ||
        ((q.includes('form') || q.includes('apply') || q.includes('how to')) && (q.includes('partner') || q.includes('company')))
      ) {
        return getMitraProgramReplyEn();
      }
      if (q.includes('relawan') || q.includes('volunteer') || (q.includes('sahabat') && q.includes('eduhub'))) {
        return getRelawanReplyEn();
      }
      const greetingsEn = ['hello', 'hi', 'hey', 'good morning', 'good afternoon', 'good evening', 'hiya', 'sup', 'yo', 'greetings', 'cherry', 'ceri-a'];
      if (
        !q.includes('?') &&
        !q.match(/\b(who|what|why|how|when|where|cost|fee|donate|volunteer|partner|school|program)\b/i) &&
        (greetingsEn.includes(q) || q.match(/^(hello+|hi+|hey+|good\s*(morning|afternoon|evening)|hiya+)[\s!.,~]*$/i))
      ) {
        return "Hello Cheerful Friend! 👋 How can Ceri-A help you today? 😊";
      }
      if (q === 'how to donate' || q.includes('how to donate')) {
        return getLocalKnowledgeReplyEn('how to donate');
      }
      if (q === 'education units' || q.includes('education units')) {
        return getLocalKnowledgeReplyEn('education units');
      }
      if (q === 'service programs' || q.includes('service programs')) {
        return formatDynamicProgramsReplyEn();
      }
      if (q === 'news and articles' || q.includes('news and articles') || q === 'news & articles') {
        return formatDynamicArticlesReplyEn();
      }
      if (q === 'become a partner' || q.includes('become a partner')) {
        return getMitraProgramReplyEn();
      }
      if (q === 'become a volunteer' || q.includes('become a volunteer')) {
        return getRelawanReplyEn();
      }
      if (q === 'office address and contact' || q.includes('office address and contact') || q.includes('address & contact')) {
        return getLocalKnowledgeReplyEn('address');
      }
    }


    // 0.1 Quick Instant Matching for Mitra Forms & CSR (PRIORITAS TINGGI)
    if (
      q.includes('mitra') || q.includes('kemitraan') || q.includes('csr') || q.includes('sponsor') ||
      ((q.includes('form') || q.includes('formulir') || q.includes('daftar') || q.includes('cara') || q.includes('gimana') || q.includes('mau') || q.includes('tanya') || q.includes('nanya') || q.includes('info')) &&
       (q.includes('kerjasama') || q.includes('kerja sama') || q.includes('kolaborasi') || q.includes('perusahaan')))
    ) {
      return getMitraProgramReply();
    }

    // 0.2 Quick Instant Matching for Relawan Forms (PRIORITAS TINGGI)
    if (
      q.includes('relawan') ||
      q.includes('volunteer') ||
      (q.includes('sahabat') && (q.includes('eduhub') || q.includes('daftar') || q.includes('gabung') || q.includes('form') || q.includes('formulir')))
    ) {
      return getRelawanReply();
    }

    // 1. Sapaan murni instan (HANYA jika pesan murni sapaan tanpa pertanyaan)
    const greetingsList = [
      'halo', 'hallo', 'hai', 'hi', 'hey', 'hei', 'uy', 'ui', 'oy', 'oi', 'woy', 'woi',
      'yoo', 'yo', 'bro', 'sis', 'min', 'mimin', 'admin', 'p', 'ping', 'tes', 'test', 'cek',
      'assalamualaikum', 'assalamu alaikum', 'sampurasun', 'punten', 'permisi', 'misi',
      'pagi', 'siang', 'sore', 'malam', 'selamat pagi', 'selamat siang', 'selamat sore', 'selamat malam',
      'ceri-a', 'ceri a', 'ceri', 'hai ceri-a', 'halo ceri-a', 'cherry', 'hai cherry', 'halo cherry', 'hei cherry', 'kuy', 'lur', 'gan', 'kak', 'kak admin'
    ];
    if (
      !q.includes('?') &&
      !q.match(/\b(siapa|apa|kenapa|mengapa|bagaimana|gimana|kapan|dimana|di mana|berapa|tanya|nanya|bantu|biaya|daftar|program|sekolah|mitra|relawan|donasi)\b/i) &&
      (
        greetingsList.includes(q) ||
        q.match(/^(halo+|hallo+|hai+|hey+|hei+|hi+|uy+|ui+|oy+|woy+|woi+|oi+|yo+|p+|ping|tes|test|ceri-a|ceri|assalamu['`]?alaikum|selamat\s*(pagi|siang|sore|malam)|sampurasun|punten|permisi)[\s!.,~]*$/i)
      )
    ) {
      return "Halo Sahabat Ceria! 👋 Ada yang bisa Ceri-A bantu hari ini? 😊";
    }

    // Quick chips matching
    if (q === 'cara donasi' || q.includes('cara donasi') || q === 'metode donasi' || q === 'rekening donasi') {
      return getLocalKnowledgeReply('cara donasi');
    }
    if (q === 'unit pendidikan' || q.includes('unit pendidikan') || q === 'sekolah acf' || q === 'unit sekolah') {
      return getLocalKnowledgeReply('unit pendidikan');
    }
    if (q === 'informasi sekolah juara' || q === 'info sekolah juara') {
      return getLocalKnowledgeReply('sekolah juara');
    }
    if (q === 'sekolah daya setara') {
      return getLocalKnowledgeReply('daya setara');
    }
    if (q === 'guruverse' || q === 'guruverse.id') {
      return getLocalKnowledgeReply('guruverse');
    }
    if (
      q === 'program layanan' ||
      q.includes('program layanan') ||
      (q.includes('program') && (q.includes('layanan') || q.includes('apa aja') || q.includes('apa saja') || q.includes('di acf') || q.includes('ada apa') || q.includes('daftar program') || q.includes('7 program') || q.includes('pilar')))
    ) {
      return formatDynamicProgramsReply();
    }
    if (q === 'artikel dan kabar terbaru' || q === 'artikel & kabar') {
      return formatDynamicArticlesReply();
    }
    if (q === 'cara jadi mitra csr' || q === 'jadi mitra') {
      return getLocalKnowledgeReply('mitra');
    }
    if (q === 'cara jadi relawan' || q === 'jadi relawan') {
      return getLocalKnowledgeReply('relawan');
    }
    if (
      q === 'lokasi kantor dan kontak wa' ||
      q === 'alamat & kontak' ||
      q === 'kantor acf' ||
      q === 'alamat kantor' ||
      q === 'lokasi kantor' ||
      q === 'alamat acf' ||
      q.includes('alamat kantor') ||
      q.includes('kantor acf') ||
      q.includes('lokasi kantor acf') ||
      (q.includes('kantor') && (q.includes('dimana') || q.includes('di mana') || q.includes('mana')))
    ) {
      return getLocalKnowledgeReply('alamat');
    }

    return null;
  }

  // Escape HTML helper
  function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
  }

  // Markdown Formatter (Bold, Italic, Links, Bullet Lists, Numbered Lists)
  function formatMarkdown(text) {
    if (!text) return '';
    let html = escapeHtml(text);

    // Bold **text**
    html = html.replace(/\*\*(.*?)\*\*/g, '<strong>$1</strong>');

    // Italic *text*
    html = html.replace(/\*(.*?)\*/g, '<em>$1</em>');

    // Markdown Links [title](url)
    html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<a href="$2" class="cherry-inline-link" target="_blank" rel="noopener noreferrer">$1</a>');

    // Format newlines into paragraphs and lists
    const lines = html.split('\n');
    let inList = false;
    let listType = '';
    let result = [];

    lines.forEach(line => {
      const trimmed = line.trim();
      const bulletMatch = trimmed.match(/^[•\-*]\s+(.*)$/);
      const numberMatch = trimmed.match(/^(\d+)\.\s+(.*)$/);

      if (bulletMatch) {
        if (!inList || listType !== 'ul') {
          if (inList) result.push(`</${listType}>`);
          result.push('<ul class="cherry-list">');
          inList = true;
          listType = 'ul';
        }
        result.push(`<li>${bulletMatch[1]}</li>`);
      } else if (numberMatch) {
        if (!inList || listType !== 'ol') {
          if (inList) result.push(`</${listType}>`);
          result.push('<ol class="cherry-list numbered">');
          inList = true;
          listType = 'ol';
        }
        result.push(`<li>${numberMatch[2]}</li>`);
      } else {
        if (inList) {
          result.push(`</${listType}>`);
          inList = false;
          listType = '';
        }
        if (trimmed.length > 0) {
          result.push(`<p>${trimmed}</p>`);
        }
      }
    });

    if (inList) {
      result.push(`</${listType}>`);
    }

    let finalHtml = result.join('');
    // Protect Ceri-A name from being translated to 'Cheerful'
    finalHtml = finalHtml.replace(/\bCeri-A\b/g, '<span class="notranslate" translate="no">Ceri-A</span>');
    return finalHtml;
  }

  // Build Floating UI & Modal Window
  function initChatbotUI() {
    if (document.getElementById('cherryChatbotRoot')) return;

    // Path ke ikon resmi Ceri-A (mendukung clean URL /acf/... dan path lokal)
    const ceriAIconSrc = window.ACF_FRONTEND_PATH
      ? `${window.ACF_FRONTEND_PATH}/assets/icon chatbot/Ceri-A.png?v=2`
      : ((window.location.pathname.includes('/html/'))
          ? '../assets/icon chatbot/Ceri-A.png?v=2'
          : 'assets/icon chatbot/Ceri-A.png?v=2');

    const root = document.createElement('div');
    root.id = 'cherryChatbotRoot';
    root.className = 'cherry-chatbot-container';

    const savedSize = localStorage.getItem(STORAGE_SIZE_KEY) || 'size-m';
    const activeLang = getCurrentLang();
    const isEn = (activeLang === 'en');


    root.innerHTML = `
      <!-- Mobile Backdrop Overlay -->
      <div class="cherry-backdrop" id="cherryBackdrop" aria-hidden="true"></div>

      <!-- Floating Trigger Button (div role=button untuk mencegah scrollbar internal browser) -->
      <div class="cherry-trigger-btn notranslate" translate="no" id="cherryTriggerBtn" role="button" tabindex="0" aria-label="Buka Chat AI Ceri-A" title="Tanya Ceri-A AI">
        <!-- Chat Icon (Ceri-A Mascot) -->
        <span class="cherry-btn-icon icon-chat">
          <img src="${ceriAIconSrc}" alt="Ceri-A AI" class="cherry-trigger-img" />
        </span>
        <!-- Close Icon -->
        <span class="cherry-btn-icon icon-close">
          <svg viewBox="0 0 24 24" width="26" height="26" fill="none" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round">
            <line x1="18" y1="6" x2="6" y2="18"></line>
            <line x1="6" y1="6" x2="18" y2="18"></line>
          </svg>
        </span>
      </div>

      <!-- Chat Modal Window -->
      <div class="cherry-chat-window ${savedSize}" id="cherryChatWindow" role="dialog" aria-modal="true" aria-label="Jendela Chat Ceri-A">
        <!-- Header -->
        <div class="cherry-header cherry-chat-header">
          <div class="cherry-header-left">
            <div class="cherry-header-avatar">
              <img src="${ceriAIconSrc}" alt="Ceri-A AI" class="cherry-avatar-img" />
            </div>
            <div class="cherry-header-meta">
              <div class="cherry-header-title notranslate" translate="no">
                <span class="cherry-name notranslate" translate="no">Ceri-A</span>
                <span class="cherry-badge-acf notranslate" translate="no">ACF AI</span>
              </div>
              <div class="cherry-header-sub">AI Assistant</div>
            </div>
          </div>

          <div class="cherry-header-actions">
            <!-- Size Toggle (S, M, L) -->
            <div class="cherry-size-switcher cherry-size-toggle" title="Ubah Ukuran Jendela Chat">
              <button type="button" class="cherry-size-btn ${savedSize === 'size-s' ? 'active' : ''}" data-size="size-s">S</button>
              <button type="button" class="cherry-size-btn ${savedSize === 'size-m' ? 'active' : ''}" data-size="size-m">M</button>
              <button type="button" class="cherry-size-btn ${savedSize === 'size-l' ? 'active' : ''}" data-size="size-l">L</button>
            </div>

            <!-- Close Window Button -->
            <button type="button" class="cherry-close-btn cherry-minimize-btn" id="cherryCloseBtn" aria-label="Tutup Chat" title="Tutup Chat">
              <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
              </svg>
            </button>
          </div>
        </div>

        <!-- Chat Body (Messages Stream) -->
        <div class="cherry-body" id="cherryBody">
          <!-- Initial Welcome Message from Cherry -->
          <div class="cherry-msg-row bot">
            <div class="cherry-msg-avatar">
              <img src="${ceriAIconSrc}" alt="Ceri-A" class="cherry-avatar-img" />
            </div>
            <div class="cherry-bubble">
              ${isEn ? `
                <p>Hello <strong>Cheerful Friend</strong>! 👋 So glad to meet you. I'm <strong class="notranslate" translate="no">Ceri-A</strong>, the official AI assistant of <strong>ACF Eduhub</strong>.</p>
                <p><span class="notranslate" translate="no">Ceri-A</span> is ready to help you with:</p>
                <ul class="cherry-list">
                  <li>💖 <strong>How & Where to Donate</strong></li>
                  <li>🏫 <strong>Education Units</strong>: Sekolah Juara (Elementary), Sekolah Daya Setara (PKBM Package B & C), & Guruverse.ID</li>
                  <li>📚 <strong>Service Programs</strong>: ACF Eduhub Flagship Educational Initiatives</li>
                  <li>🤝 <strong>CSR Partnerships</strong>: Program & Corporate Collaboration</li>
                  <li>🙋‍♀️ <strong>Become a Volunteer</strong>: Join Sahabat Eduhub</li>
                  <li>📰 <strong>News & Articles</strong>: Educational Updates & Recent Stories</li>
                  <li>📍 <strong>Office Address & WhatsApp Contact</strong></li>
                </ul>
                <p>Is there anything you'd like to ask <span class="notranslate" translate="no">Ceri-A</span> today? Click a quick option below or type your question directly! 😊✨</p>
                <span class="cherry-msg-time">Just now</span>
              ` : `
                <p>Halo <strong>Sahabat Ceria</strong>! 👋 Senang banget bisa ketemu kamu. Kenalin, aku <strong class="notranslate" translate="no">Ceri-A</strong>, asisten AI resmi dari <strong>ACF Eduhub</strong>.</p>
                <p><span class="notranslate" translate="no">Ceri-A</span> siap nemenin dan bantu kamu cari info seputar:</p>
                <ul class="cherry-list">
                  <li>💖 <strong>Cara & Metode Donasi</strong></li>
                  <li>🏫 <strong>Unit Pendidikan</strong>: Sekolah Juara (SD), Sekolah Daya Setara (PKBM Paket B & C), & Guruverse.ID</li>
                  <li>📚 <strong>Program Layanan</strong>: Inisiatif Pendidikan ACF Eduhub</li>
                  <li>🤝 <strong>Kemitraan CSR</strong>: Kolaborasi Program & Perusahaan</li>
                  <li>🙋‍♀️ <strong>Jadi Relawan</strong>: Gabung Sahabat Eduhub</li>
                  <li>📰 <strong>Artikel & Kabar</strong>: Kabar Edukasi & Kegiatan Terkini</li>
                  <li>📍 <strong>Alamat & Kontak WhatsApp Admin</strong></li>
                </ul>
                <p>Ada yang lagi pengen kamu tanyain ke <span class="notranslate" translate="no">Ceri-A</span> hari ini? Klik pilihan cepat di bawah atau langsung ketik chat apa aja yaa! 😊✨</p>
                <span class="cherry-msg-time">Sekarang</span>
              `}
            </div>
          </div>
        </div>

        <!-- Quick Action Chips Slider -->
        <div class="cherry-quick-chips-wrapper" id="cherryChipsWrapper">
          <button type="button" class="cherry-chips-nav prev" id="cherryChipsPrev" aria-label="Slide ke kiri" title="Geser ke kiri">
            <svg viewBox="0 0 24 24"><path d="M15 18l-6-6 6-6"/></svg>
          </button>
          <div class="cherry-quick-chips" id="cherryQuickChips" role="region" aria-label="Menu Cepat Rekomendasi">
            ${isEn ? `
              <button type="button" class="cherry-chip" data-query="how to donate">💖 How to Donate</button>
              <button type="button" class="cherry-chip" data-query="education units">🏫 Education Units</button>
              <button type="button" class="cherry-chip" data-query="service programs">📚 Service Programs</button>
              <button type="button" class="cherry-chip" data-query="news and articles">📰 News & Articles</button>
              <button type="button" class="cherry-chip" data-query="become a partner">🤝 Become a Partner</button>
              <button type="button" class="cherry-chip" data-query="become a volunteer">🙋‍♀️ Become a Volunteer</button>
              <button type="button" class="cherry-chip" data-query="office address and contact">📍 Address & Contact</button>
            ` : `
              <button type="button" class="cherry-chip" data-query="cara donasi">💖 Cara Donasi</button>
              <button type="button" class="cherry-chip" data-query="unit pendidikan">🏫 Unit Pendidikan</button>
              <button type="button" class="cherry-chip" data-query="program layanan">📚 Program Layanan</button>
              <button type="button" class="cherry-chip" data-query="artikel dan kabar terbaru">📰 Artikel & Kabar</button>
              <button type="button" class="cherry-chip" data-query="cara jadi mitra csr">🤝 Jadi Mitra</button>
              <button type="button" class="cherry-chip" data-query="cara jadi relawan">🙋‍♀️ Jadi Relawan</button>
              <button type="button" class="cherry-chip" data-query="lokasi kantor dan kontak wa">📍 Alamat & Kontak</button>
            `}
          </div>
          <button type="button" class="cherry-chips-nav next" id="cherryChipsNext" aria-label="Slide ke kanan" title="Geser ke kanan">
            <svg viewBox="0 0 24 24"><path d="M9 18l6-6-6-6"/></svg>
          </button>
        </div>

        <!-- Input Footer Form -->
        <form class="cherry-footer" id="cherryForm">
          <input
            type="text"
            class="cherry-input"
            id="cherryInput"
            placeholder="${isEn ? 'Type a message for Ceri-A...' : 'Ketik pesan untuk Ceri-A...'}"
            autocomplete="off"
            required
            maxlength="400"
          />
          <button type="submit" class="cherry-send-btn" id="cherrySendBtn" aria-label="Kirim Pesan">
            <svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
              <line x1="22" y1="2" x2="11" y2="13"></line>
              <polygon points="22 2 15 22 11 13 2 9 22 2"></polygon>
            </svg>
          </button>
        </form>
      </div>
    `;

    document.body.appendChild(root);

    // Sinkronkan artikel terbaru secara dinamis dari database / API
    syncLatestArticlesFromWeb();


    function updateChatbotLanguageUI(newLang) {
      const isEnglishNow = (newLang === 'en');
      if (chatInput) {
        chatInput.placeholder = isEnglishNow ? "Type a message for Ceri-A..." : "Ketik pesan untuk Ceri-A...";
      }
      if (quickChips) {
        quickChips.innerHTML = isEnglishNow ? `
          <button type="button" class="cherry-chip" data-query="how to donate">💖 How to Donate</button>
          <button type="button" class="cherry-chip" data-query="education units">🏫 Education Units</button>
          <button type="button" class="cherry-chip" data-query="service programs">📚 Service Programs</button>
          <button type="button" class="cherry-chip" data-query="news and articles">📰 News & Articles</button>
          <button type="button" class="cherry-chip" data-query="become a partner">🤝 Become a Partner</button>
          <button type="button" class="cherry-chip" data-query="become a volunteer">🙋‍♀️ Become a Volunteer</button>
          <button type="button" class="cherry-chip" data-query="office address and contact">📍 Address & Contact</button>
        ` : `
          <button type="button" class="cherry-chip" data-query="cara donasi">💖 Cara Donasi</button>
          <button type="button" class="cherry-chip" data-query="unit pendidikan">🏫 Unit Pendidikan</button>
          <button type="button" class="cherry-chip" data-query="program layanan">📚 Program Layanan</button>
          <button type="button" class="cherry-chip" data-query="artikel dan kabar terbaru">📰 Artikel & Kabar</button>
          <button type="button" class="cherry-chip" data-query="cara jadi mitra csr">🤝 Jadi Mitra</button>
          <button type="button" class="cherry-chip" data-query="cara jadi relawan">🙋‍♀️ Jadi Relawan</button>
          <button type="button" class="cherry-chip" data-query="lokasi kantor dan kontak wa">📍 Alamat & Kontak</button>
        `;
      }
      if (chatHistory.length === 0 && chatBody) {
        const firstBubble = chatBody.querySelector('.cherry-bubble');
        if (firstBubble) {
          firstBubble.innerHTML = isEnglishNow ? `
            <p>Hello <strong>Cheerful Friend</strong>! 👋 So glad to meet you. I'm <strong class="notranslate" translate="no">Ceri-A</strong>, the official AI assistant of <strong>ACF Eduhub</strong>.</p>
            <p><span class="notranslate" translate="no">Ceri-A</span> is ready to help you with:</p>
            <ul class="cherry-list">
              <li>💖 <strong>How & Where to Donate</strong></li>
              <li>🏫 <strong>Education Units</strong>: Sekolah Juara (Elementary), Sekolah Daya Setara (PKBM Package B & C), & Guruverse.ID</li>
              <li>📚 <strong>Service Programs</strong>: ACF Eduhub Flagship Educational Initiatives</li>
              <li>🤝 <strong>CSR Partnerships</strong>: Program & Corporate Collaboration</li>
              <li>🙋‍♀️ <strong>Become a Volunteer</strong>: Join Sahabat Eduhub</li>
              <li>📰 <strong>News & Articles</strong>: Educational Updates & Recent Stories</li>
              <li>📍 <strong>Office Address & WhatsApp Contact</strong></li>
            </ul>
            <p>Is there anything you'd like to ask <span class="notranslate" translate="no">Ceri-A</span> today? Click a quick option below or type your question directly! 😊✨</p>
            <span class="cherry-msg-time">Just now</span>
          ` : `
            <p>Halo <strong>Sahabat Ceria</strong>! 👋 Senang banget bisa ketemu kamu. Kenalin, aku <strong class="notranslate" translate="no">Ceri-A</strong>, asisten AI resmi dari <strong>ACF Eduhub</strong>.</p>
            <p><span class="notranslate" translate="no">Ceri-A</span> siap nemenin dan bantu kamu cari info seputar:</p>
            <ul class="cherry-list">
              <li>💖 <strong>Cara & Metode Donasi</strong></li>
              <li>🏫 <strong>Unit Pendidikan</strong>: Sekolah Juara (SD), Sekolah Daya Setara (PKBM Paket B & C), & Guruverse.ID</li>
              <li>📚 <strong>Program Layanan</strong>: Inisiatif Pendidikan ACF Eduhub</li>
              <li>🤝 <strong>Kemitraan CSR</strong>: Kolaborasi Program & Perusahaan</li>
              <li>🙋‍♀️ <strong>Jadi Relawan</strong>: Gabung Sahabat Eduhub</li>
              <li>📰 <strong>Artikel & Kabar</strong>: Kabar Edukasi & Kegiatan Terkini</li>
              <li>📍 <strong>Alamat & Kontak WhatsApp Admin</strong></li>
            </ul>
            <p>Ada yang lagi pengen kamu tanyain ke <span class="notranslate" translate="no">Ceri-A</span> hari ini? Klik pilihan cepat di bawah atau langsung ketik chat apa aja yaa! 😊✨</p>
            <span class="cherry-msg-time">Sekarang</span>
          `;
        }
      }
    }

    window.addEventListener('acfLanguageChanged', (e) => {
      const lang = (e && e.detail && e.detail.lang) ? e.detail.lang : getCurrentLang();
      updateChatbotLanguageUI(lang);
    });

    window.addEventListener('storage', (e) => {
      if (e.key === 'acf_language') {
        updateChatbotLanguageUI(e.newValue || 'id');
      }
    });

    // Elements
    const triggerBtn = document.getElementById('cherryTriggerBtn');
    const chatWindow = document.getElementById('cherryChatWindow');
    const closeBtn = document.getElementById('cherryCloseBtn');
    const chatBody = document.getElementById('cherryBody');
    const chatForm = document.getElementById('cherryForm');
    const chatInput = document.getElementById('cherryInput');
    if (chatInput) {
      chatInput.setAttribute('maxlength', '400');
    }
    const quickChips = document.getElementById('cherryQuickChips');
    const sizeButtons = root.querySelectorAll('.cherry-size-btn');
    const backdrop = document.getElementById('cherryBackdrop');

    // Toggle Chat Window
    function toggleChat(forceOpen) {
      const willOpen = typeof forceOpen === 'boolean' ? forceOpen : !chatWindow.classList.contains('active');
      if (willOpen) {
        chatWindow.classList.add('active');
        triggerBtn.classList.add('open');
        if (backdrop) backdrop.classList.add('active');
        document.body.classList.add('cherry-chat-open');
        setTimeout(() => {
          chatInput.focus();
          scrollToBottom();
        }, 150);
      } else {
        chatWindow.classList.remove('active');
        triggerBtn.classList.remove('open');
        if (backdrop) backdrop.classList.remove('active');
        document.body.classList.remove('cherry-chat-open');
      }
    }

    if (backdrop) {
      backdrop.addEventListener('click', () => toggleChat(false));
    }

    triggerBtn.addEventListener('click', () => toggleChat());
    triggerBtn.addEventListener('keydown', (e) => {
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        toggleChat();
      }
    });
    closeBtn.addEventListener('click', () => toggleChat(false));

    // Safeguard: Pastikan nama Ceri-A tetap 'Ceri-A' dan tidak diubah Google Translate menjadi 'Cheerful'
    const protectCeriAName = () => {
      const nameEl = root.querySelector('.cherry-name');
      if (nameEl && nameEl.textContent.trim() !== 'Ceri-A') {
        nameEl.textContent = 'Ceri-A';
      }
    };
    setInterval(protectCeriAName, 300);

    // Close on Escape key
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && chatWindow.classList.contains('active')) {
        toggleChat(false);
      }
    });

    // Handle Size Switching (S / M / L)
    sizeButtons.forEach(btn => {
      btn.addEventListener('click', () => {
        const targetSize = btn.dataset.size;
        chatWindow.classList.remove('size-s', 'size-m', 'size-l');
        chatWindow.classList.add(targetSize);

        sizeButtons.forEach(b => b.classList.remove('active'));
        btn.classList.add('active');

        localStorage.setItem(STORAGE_SIZE_KEY, targetSize);
        scrollToBottom();
      });
    });

    // Handle Quick Action Chips Slider Control
    const chipsWrapper = document.getElementById('cherryChipsWrapper');
    const chipsPrevBtn = document.getElementById('cherryChipsPrev');
    const chipsNextBtn = document.getElementById('cherryChipsNext');

    if (quickChips) {
      let isDragging = false;
      let startX = 0;
      let scrollLeftPos = 0;
      let hasDragged = false;

      const updateChipsNavState = () => {
        if (!chipsPrevBtn || !chipsNextBtn) return;
        const sl = Math.ceil(quickChips.scrollLeft);
        const maxScroll = quickChips.scrollWidth - quickChips.clientWidth;
        chipsPrevBtn.disabled = sl <= 2;
        chipsNextBtn.disabled = sl >= maxScroll - 2;
      };

      if (chipsPrevBtn && chipsNextBtn) {
        chipsPrevBtn.addEventListener('click', () => {
          quickChips.scrollBy({ left: -160, behavior: 'smooth' });
        });

        chipsNextBtn.addEventListener('click', () => {
          quickChips.scrollBy({ left: 160, behavior: 'smooth' });
        });
      }

      quickChips.addEventListener('scroll', updateChipsNavState, { passive: true });

      // Convert vertical mouse wheel into horizontal slide
      quickChips.addEventListener('wheel', (e) => {
        if (e.deltaY !== 0) {
          e.preventDefault();
          quickChips.scrollLeft += e.deltaY;
          updateChipsNavState();
        }
      }, { passive: false });

      // Drag to scroll for mouse users
      quickChips.addEventListener('mousedown', (e) => {
        if (e.button !== 0) return;
        isDragging = true;
        hasDragged = false;
        quickChips.classList.add('is-dragging');
        startX = e.pageX - quickChips.offsetLeft;
        scrollLeftPos = quickChips.scrollLeft;
      });

      window.addEventListener('mouseup', () => {
        if (!isDragging) return;
        isDragging = false;
        quickChips.classList.remove('is-dragging');
      });

      quickChips.addEventListener('mousemove', (e) => {
        if (!isDragging) return;
        e.preventDefault();
        const x = e.pageX - quickChips.offsetLeft;
        const walk = (x - startX) * 1.5;
        if (Math.abs(walk) > 4) {
          hasDragged = true;
        }
        quickChips.scrollLeft = scrollLeftPos - walk;
        updateChipsNavState();
      });

      // Handle Quick Action Chip Click
      quickChips.addEventListener('click', (e) => {
        if (hasDragged) {
          hasDragged = false;
          return;
        }
        const chip = e.target.closest('.cherry-chip');
        if (!chip) return;
        const query = chip.dataset.query;
        if (query) {
          sendUserMessage(query);
        }
      });

      setTimeout(updateChipsNavState, 150);
      window.addEventListener('resize', updateChipsNavState);
    }

    // Handle Form Submit (dengan debounce & batas panjang karakter)
    let lastSubmitTime = 0;
    chatForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const now = Date.now();
      if (now - lastSubmitTime < 1500) return; // Anti-spam click cooldown 1.5 detik
      lastSubmitTime = now;

      const message = chatInput.value.trim();
      if (!message || isAwaitingResponse) return;

      if (message.length > 400) {
        appendMessage('user', message);
        appendMessage('bot', 'Wah, pertanyaannya panjang banget nih, Sahabat Ceria! 😊 Biar Ceri-A bisa bantu lebih cepat dan tepat, coba ringkas inti pertanyaannya maksimal 400 karakter yaa!');
        chatInput.value = '';
        scrollToBottom(true);
        return;
      }

      chatInput.value = '';
      sendUserMessage(message);
    });

    // Auto-scroll to bottom
    function scrollToBottom(smooth = false) {
      setTimeout(() => {
        if (!chatBody) return;
        if (smooth) {
          chatBody.scrollTo({ top: chatBody.scrollHeight, behavior: 'smooth' });
        } else {
          chatBody.scrollTop = chatBody.scrollHeight;
        }
      }, 50);
    }

    // Isolate scrolling to Chat Window (prevent background webpage from scrolling)
    chatWindow.addEventListener('wheel', (e) => {
      if (!chatBody) return;
      chatBody.scrollTop += e.deltaY;
      e.stopPropagation();
      e.preventDefault();
    }, { passive: false });

    // Touch events for mobile to prevent background page scroll chaining
    let touchStartY = 0;
    chatWindow.addEventListener('touchstart', (e) => {
      touchStartY = e.touches[0].clientY;
    }, { passive: true });

    chatWindow.addEventListener('touchmove', (e) => {
      if (!chatBody) return;
      const touchY = e.touches[0].clientY;
      const touchDiff = touchStartY - touchY;
      if (!e.target.closest('#cherryBody')) {
        e.preventDefault();
        chatBody.scrollTop += touchDiff;
        touchStartY = touchY;
      } else {
        const atTop = chatBody.scrollTop <= 0 && touchDiff < 0;
        const atBottom = (chatBody.scrollTop + chatBody.clientHeight >= chatBody.scrollHeight - 1) && touchDiff > 0;
        if (atTop || atBottom) {
          e.preventDefault();
        }
      }
    }, { passive: false });

    // Append Message to UI
    function appendMessage(sender, text, isMarkdown = true) {
      const row = document.createElement('div');
      row.className = `cherry-msg-row ${sender}`;

      const now = new Date();
      const timeStr = `${String(now.getHours()).padStart(2, '0')}:${String(now.getMinutes()).padStart(2, '0')}`;

      if (sender === 'bot') {
        row.innerHTML = `
          <div class="cherry-msg-avatar">
            <img src="${ceriAIconSrc}" alt="Ceri-A" class="cherry-avatar-img" />
          </div>
          <div class="cherry-bubble">
            ${isMarkdown ? formatMarkdown(text) : escapeHtml(text)}
            <span class="cherry-msg-time">${timeStr}</span>
          </div>
        `;
      } else {
        row.innerHTML = `
          <div class="cherry-bubble">
            <p>${escapeHtml(text)}</p>
            <span class="cherry-msg-time">${timeStr}</span>
          </div>
        `;
      }

      chatBody.appendChild(row);
      scrollToBottom();
    }

    // Typing Indicator
    let typingRow = null;
    function showTypingIndicator() {
      if (typingRow) return;
      typingRow = document.createElement('div');
      typingRow.className = 'cherry-msg-row bot cherry-typing-row';
      typingRow.innerHTML = `
        <div class="cherry-msg-avatar">
          <img src="${ceriAIconSrc}" alt="Ceri-A" class="cherry-avatar-img" />
        </div>
        <div class="cherry-typing-bubble">
          <span class="cherry-dot"></span>
          <span class="cherry-dot"></span>
          <span class="cherry-dot"></span>
        </div>
      `;
      chatBody.appendChild(typingRow);
      scrollToBottom();
    }

    function hideTypingIndicator() {
      if (typingRow) {
        typingRow.remove();
        typingRow = null;
      }
    }

    // Send Message Handler
    async function sendUserMessage(userText) {
      appendMessage('user', userText);
      chatHistory.push({ role: 'user', text: userText });

      isAwaitingResponse = true;
      showTypingIndicator();

      const clientApiKey = localStorage.getItem(STORAGE_KEY_API) || '';

      // 1. Jika ada Google Gemini API Key di browser, gunakan Google Gemini langsung
      if (clientApiKey) {
        try {
          const aiReply = await callGeminiClientSide(userText, clientApiKey);
          hideTypingIndicator();
          appendMessage('bot', aiReply);
          chatHistory.push({ role: 'model', text: aiReply });
          isAwaitingResponse = false;
          chatInput.focus();
          return;
        } catch (err) {
          console.warn('Direct Gemini call failed, falling back to backend:', err);
        }
      }

      // 2. Hubungi backend API (Sistem Hybrid: konteks resmi yayasan dipoles oleh Gemini)
      const apiUrl = getChatApiUrl();
      const controller = new AbortController();
      const timeoutId = setTimeout(() => controller.abort(), 12000);

      try {
        const response = await fetch(apiUrl, {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json'
          },
          body: JSON.stringify({
            message: userText.substring(0, 400),
            history: chatHistory.slice(-4).map(h => ({
              role: h.role,
              text: (h.text || '').substring(0, 250)
            })),
            clientApiKey: clientApiKey,
            lang: getCurrentChatLanguage(userText)
          }),
          signal: controller.signal
        });
        clearTimeout(timeoutId);

        if (response.ok) {
          const data = await response.json();
          if (data && data.reply) {
            hideTypingIndicator();
            appendMessage('bot', data.reply);
            chatHistory.push({ role: 'model', text: data.reply });
            isAwaitingResponse = false;
            chatInput.focus();
            return;
          }
        }
        throw new Error('Local fallback preferred');
      } catch (err) {
        clearTimeout(timeoutId);
        // Delay natural 300ms agar animasi mengetik halus, lalu berikan jawaban yang cerdas & nyambung
        setTimeout(() => {
          hideTypingIndicator();
          const fallback = getLocalKnowledgeReply(userText);
          appendMessage('bot', fallback);
          chatHistory.push({ role: 'model', text: fallback });
          isAwaitingResponse = false;
          chatInput.focus();
        }, 300);
      }
    }
  }

  // Initialize once DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initChatbotUI);
  } else {
    initChatbotUI();
  }
})();
