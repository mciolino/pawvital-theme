/* ============================================================
   PAWVITAL — THEME JS
   No dependencies. Vanilla JS only.
   ============================================================ */
(function () {
  'use strict';

  /* ── HERO SLIDER ────────────────────────────────────────── */
  function initHeroSlider(el) {
    const slides   = el.querySelectorAll('.pv-hero-slider__slide');
    const bullets  = el.querySelectorAll('.pv-hero-slider__bullet');
    const prevBtn  = el.querySelector('.pv-hero-slider__arrow--prev');
    const nextBtn  = el.querySelector('.pv-hero-slider__arrow--next');
    const autoplay = el.dataset.autoplay !== 'false';
    const speed    = parseInt(el.dataset.speed, 10) || 7000;

    if (!slides.length) return;

    let current = 0;
    let timer   = null;
    let isPaused = false;

    function goTo(idx) {
      slides[current].classList.remove('is-active');
      slides[current].classList.add('is-leaving');
      setTimeout(() => slides[current < slides.length ? current : 0]
        .classList.remove('is-leaving'), 900);

      current = (idx + slides.length) % slides.length;
      slides[current].classList.add('is-active');
      slides[current].classList.remove('is-leaving');

      bullets.forEach((b, i) => {
        b.classList.toggle('is-active', i === current);
        b.setAttribute('aria-selected', i === current);
      });
    }

    function next() { goTo(current + 1); }
    function prev() { goTo(current - 1); }

    function startTimer() {
      if (!autoplay || isPaused) return;
      clearInterval(timer);
      timer = setInterval(next, speed);
    }

    if (nextBtn) nextBtn.addEventListener('click', () => { next(); startTimer(); });
    if (prevBtn) prevBtn.addEventListener('click', () => { prev(); startTimer(); });

    bullets.forEach((b) => {
      b.addEventListener('click', () => {
        goTo(parseInt(b.dataset.target, 10));
        startTimer();
      });
    });

    // Pause on hover
    el.addEventListener('mouseenter', () => { isPaused = true; clearInterval(timer); });
    el.addEventListener('mouseleave', () => { isPaused = false; startTimer(); });

    // Touch / swipe
    let touchStartX = 0;
    el.addEventListener('touchstart', (e) => { touchStartX = e.touches[0].clientX; }, { passive: true });
    el.addEventListener('touchend', (e) => {
      const dx = e.changedTouches[0].clientX - touchStartX;
      if (Math.abs(dx) > 50) { dx < 0 ? next() : prev(); startTimer(); }
    }, { passive: true });

    // Keyboard
    el.setAttribute('tabindex', '0');
    el.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowRight') { next(); startTimer(); }
      if (e.key === 'ArrowLeft')  { prev(); startTimer(); }
    });

    startTimer();
  }

  document.querySelectorAll('.pv-hero-slider').forEach(initHeroSlider);

  /* ── HEADER / MOBILE NAV ────────────────────────────────── */
  const hamburger  = document.querySelector('.pv-hamburger');
  const mobileNav  = document.getElementById('pv-mobile-nav');

  if (hamburger && mobileNav) {
    hamburger.addEventListener('click', () => {
      const open = hamburger.classList.toggle('is-open');
      mobileNav.classList.toggle('is-open', open);
      hamburger.setAttribute('aria-expanded', open);
      mobileNav.setAttribute('aria-hidden', !open);
    });
  }

  /* ── PRODUCT PAGE ───────────────────────────────────────── */

  // Gallery thumbnails
  document.querySelectorAll('.pv-product__gallery-thumbs').forEach((thumbsEl) => {
    const galleryId = thumbsEl.closest('[id^="pv-gallery-"]')?.id;
    if (!galleryId) return;
    const slides = document.querySelectorAll(`#${galleryId} .pv-product__gallery-slide`);

    thumbsEl.querySelectorAll('.pv-product__gallery-thumb').forEach((thumb) => {
      thumb.addEventListener('click', () => {
        const idx = parseInt(thumb.dataset.target, 10);
        slides.forEach((s, i) => s.classList.toggle('is-active', i === idx));
        thumbsEl.querySelectorAll('.pv-product__gallery-thumb').forEach((t, i) =>
          t.classList.toggle('is-active', i === idx));
      });
    });
  });

  // Product tabs
  document.querySelectorAll('.pv-product__tab-nav').forEach((nav) => {
    const panel = nav.closest('.pv-product__tabs');
    nav.querySelectorAll('.pv-product__tab-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        nav.querySelectorAll('.pv-product__tab-btn').forEach(b => b.classList.remove('is-active'));
        btn.classList.add('is-active');
        panel.querySelectorAll('.pv-product__tab-content').forEach(c =>
          c.classList.toggle('is-active', c.dataset.tabPanel === btn.dataset.tab));
      });
    });
  });

  // Quantity stepper
  document.querySelectorAll('.pv-qty').forEach((qtyEl) => {
    const input = qtyEl.querySelector('.pv-qty__input');
    qtyEl.querySelectorAll('.pv-qty__btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        let val = parseInt(input.value, 10) || 1;
        val = btn.dataset.action === 'plus' ? Math.min(val + 1, 99) : Math.max(val - 1, 1);
        input.value = val;
      });
    });
  });

  // Variant selector
  document.querySelectorAll('.pv-product__option-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      const group = btn.closest('.pv-product__option-values');
      group.querySelectorAll('.pv-product__option-btn').forEach(b => b.classList.remove('is-selected'));
      btn.classList.add('is-selected');
    });
  });

  /* ── ADD TO CART ────────────────────────────────────────── */
  function showCartNotify(title) {
    let notify = document.querySelector('.pv-cart-notify');
    if (!notify) {
      notify = document.createElement('div');
      notify.className = 'pv-cart-notify';
      notify.innerHTML = `
        <span class="pv-cart-notify__icon">🐾</span>
        <span class="pv-cart-notify__msg"></span>
        <button class="pv-cart-notify__close" aria-label="Close">✕</button>`;
      document.body.appendChild(notify);
      notify.querySelector('.pv-cart-notify__close').addEventListener('click', () => {
        notify.classList.remove('is-visible');
      });
    }
    notify.querySelector('.pv-cart-notify__msg').textContent =
      (title || 'Item') + ' added to cart!';
    notify.classList.add('is-visible');
    clearTimeout(notify._timer);
    notify._timer = setTimeout(() => notify.classList.remove('is-visible'), 3200);
  }

  function updateCartCount(count) {
    let badge = document.querySelector('.pv-cart-badge');
    if (!badge) {
      const cartLink = document.querySelector('.pv-header__cart');
      if (!cartLink) return;
      badge = document.createElement('span');
      badge.className = 'pv-cart-badge';
      cartLink.appendChild(badge);
    }
    badge.textContent = count;
    badge.style.display = count > 0 ? 'flex' : 'none';
  }

  async function addToCart(variantId, quantity, btn) {
    if (!variantId) return;
    const origText = btn.textContent;
    btn.disabled = true;
    btn.textContent = 'Adding…';

    try {
      const res = await fetch('/cart/add.js', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
        body: JSON.stringify({ id: variantId, quantity: quantity || 1 })
      });
      if (!res.ok) throw new Error('Cart error');
      const item = await res.json();

      // Refresh cart count
      const cartRes = await fetch('/cart.js', { headers: { 'Accept': 'application/json' } });
      const cart = await cartRes.json();
      updateCartCount(cart.item_count);
      showCartNotify(item.product_title);
    } catch (err) {
      alert('Could not add to cart. Please try again.');
    } finally {
      btn.disabled = false;
      btn.textContent = origText;
    }
  }

  // Wire up all ATC buttons
  document.addEventListener('click', (e) => {
    const btn = e.target.closest('[data-variant-id]');
    if (!btn) return;
    e.preventDefault();
    const variantId = btn.dataset.variantId;
    const qtyInput  = btn.closest('.pv-product__atc-row')?.querySelector('.pv-qty__input');
    const qty       = qtyInput ? parseInt(qtyInput.value, 10) : 1;
    addToCart(variantId, qty, btn);
  });

  /* ── TESTIMONIALS NAV ───────────────────────────────────── */
  // On mobile, testimonials show as a horizontal scroll; the nav buttons scroll it
  document.querySelectorAll('.pv-testimonials__nav').forEach((nav) => {
    const track = nav.closest('.pv-testimonials')?.querySelector('.pv-testimonials__track');
    if (!track) return;
    const prevBtn = nav.querySelector('.pv-testimonials__arrow--prev');
    const nextBtn = nav.querySelector('.pv-testimonials__arrow--next');
    const scrollAmt = track.offsetWidth * 0.85;
    if (prevBtn) prevBtn.addEventListener('click', () => track.scrollBy({ left: -scrollAmt, behavior: 'smooth' }));
    if (nextBtn) nextBtn.addEventListener('click', () => track.scrollBy({ left:  scrollAmt, behavior: 'smooth' }));
  });

  /* ── SCROLL-IN ANIMATIONS ───────────────────────────────── */
  if ('IntersectionObserver' in window) {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add('pv-in-view');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.12 });

    document.querySelectorAll(
      '.pv-product-card, .pv-cat-card, .pv-testimonial-card, .pv-trust-bar__item'
    ).forEach((el, i) => {
      el.style.transitionDelay = `${(i % 4) * 0.08}s`;
      el.classList.add('pv-observe');
      observer.observe(el);
    });
  }

})();
