#!/usr/bin/env bash
# ============================================================
#  PawVital — Shopify Store Setup Script
#  Uses Shopify Admin REST API
#  Run: SHOPIFY_STORE=yourstore.myshopify.com SHOPIFY_TOKEN=your_token bash pawvital-setup.sh
# ============================================================

set -euo pipefail

STORE="${SHOPIFY_STORE:-}"
TOKEN="${SHOPIFY_TOKEN:-}"

if [[ -z "$STORE" || -z "$TOKEN" ]]; then
  echo "❌  Set SHOPIFY_STORE and SHOPIFY_TOKEN before running."
  exit 1
fi

BASE="https://$STORE/admin/api/2024-04"
AUTH=(-H "X-Shopify-Access-Token: $TOKEN" -H "Content-Type: application/json")

echo "🐾  PawVital store setup starting on $STORE..."

# ── FUNCTION: API call ────────────────────────────────────
api() {
  local method="$1"; local path="$2"; local data="${3:-}"
  if [[ -n "$data" ]]; then
    curl -s -X "$method" "$BASE/$path" "${AUTH[@]}" -d "$data"
  else
    curl -s -X "$method" "$BASE/$path" "${AUTH[@]}"
  fi
}

# ── 1. COLLECTIONS ────────────────────────────────────────
echo ""
echo "📦  Creating collections..."

create_collection() {
  local title="$1" handle="$2" desc="$3"
  api POST "custom_collections.json" \
    "{\"custom_collection\":{\"title\":\"$title\",\"handle\":\"$handle\",\"body_html\":\"$desc\",\"published\":true}}" \
    | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Collection:', d.get('custom_collection',{}).get('title','error'))"
}

create_collection "Best Sellers"  "best-sellers"  "Our most-loved pet wellness products."
create_collection "Hydration"     "hydration"     "Smart fountains and water accessories for dogs and cats."
create_collection "Sleep & Rest"  "sleep"         "Orthopedic beds and comfort accessories for deeper, healthier sleep."
create_collection "Calming"       "calming"       "Drug-free anxiety relief for nervous and reactive dogs."
create_collection "Supplements"   "supplements"   "Vet-approved daily wellness chews and supplements."
create_collection "Bundles"       "bundles"       "Mix any 3 PawVital products and save 15%."

echo ""
echo "🛍️  Creating products..."

# ── 2. PRODUCTS ────────────────────────────────────────────

