/**
 * ACF EDUHUB — Kisah Kami & Visi Misi Interactions
 */
document.addEventListener('DOMContentLoaded', () => {
  // 1. Inisialisasi animasi masuk tulisan hero banner dari bawah (slide-up)
  initPageHeroBannerAnimation();

  // 2. Inisialisasi slider Apresiasi (Penghargaan & Rekognisi Nasional)
  initApresiasiSlider();

  // 3. Hash smooth navigation
  if (window.location.hash) {
    const target = document.querySelector(window.location.hash);
    if (target) {
      setTimeout(() => {
        const navHeight = 80;
        const targetPos = target.getBoundingClientRect().top + window.pageYOffset - navHeight;
        window.scrollTo({ top: targetPos, behavior: 'smooth' });
      }, 100);
    }
  }
});

/**
 * Page Hero Content Entrance Animation (Slide up from bottom)
 * Mengaktifkan efek teks masuk dari bawah dan dapat berulang saat di-scroll kembali ke atas.
 */
function initPageHeroBannerAnimation() {
  const hero = document.querySelector('.page-hero');
  if (!hero) return;

  const animatedElements = hero.querySelectorAll('.section-label, .page-hero-breadcrumb, .page-hero-title, .page-hero-subtitle');
  if (animatedElements.length === 0) return;

  function triggerHeroAnimation() {
    animatedElements.forEach(el => {
      el.style.animation = 'none';
      void el.offsetHeight; // force reflow
      el.style.animation = '';
    });
    hero.classList.add('is-animated');
  }

  // Initial trigger
  triggerHeroAnimation();

  if ('IntersectionObserver' in window) {
    let hasLeft = false;
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          if (hasLeft) {
            triggerHeroAnimation();
          }
        } else {
          hasLeft = true;
          hero.classList.remove('is-animated');
        }
      });
    }, { threshold: 0.15 });

    observer.observe(hero);
  }
}

/**
 * Slider Penghargaan & Rekognisi Nasional (Apresiasi)
 */
function initApresiasiSlider() {
  const wrapper = document.getElementById('apresiasiSlider');
  const track = document.getElementById('apresiasiSliderTrack');
  const prevBtn = document.getElementById('apresiasiPrevBtn');
  const nextBtn = document.getElementById('apresiasiNextBtn');
  const dotsContainer = document.getElementById('apresiasiSliderDots');

  if (!wrapper || !track) return;

  const cards = Array.from(track.querySelectorAll('.apresiasi-card'));
  if (cards.length === 0) return;

  let currentIndex = 0;

  function getVisibleCount() {
    if (window.innerWidth <= 640) return 1;
    if (window.innerWidth <= 1199) return 2;
    return 4;
  }

  function getMaxIndex() {
    return Math.max(0, cards.length - getVisibleCount());
  }

  function renderDots() {
    if (!dotsContainer) return;
    const totalPositions = getMaxIndex() + 1;
    dotsContainer.innerHTML = '';

    for (let i = 0; i < totalPositions; i++) {
      const dot = document.createElement('button');
      dot.type = 'button';
      dot.className = 'apresiasi-dot' + (i === currentIndex ? ' active' : '');
      dot.setAttribute('aria-label', `Slide penghargaan ${i + 1}`);
      dot.addEventListener('click', () => {
        goToSlide(i);
      });
      dotsContainer.appendChild(dot);
    }
  }

  function updateSlider() {
    const maxIdx = getMaxIndex();
    if (currentIndex > maxIdx) currentIndex = 0;
    if (currentIndex < 0) currentIndex = maxIdx;

    const firstCard = cards[0];
    const gap = parseFloat(window.getComputedStyle(track).gap || '24') || 24;
    const step = firstCard.getBoundingClientRect().width + gap;
    track.style.transform = `translateX(-${currentIndex * step}px)`;

    if (dotsContainer) {
      const dots = dotsContainer.querySelectorAll('.apresiasi-dot');
      dots.forEach((d, idx) => d.classList.toggle('active', idx === currentIndex));
    }
  }

  function goToSlide(idx) {
    const maxIdx = getMaxIndex();
    if (idx > maxIdx) {
      currentIndex = 0;
    } else if (idx < 0) {
      currentIndex = maxIdx;
    } else {
      currentIndex = idx;
    }
    updateSlider();
  }

  if (prevBtn) {
    prevBtn.addEventListener('click', () => {
      goToSlide(currentIndex - 1);
    });
  }

  if (nextBtn) {
    nextBtn.addEventListener('click', () => {
      goToSlide(currentIndex + 1);
    });
  }

  // Dukungan swipe sentuh untuk mobile/tablet
  let touchStartX = 0;
  let touchEndX = 0;
  track.addEventListener('touchstart', (e) => {
    touchStartX = e.changedTouches[0].screenX;
  }, { passive: true });

  track.addEventListener('touchend', (e) => {
    touchEndX = e.changedTouches[0].screenX;
    const diff = touchStartX - touchEndX;
    if (Math.abs(diff) > 40) {
      goToSlide(diff > 0 ? currentIndex + 1 : currentIndex - 1);
    }
  }, { passive: true });

  window.addEventListener('resize', () => {
    renderDots();
    updateSlider();
  });

  renderDots();
  updateSlider();
}
