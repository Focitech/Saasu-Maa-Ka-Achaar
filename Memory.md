# Project Memory: Saasu Maa Website

## Feature Index
- Contact Emails & Contact Section: `done`
- SEO — Local & National Ranking: `done`
- Email OTP Auth (Resend & Supabase): `done`
- Password Auth (scrypt, strength validation, sanitization): `done`
- Admin Management Console & Paginated Orders: `done`
- Admin Product Catalog & Cloudinary Media: `done`
- WhatsApp Checkout & Order Dispatch: `done`
- Legal & Compliance Pages (Terms, Privacy, Refund, Shipping): `done`
- Dedicated Food Store (/products) & Universal Back Navigation: `done`
- UI / Styling (Sharp Corners): `done`


## Tech Stack & Specifications
- Framework: Next.js 16 (App Router, JavaScript, HTML5, Vanilla CSS)
- Database & Backend: Supabase (`@supabase/supabase-js`)
  - User / Public: `getSupabaseClient()` using `NEXT_PUBLIC_SUPABASE_ANON_KEY` or `SUPABASE_ANON_KEY` (RLS enforced)
  - Admin / Server: `getSupabaseAdmin()` using `SUPABASE_SERVICE_ROLE_KEY` (Server-only, bypasses RLS)
- Email Service: Resend (`resend` SDK) with sender `Saasu Maa's Food <otp@saasumaasfood.site>`
- Frontend: Client & Server components with category filters, dynamic 200g/400g/800g size selector, basket state, direct WhatsApp & Call ordering, passwordless OTP login/signup, customer account dashboard, admin management console
- Backend: Next.js Route Handlers (`/api/auth/*`, `/api/admin/*`, `/api/products`, `/api/orders`)
- Contact & Booking: `8979319003` (Phone & WhatsApp)
- Assets:
  - Official Price List: `/images/price-list.png`
  - Brand Posters: `/images/brand-poster.png`, `/images/logo.jpg`, `/images/billboard.png`, `/images/real-jars.png`
  - Product Artworks: `/images/products/mango.png`, `lahsun.png`, `lal-mirch.png`, `hari-mirch.png`, `lemon-jar.png`, `lemon.png`, `karonda.png`
- Repository: `https://github.com/Focitech/Saasu-Maa-Ka-Achaar.git` (main branch)

## Key Milestones
- Initialized Next.js setup with JavaScript and Vanilla CSS.
- Cropped and integrated all client WhatsApp images into high-res transparent/clean product creatives.
- Dual-tier Supabase architecture configured with idempotent SQL migrations.
- Integrated Resend email delivery with branded OTP templates and console fallback.
- Added `/login`, `/signup`, and `/account` pages with 6-digit OTP verification and 60s cooldown.
- Added separate `/admin` Management Console with KPI cards, paginated orders, and status updater.

## Feature: Contact Emails & Contact Section
- Status: done
- Purpose: Surface all 5 domain emails and let visitors send messages via email client
- Files: `src/app/page.js` (Contact Us section JSX), `src/app/globals.css` (contact section CSS)
- Behavior / key decisions:
  - 5 branded email cards: `sandhya@`, `ayush@`, `query@`, `help@`, `support@` at `saasumaasfood.site`
  - Email card grid: 4-col desktop, 2-col tablet, 1-col mobile; support@ card spans full width (dark maroon gradient)
  - Contact form uses `mailto:` link built on submit — no backend needed; opens user's email client
  - Footer "Get in Touch" also updated with `query@`, `support@`, `help@` links
- Config / env: None (mailto only)
- Known issues / TODO: None
- Last changed: 2026-09-21 — added contact section with domain emails

## Feature: SEO — Local & National Ranking
- Status: done
- Purpose: Rank #1 in Bareilly, top UP cities, and nationally for homemade achar searches
- Files:
  - `src/app/layout.js` — full metadata API (title, description, OG, Twitter, geo tags, 50+ keywords)
  - `src/app/sitemap.js` → auto-generates `/sitemap.xml`
  - `src/app/robots.js` → auto-generates `/robots.txt`
  - `src/app/page.js` — JSON-LD structured data (LocalBusiness + FoodEstablishment + Products + BreadcrumbList + WebSite schema)
- Behavior / key decisions:
  - Geo coordinates set to Bareilly (lat: 28.367, lng: 79.430), `geo.region: IN-UP`
  - `areaServed` in schema: 12 UP cities + state + country
  - Footer city list provides crawlable local keyword signals for 25+ cities
  - JSON-LD `@graph` includes LocalBusiness, WebSite, BreadcrumbList, Product offers
  - Open Graph + Twitter Cards configured for sharing previews
  - `canonical` set to production domain; both `hi-IN` / `en-IN` language alternates
  - `robots.txt` blocks `/api/` routes; sitemap linked
  - Next.js Smooth Scrolling: Added `data-scroll-behavior="smooth"` attribute to `<html>` and scoped CSS to `html[data-scroll-behavior="smooth"]` to eliminate route transition jank and console warnings.