# Product 1: Smart Water Fountain
api POST "products.json" '{
  "product": {
    "title": "Smart Pet Water Fountain",
    "handle": "smart-pet-water-fountain",
    "vendor": "PawVital",
    "product_type": "Hydration",
    "tags": "hydration, bestseller",
    "published": true,
    "body_html": "<h2>Fresh Water, Every Sip — 24\/7.<\/h2><p>The PawVital Smart Pet Water Fountain uses a whisper-quiet pump and triple-stage filtration to deliver clean, oxygenated water your pet will actually drink.<\/p><ul><li><strong>Ultra-quiet motor<\/strong> — under 40dB<\/li><li><strong>2.5L large reservoir<\/strong><\/li><li><strong>Triple-layer filtration<\/strong> — carbon + cotton + ion exchange<\/li><li><strong>BPA-free food-grade plastic<\/strong><\/li><li><strong>LED water level indicator<\/strong><\/li><li><strong>Fully disassembles<\/strong> for easy cleaning<\/li><\/ul>",
    "variants": [
      { "option1": "Standard", "price": "49.00", "compare_at_price": "69.00", "sku": "PV-WF-001", "inventory_quantity": 50, "requires_shipping": true }
    ],
    "options": [{ "name": "Size", "values": ["Standard"] }],
    "metafields": [
      { "namespace": "seo", "key": "title", "value": "Smart Pet Water Fountain — Silent 2.5L Triple Filtration | PawVital", "type": "single_line_text_field" },
      { "namespace": "seo", "key": "description", "value": "Keep your dog or cat hydrated 24\/7. Triple-layer filtration, 2.5L capacity, BPA-free. Free shipping over $49.", "type": "single_line_text_field" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); p=d.get('product',{}); print(f'  ✅ Product: {p.get(\"title\",\"error\")} (ID: {p.get(\"id\",\"?\")})')"

# Product 2: Orthopedic Bed
api POST "products.json" '{
  "product": {
    "title": "Orthopedic Memory Foam Dog Bed",
    "handle": "orthopedic-memory-foam-dog-bed",
    "vendor": "PawVital",
    "product_type": "Sleep & Rest",
    "tags": "sleep, bestseller, vet-recommended",
    "published": true,
    "body_html": "<h2>Deep, Restorative Sleep — Every Night.<\/h2><p>4-inch memory foam + egg-crate base designed with vet input to support hips, joints, and spine. Ideal for senior dogs and large breeds.<\/p><ul><li><strong>4-inch memory foam core<\/strong><\/li><li><strong>Egg-crate orthopedic base<\/strong><\/li><li><strong>Machine-washable sherpa cover<\/strong><\/li><li><strong>Waterproof non-slip base<\/strong><\/li><li><strong>CertiPUR-US certified foam<\/strong><\/li><\/ul>",
    "variants": [
      { "option1": "Medium (30x24\")", "price": "69.00", "compare_at_price": "89.00", "sku": "PV-BED-M", "inventory_quantity": 30, "requires_shipping": true },
      { "option1": "Large (40x30\")",  "price": "79.00", "compare_at_price": "99.00", "sku": "PV-BED-L", "inventory_quantity": 25, "requires_shipping": true },
      { "option1": "XL (50x36\")",     "price": "89.00", "compare_at_price": "119.00","sku": "PV-BED-XL","inventory_quantity": 20, "requires_shipping": true }
    ],
    "options": [{ "name": "Size", "values": ["Medium (30x24\")", "Large (40x30\")", "XL (50x36\")"] }],
    "metafields": [
      { "namespace": "seo", "key": "title", "value": "Orthopedic Memory Foam Dog Bed — Vet-Recommended Joint Support | PawVital", "type": "single_line_text_field" },
      { "namespace": "seo", "key": "description", "value": "4-inch orthopedic memory foam bed relieves joint pain for dogs of all sizes. Vet-recommended. Machine-washable cover. Free shipping.", "type": "single_line_text_field" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); p=d.get('product',{}); print(f'  ✅ Product: {p.get(\"title\",\"error\")} (ID: {p.get(\"id\",\"?\")})')"

# Product 3: Calming Wrap
api POST "products.json" '{
  "product": {
    "title": "Calming Anxiety Wrap for Dogs",
    "handle": "calming-anxiety-wrap-for-dogs",
    "vendor": "PawVital",
    "product_type": "Calming",
    "tags": "calming, bestseller",
    "published": true,
    "body_html": "<h2>Calm in Every Storm. Naturally.<\/h2><p>Drug-free, gentle pressure therapy that activates your dog'\''s parasympathetic nervous system — like a weighted blanket for anxious pets.<\/p><ul><li><strong>Works within minutes<\/strong><\/li><li><strong>Adjustable velcro fit<\/strong> — XS to XL breeds<\/li><li><strong>Machine washable<\/strong><\/li><li><strong>Drug-free & side-effect-free<\/strong><\/li><li><strong>Trusted by 10,000+ pet parents<\/strong><\/li><\/ul>",
    "variants": [
      { "option1": "XS", "price": "39.00", "compare_at_price": "49.00", "sku": "PV-CW-XS", "inventory_quantity": 40 },
      { "option1": "S",  "price": "39.00", "compare_at_price": "49.00", "sku": "PV-CW-S",  "inventory_quantity": 40 },
      { "option1": "M",  "price": "39.00", "compare_at_price": "49.00", "sku": "PV-CW-M",  "inventory_quantity": 35 },
      { "option1": "L",  "price": "39.00", "compare_at_price": "49.00", "sku": "PV-CW-L",  "inventory_quantity": 30 },
      { "option1": "XL", "price": "39.00", "compare_at_price": "49.00", "sku": "PV-CW-XL", "inventory_quantity": 25 }
    ],
    "options": [{ "name": "Size", "values": ["XS", "S", "M", "L", "XL"] }]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); p=d.get('product',{}); print(f'  ✅ Product: {p.get(\"title\",\"error\")} (ID: {p.get(\"id\",\"?\")})')"

# Product 4: Joint Supplement Chews
api POST "products.json" '{
  "product": {
    "title": "Hip & Joint Supplement Chews",
    "handle": "hip-joint-supplement-chews",
    "vendor": "PawVital",
    "product_type": "Supplements",
    "tags": "supplements, trending, vet-approved, new",
    "published": true,
    "body_html": "<h2>Move Better. Live Longer. Feel Great.<\/h2><p>Vet-formulated daily chews with Glucosamine 500mg, Chondroitin 400mg, MSM, and Omega-3. Soft chicken-flavored treat — 60 chews per bag.<\/p><ul><li><strong>Glucosamine 500mg<\/strong> — rebuilds cartilage<\/li><li><strong>Chondroitin 400mg<\/strong> — retains joint fluid<\/li><li><strong>MSM<\/strong> — natural anti-inflammatory<\/li><li><strong>Omega-3 fatty acids<\/strong> — coat and joint health<\/li><li><strong>60 chews per bag<\/strong> — 2-month supply under 50 lbs<\/li><\/ul>",
    "variants": [
      { "option1": "1 Bag (60 chews)",   "price": "34.00", "compare_at_price": "45.00", "sku": "PV-JS-1", "inventory_quantity": 80 },
      { "option1": "3 Bags (Save 15%)",  "price": "86.00", "compare_at_price": "135.00","sku": "PV-JS-3", "inventory_quantity": 50 }
    ],
    "options": [{ "name": "Pack", "values": ["1 Bag (60 chews)", "3 Bags (Save 15%)"] }],
    "metafields": [
      { "namespace": "seo", "key": "title", "value": "Hip & Joint Supplement Chews — Glucosamine & Chondroitin for Dogs | PawVital", "type": "single_line_text_field" },
      { "namespace": "seo", "key": "description", "value": "Vet-formulated joint chews with glucosamine, chondroitin, MSM and Omega-3. Soft chicken flavor. 60 chews per bag. Ships free over $49.", "type": "single_line_text_field" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); p=d.get('product',{}); print(f'  ✅ Product: {p.get(\"title\",\"error\")} (ID: {p.get(\"id\",\"?\")})')"

# ── 3. NAVIGATION ─────────────────────────────────────────
echo ""
echo "🧭  Creating navigation menus..."

# Main menu
api POST "menus.json" '{
  "menu": {
    "title": "Main Menu",
    "handle": "main-menu",
    "items": [
      { "title": "Shop All",    "type": "collection_link", "url": "\/collections\/all" },
      { "title": "Best Sellers","type": "collection_link", "url": "\/collections\/best-sellers" },
      { "title": "Hydration",   "type": "collection_link", "url": "\/collections\/hydration" },
      { "title": "Sleep",       "type": "collection_link", "url": "\/collections\/sleep" },
      { "title": "Calming",     "type": "collection_link", "url": "\/collections\/calming" },
      { "title": "Supplements", "type": "collection_link", "url": "\/collections\/supplements" },
      { "title": "Bundles",     "type": "collection_link", "url": "\/collections\/bundles" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Menu:', d.get('menu',{}).get('title','error'))"

# Footer shop links
api POST "menus.json" '{
  "menu": {
    "title": "Footer Shop",
    "handle": "footer-shop",
    "items": [
      { "title": "All Products", "type": "collection_link", "url": "\/collections\/all" },
      { "title": "Best Sellers", "type": "collection_link", "url": "\/collections\/best-sellers" },
      { "title": "Bundles",      "type": "collection_link", "url": "\/collections\/bundles" },
      { "title": "New Arrivals", "type": "collection_link", "url": "\/collections\/all?sort_by=created-descending" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Menu:', d.get('menu',{}).get('title','error'))"

# Footer help links
api POST "menus.json" '{
  "menu": {
    "title": "Footer Help",
    "handle": "footer-help",
    "items": [
      { "title": "FAQ",              "type": "page_link", "url": "\/pages\/faq" },
      { "title": "Shipping Policy",  "type": "policy_link", "url": "\/policies\/shipping-policy" },
      { "title": "Returns",          "type": "policy_link", "url": "\/policies\/refund-policy" },
      { "title": "Contact Us",       "type": "page_link", "url": "\/pages\/contact" }
    ]
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Menu:', d.get('menu',{}).get('title','error'))"

# ── 4. PAGES ──────────────────────────────────────────────
echo ""
echo "📄  Creating pages..."

api POST "pages.json" '{
  "page": {
    "title": "FAQ",
    "handle": "faq",
    "published": true,
    "body_html": "<h2>Frequently Asked Questions<\/h2><h3>Do you ship internationally?<\/h3><p>Currently we ship within the United States. International shipping is coming soon.<\/p><h3>What is your return policy?<\/h3><p>We offer a 30-day hassle-free return policy. If you are not satisfied for any reason, contact us and we will make it right.<\/p><h3>How long does shipping take?<\/h3><p>Standard shipping takes 3–7 business days. Expedited 2-day shipping is available at checkout.<\/p><h3>Are your products vet-approved?<\/h3><p>Yes. All PawVital products are reviewed and tested with veterinary input before we put them in the store.<\/p><h3>Is the supplement chew safe for puppies?<\/h3><p>The Hip & Joint Supplement Chews are formulated for adult dogs (1 year+). Consult your vet before giving supplements to puppies.<\/p>"
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Page:', d.get('page',{}).get('title','error'))"

api POST "pages.json" '{
  "page": {
    "title": "Contact Us",
    "handle": "contact",
    "published": true,
    "body_html": "<h2>We Are Here for You<\/h2><p>Have a question about your order, a product, or your pet? We would love to hear from you.<\/p><p><strong>Email:<\/strong> hello@pawvital.com<\/p><p><strong>Hours:<\/strong> Monday–Friday, 9am–5pm CST<\/p><p>We typically respond within 24 hours.<\/p>"
  }
}' | python3 -c "import sys,json; d=json.load(sys.stdin); print('  ✅ Page:', d.get('page',{}).get('title','error'))"

echo ""
echo "✅  PawVital store setup complete!"
echo ""
echo "Next steps:"
echo "  1. Upload pawvital-theme.zip in Shopify Admin → Online Store → Themes"
echo "  2. Assign hero images to each slider slide in Theme Customizer"
echo "  3. Set 'Best Sellers' as the Featured Collection on the homepage"
echo "  4. Add your hero images to each category card in Category Grid"
echo "  5. Configure payment provider and shipping zones"
echo "  6. Set up your domain and publish!"
