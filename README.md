# PawVital — Shopify Theme

Full Dawn-compatible Shopify theme for PawVital pet wellness store.

## Structure
```
layout/
  theme.liquid          ← Root layout (fonts, header/footer, CSS/JS)

sections/
  header.liquid         ← Sticky header, nav, mobile menu, announcement bar
  hero-slider.liquid    ← 4-slide Ken Burns hero (fade/slide/zoom, autoplay, bullets, swipe)
  trust-bar.liquid      ← 5-item trust strip (green background)
  category-grid.liquid  ← 2×2 / 4-col category cards
  featured-collection.liquid ← Product grid (configurable count)
  social-proof-slider.liquid ← Testimonial cards with images
  promo-banner.liquid   ← Full-width promo with background image
  product-main.liquid   ← Product page (gallery, variants, ATC, tabs)
  footer.liquid         ← 4-column footer with social icons

snippets/
  product-card.liquid   ← Reusable product card (hover swap, badges, ATC)

templates/
  index.json            ← Homepage section layout + all pre-filled content
  product.json          ← Product page layout
  collection.liquid     ← Collection page with hero image support

assets/
  pawvital.css          ← Full theme CSS (1,000+ lines, no framework)
  pawvital.js           ← Theme JS: slider, ATC, gallery, tabs, qty, animations

config/
  settings_schema.json  ← Theme settings (colors, fonts, favicon, cart type)
  settings_data.json    ← Default values
```

## Install
1. Zip this folder: `zip -r pawvital-theme.zip pawvital-theme/`
2. Shopify Admin → Online Store → Themes → Add theme → Upload ZIP
3. Customize → upload hero images to each slide in the Hero Slider section
4. Set your collection in Featured Collection
5. Publish

## Products (create these handles exactly)
- smart-pet-water-fountain
- orthopedic-memory-foam-dog-bed
- calming-anxiety-wrap-for-dogs
- hip-joint-supplement-chews

## Collections (create these handles)
- all, best-sellers, hydration, sleep, calming, supplements, bundles

## Brand
- Green: #6B8F6E  Gold: #C9A84C  Cream: #FAF7F2  Charcoal: #2E2E2E
- Fonts: Playfair Display (headings) + Montserrat (body)
- Tagline: "Wellness your pet can feel."