- Config / env: Domain must be `saasumaasfood.site` in production
- Known issues / TODO:
  - Add Google Search Console verification token to layout.js `verification.google` when available
  - Submit sitemap.xml to Google Search Console manually after deploy
  - Create Google Business Profile for Bareilly to amplify local SEO
- Last changed: 2026-09-22 — added data-scroll-behavior="smooth" to html root and scoped CSS for Next.js route transitions

## Feature: Email OTP Auth (Resend & Supabase)
- Status: done
- Purpose: Passwordless customer login, registration, and session management via 6-digit email OTPs
- Files:
  - `src/app/login/page.js` — two-phase login flow (email -> 6-digit OTP grid) with auth gate redirect
  - `src/app/signup/page.js` — customer signup flow (full name, email, phone -> OTP verification) with auth gate redirect
  - `src/components/SpiroSpinner.js` — 36-ring spirograph geometric torus loading spinner matching blue-to-violet design
  - `src/proxy.js` — Next.js 16 route proxy protecting `/login` and `/signup` from authenticated users
  - `src/lib/auth.js` — OTP generation, HMAC-SHA256 hashing, session tokens, cookies, replay prevention
  - `src/lib/resend.js` — Resend API integration with branded HTML template & dev console fallback
  - `src/app/api/auth/send-otp/route.js` — endpoint with 60s cooldown per email
  - `src/app/api/auth/verify-otp/route.js` — atomic OTP verification, attempt counter (max 5), profile upsert
  - `src/app/api/auth/me/route.js` — session reader for navbar & customer context
  - `src/app/api/auth/logout/route.js` — session cookie invalidation
  - `supabase/schema.sql` & `supabase/auth_schema.sql` — idempotent schema with `public.profiles` and `public.email_otps`
- Behavior / key decisions:
  - Spirograph Geometric Torus Spinner: High-res SVG component (`<SpiroSpinner />`) with 36 rotated ellipses, opacity sinusoidal wave, and blue-to-violet linear gradient (`#1e40af` -> `#2563eb` -> `#6366f1` -> `#8b5cf6` -> `#d8b4fe`) replacing generic circular spinners across auth and admin.
  - Clean Navbar Brand: Removed the secondary English slogan `Saasu Maa's Food • The Taste of Tradition` from the top header to prevent vertical and horizontal brand crowding.
  - Auth Page Guard: `src/proxy.js` intercepts requests to `/login` and `/signup`. If a valid `sasumaa_auth_session` cookie exists, it automatically redirects the user to `/account` (or `/admin` for admins, or valid `redirect` param).
  - Zero-Flash Client Guard: `LoginForm` and `SignupForm` gate rendering behind `isCheckingAuth` and synchronously check `localStorage` cache for instant client-side redirection without form flash.
  - Idempotency & Replay Protection: OTP is deleted from DB immediately upon successful verification.
  - Rate Limiting: 60-second cooldown enforced per email before a new code can be generated.
  - Max Attempts: 5 attempts per OTP; increments atomically; expired/exhausted codes purged.
  - Session Management: Signed session tokens stored in secure, HTTP-only, SameSite=Lax cookie (`sasumaa_auth_session`).
  - Zero-Delay State Sync: Navbar and pages sync from local session storage cache instantly (0ms) upon login, while asynchronously revalidating live role/profile data from Supabase.
  - Hydration-Safe Mounting: Auth elements gate on `isMounted` state to eliminate SSR/CSR hydration mismatches.
  - High-Contrast Badges: `.nav-admin-btn` uses bold deep royal maroon (`#4A0E17`) and gold borders for 100% sharp readability against light navbar backgrounds.
  - Role-Aware Badges: Navbar dynamically displays `🛡️ Admin Console` for `role === 'admin'`, `👔 Staff` for `role === 'staff'`, or user's first name/account for customers.
  - Responsive Navbar & Mobile Drawer: Full-width edge-aligned navbar (`max-width: 100%; padding: 6px 28px`) positioning brand logo and Hindi title on the far-left edge; removed redundant contact number badge from top navbar to eliminate crowding (phone shortcuts remain prominent in announcement bar, floating widget, contact section, and mobile drawer). Two-tier mobile actions layout with full-width Auth button and 2-column Call & WhatsApp grid.
  - Circular SVG Logout Button: Modern circular exit icon (`[→`) positioned at the very far-right end of all navbar actions (after Order Online and Admin button), with animated crimson hover transition.
  - Graceful Fallback: In-memory store & console OTP logging active when local env keys are pending.
- Config / env:
  - `RESEND_API_KEY`: API key from resend.com
  - `RESEND_FROM_EMAIL`: `Saasu Maa's Food <otp@saasumaasfood.site>`
  - `AUTH_SECRET`: Secret key for session token HMAC signatures
  - `NEXT_PUBLIC_SUPABASE_URL` / `SUPABASE_URL`
  - `SUPABASE_SERVICE_ROLE_KEY`
- Known issues / TODO: None
- Last changed: 2026-09-22 — applied sanitizeInput/isValidEmail to send-otp and verify-otp API routes

## Feature: Password Auth (scrypt, strength validation, sanitization)
- Status: done
- Purpose: Allow customers to log in with email+password as an alternative to OTP; strong password policy enforced
- Files:
  - `src/lib/auth.js` — `hashPassword`, `verifyPassword` (crypto.scrypt, timing-safe), `sanitizeInput`, `isValidEmail`, `validatePasswordStrength`
  - `src/app/api/auth/login-password/route.js` — POST endpoint: sanitizes inputs, verifies password hash, dispatches OTP if account is OTP-only
  - `src/app/api/auth/setup-password/route.js` — POST endpoint: atomic OTP verification (`verifyAndConsumeOtp`), password strength validation, scrypt hashing, and session issue
  - `src/app/api/auth/set-password/route.js` — POST endpoint (auth required): validates strength, hashes and stores password for active session
  - `src/app/login/page.js` — two-tab UI: OTP mode and Password mode with integrated OTP verification on password setup form
  - `supabase/password_migration.sql` — idempotent: adds `password_hash text` column to `public.profiles`
- Behavior / key decisions:
  - Hashing: `crypto.scrypt` (Node built-in, no extra deps); format `scrypt$salt$hash`; timing-safe comparison via `crypto.timingSafeEqual`
  - Password policy: min 8 chars, 1 uppercase, 1 lowercase, 1 digit, 1 special char — enforced server-side and shown live on client
  - Sanitization: `sanitizeInput` strips HTML tags and control chars; applied to all auth API routes
  - User enumeration prevention: identical error message for unknown email and wrong password
  - Atomic OTP Password Setup: When an OTP-only account logs in with password, backend auto-sends 6-digit OTP to email. The setup form displays the 6-digit OTP input field directly with a live Resend countdown button, New Password, and Confirm Password. Submission atomically validates & consumes OTP via `verifyAndConsumeOtp` before updating password hash and issuing the session cookie.
  - Idempotency: password update uses atomic `UPDATE profiles SET password_hash WHERE id`
- Config / env: None (uses existing AUTH_SECRET indirectly via session)
- Known issues / TODO:
  - Add "Forgot Password" flow (OTP-based password reset using `purpose: 'reset'`)
- Last changed: 2026-09-22 — integrated 6-digit OTP verification field directly into password setup form with atomic backend verification

## Feature: Admin Management Console & Paginated Orders
- Status: done
- Purpose: Separate administration console for store owners to manage orders, update statuses, and audit payments
- Files:
  - `src/app/admin/page.js` — responsive admin console with KPI cards, tab views, all-in-one order cards view, table view switcher, and paginated orders
  - `src/app/globals.css` — `.admin-orders-cards-list`, `.admin-order-card-item`, status selectors, WhatsApp contact buttons, view switcher, and mobile media queries
  - `src/app/api/admin/orders/route.js` — paginated, indexed query endpoint with status filter & search
  - `src/app/api/admin/stats/route.js` — fast aggregation of total orders, revenue, and status breakdowns
  - `supabase/schema.sql` — orders & payments table with high-performance B-tree indexes
- Behavior / key decisions:
  - All-in-One Detail Card View (`viewMode: 'cards'`): Displays every single order detail (Ref, Date, Total, Customer, Clickable Phone, Full Address, Email, Itemized Pickles list, Order Status select, Payment Status select, Direct WhatsApp & Call buttons) on one screen without requiring horizontal scrolling.
  - Interactive View Switcher: Easy toggle between `📱 Cards` and `📊 Table` so admins can switch anytime on mobile or desktop.
  - Real-time Status Updates: In-card/in-table dropdowns for immediate PATCH update of order & payment statuses.
  - Idempotent Payments Table: Unique index on `idempotency_key` ensures zero duplicate transactions.
  - WhatsApp Direct Action: Direct link to contact customer on WhatsApp with prefilled order details and items summary.
- Config / env:
  - `SUPABASE_SERVICE_ROLE_KEY`: Required for admin data read/write
- Known issues / TODO: None
- Last changed: 2026-09-22 — added all-in-one Order Cards view with zero horizontal scroll and Cards/Table switcher

## Feature: Admin Product Catalog & Cloudinary Media
- Status: done
- Purpose: Admin dashboard to edit product descriptions, rates for 200g/400g/800g, toggle stock status, and upload high-res jar photos to Cloudinary
- Files:
  - `src/app/admin/products/page.js` — interactive catalog grid, stock toggles, edit drawer modal, and photo uploader
  - `src/app/globals.css` — flexible product grid (`repeat(auto-fill, minmax(min(100%, 280px), 1fr))`), full-width mobile edit drawer modal, and stacked upload controls
  - `src/app/api/admin/products/route.js` — GET, POST, and PATCH endpoints for product data with Supabase persistence and fallback
  - `src/app/api/admin/upload/route.js` — multipart image upload endpoint with Cloudinary buffer streaming and dev fallback
  - `src/lib/cloudinary.js` — Cloudinary v2 SDK configuration and upload helper
  - `src/app/admin/page.js` — tab navigation and top bar link to `/admin/products`
- Behavior / key decisions:
  - Responsive Catalog & Drawer: Grid adapts cleanly from desktop multi-columns down to single column on mobile screens <= 600px; slide-in edit modal expands to 100% viewport width with stacked upload preview, inputs, and touch-friendly action buttons.
  - Dynamic Multi-Size Rates: Stores 200g, 400g, and 800g rate mapping for all varieties in Supabase `products.rates` JSONB column.
  - Quick Stock Toggle: Instant PATCH toggle for `in_stock` with optimistic UI update and toast feedback.
  - Cloudinary Image Delivery: Direct server-side upload stream to folder `saasumaa_products` with auto webp/jpg optimization; falls back to dev base64 preview when Cloudinary keys are unconfigured.
  - Idempotent Product Upsert: Product IDs generated from slugified names; updates use atomic `adminClient.from('products').update()` keyed by `id`.
- Config / env:
  - `CLOUDINARY_CLOUD_NAME`: Cloudinary cloud name
  - `CLOUDINARY_API_KEY`: Cloudinary API key
  - `CLOUDINARY_API_SECRET`: Cloudinary API secret
- Known issues / TODO: None
- Last changed: 2026-12-29 — updated jar weight sizes from 250g/500g/1kg to 200g/400g/800g across catalog, API, admin, legal, and schema

## Feature: WhatsApp Checkout & Order Dispatch
- Status: done
- Purpose: Save order to Supabase and immediately redirect customer to WhatsApp with full order details prefilled
- Files: `src/app/page.js`, `src/app/api/orders/route.js`
- Behavior / key decisions:
  - Atomic Order Sync: When user clicks "Confirm Order on WhatsApp", `handleOrderSubmit` first posts order payload to `/api/orders` (recording it in Supabase for the Admin Console).
  - WhatsApp Deep Link: Pre-formats a structured WhatsApp message including Order ID (`SM-XXXXXX`), Customer Name, Phone, Delivery Address, Itemized pickle list with sizes/weights, and Total Amount.
  - Popup Blocker Safe: Uses `window.location.href = waUrl` with `encodeURIComponent` instead of `window.open` to ensure seamless opening of WhatsApp native app on Android/iOS without browser popup blocks.
  - Offline Fallback: If network error occurs during `/api/orders` post, client still executes WhatsApp redirection with local cart details so no customer order is lost.
- Config / env: WhatsApp business number `918979319003`
- Known issues / TODO: None
- Last changed: 2026-09-22 — added automatic WhatsApp redirection with prefilled order details on order confirmation

## Feature: Legal & Compliance Pages (Terms, Privacy, Refund, Shipping)
- Status: done
- Purpose: Full consumer & eCommerce legal compliance under IT Act 2000, DPDP Act 2023, and Consumer Protection (E-Commerce) Rules 2020 for food products
- Files:
  - `src/components/LegalLayout.js` — unified brand layout with hero header, switcher chips, and storefront navigation
  - `src/app/terms/page.js` — Terms & Conditions covering handcrafted food standards, pricing, ordering, Bareilly jurisdiction
  - `src/app/privacy/page.js` — Privacy Policy covering zero data selling, scrypt password security, Supabase/Resend storage, and DPDP rights
  - `src/app/refund/page.js` — Refund & Cancellation policy covering food hygiene, 100% transit damage replacement, and 5-7 day bank refunds
  - `src/app/shipping/page.js` — Shipping & Delivery policy covering Bareilly local, UP regional, and Pan-India courier transit times
  - `src/app/globals.css` — `.legal-page-wrap`, `.legal-content-card`, `.legal-tab-chip`, 4-column `.footer-grid`
  - `src/app/page.js` — 4-column footer with dedicated "Customer & Legal" section and footer-bottom policy links
  - `src/app/sitemap.js` — legal pages included for Google crawler indexing
- Behavior / key decisions:
  - FSSAI & Food Hygiene Alignment: Outlines why opened pickle jars are non-returnable, while guaranteeing 100% free replacement or refund for in-transit bottle breakage/leakage with 48h WhatsApp notice.
  - Zero Data-Selling Pledge: Explicit declaration under Indian DPDP Act 2023 that customer contact and address data is never leased or sold.
  - Interactive Tab Switcher: Customers can jump seamlessly across all 4 legal policies with one tap.
- Config / env: None
- Known issues / TODO: None
- Last changed: 2026-09-22 — published complete legal compliance suite (Terms, Privacy, Refund, Shipping) with footer integration and sitemap inclusion

## Feature: Dedicated Food Store (/products) & Universal Back Navigation
- Status: done
- Purpose: Extensible multi-department food store page with category filters and site-wide back navigation
- Files:
  - `src/components/BackButton.js` — universal back button using Next.js `router.back()` with fallback href
  - `src/app/products/page.js` — dedicated category-wise food store with size selector, cart drawer, direct WhatsApp ordering, and future food department teasers
  - `src/components/LegalLayout.js` — back button integration for all legal pages (/terms, /privacy, /refund, /shipping)
  - `src/app/login/page.js`, `src/app/signup/page.js`, `src/app/account/page.js` — back button integration for customer auth
  - `src/app/admin/page.js`, `src/app/admin/products/page.js` — back button integration for admin portals
  - `src/app/page.js` — storefront links in desktop navbar, mobile drawer, hero banner CTA, and footer
  - `src/app/globals.css` — `.universal-back-btn` pill styles and `.products-store-page` responsive grid
  - `src/app/sitemap.js` — `/products` route indexed with priority 0.9
- Behavior / key decisions:
  - Universal Back Navigation: Uses `window.history.length > 1 ? router.back() : router.push(fallbackHref)` ensuring users never get stranded when navigating directly to a deep page.
  - Extensible Food Departments: 5 top-level department tabs (`🌶️ Homemade Achaar` [Active], `🫓 Desi Papad & Fryums` [Coming Soon], `🍯 Chutneys & Murabba` [Coming Soon], `🌾 Hand-Ground Spices` [Coming Soon], `🍪 Traditional Snacks & Namkeen` [Coming Soon]).
  - Pickle Sub-Category Chips: In-depth pickle variety filter chips (`All`, `Mango`, `Classic`, `Spicy`, `Digestive`, `Special`) for instant client-side filtering.
  - Direct WhatsApp Pre-ordering: Upcoming department teasers include "Notify Me on WhatsApp" pre-filled inquiry buttons; product cards include direct WhatsApp order links with size selection.
  - Full Basket & Cart Drawer: Standalone cart state, item increment/decrement, and WhatsApp order checkout modal identical to home page.
- Config / env: WhatsApp business phone `918979319003`
- Known issues / TODO: None
- Last changed: 2026-09-22 — published dedicated food store (/products) and universal BackButton across all pages

## Feature: UI / Styling
- Status: done
- Purpose: Vanilla CSS design system and responsive layout across storefront, auth, legal, and admin pages
- Files: `src/app/globals.css`, `src/app/page.module.css`, `src/app/account/page.js`
- Behavior / key decisions:
  - Styling approach: Vanilla CSS (`globals.css` design tokens, no Tailwind)
  - Sharp corners: `--radius-sm`, `--radius-md`, `--radius-lg` set to `0`, and UI `border-radius` values set to `0` globally across cards, buttons, inputs, modals, pills, and badges
  - Preserved `border-radius: 50%` only on `.auth-spinner` (loader ring) and circular brand logo emblems (`logo.jpg`)
  - Compact footer: full-width container (`padding: 0 28px` desktop, `20px` tablet, `14px` mobile), tighter vertical padding/gaps/typography (`0.78rem`), wider contact column (`1.35fr`), inline delivery city list, removed duplicate policy row from `.footer-bottom`, and added `Developed by Focitech` link (`https://focitech.in`) on home and store footers
- Config / env: None
- Known issues / TODO: None
- Last changed: 2026-12-29 — added Developed by Focitech link to home and store footers
