# Project: Macedonian AI-Powered Marketplace (Universal Selling Hub)
**Core Goal:** A centralized platform for Instagram sellers in Macedonia to automate storefront creation, product importing via AI, and featured product boosting.

---

## 🛠 Tech Stack & Infrastructure (The 2026 "Simple" Monolith)
- **Framework:** Ruby on Rails 8 (The Majestic Monolith)
- **Frontend:** Tailwinds CSS + Hotwire/Turbo (No separate React/Flutter Web)
- **Database:** PostgreSQL (Self-hosted on VPS via Docker/Kamal)
- **Background Jobs:** Solid Queue (Rails 8 default, database-backed)
- **Image Storage:** Cloudflare R2 (S3-compatible, $0 egress fees)
- **Auth:** Rails 8 Built-in Authentication (`bin/rails generate authentication`)
- **Deployment:** Kamal 2 (Zero-downtime to Hetzner VPS)
- **Hosting:** Hetzner Cloud (CX22 Plan - ~€5/mo)

---

## 🎯 High-Level Architecture Rules for Cursor AI
1. **Single Language Focus:** Keep everything within the Rails ecosystem. Do not suggest Python or Node.js microservices.
2. **AI-First Importer:** Use Gemini 1.5 Flash (or GPT-4o-mini) to parse Instagram captions into structured JSON (Name, Price in MKD, Category).
3. **No-Redis Backgrounding:** Use `Solid Queue` for fetching Instagram media to keep the server RAM usage low.
4. **Macedonian Context:**
   - Default currency: **MKD (Denars)**.
   - Support for both Cyrillic and Latin script parsing in captions.
   - Price extraction must handle formats like "1200 den", "1.200 mkd", "cena 1200".

---

## 🏗 Database Schema Requirements
### Users (Sellers)
- `email`, `password_digest`
- `store_name:string`
- `instagram_handle:string`
- `tier:integer` (0: Free, 1: Basic, 2: Pro)
- `featured_credits:integer` (For boosting products)

### Products
- `user_id:integer` (Foreign Key)
- `name:string`
- `description:text`
- `price:integer` (Store in Denars)
- `category:string`
- `status:string` (Draft, Active, Sold)
- `featured_until:datetime` (For the Boost system)
- `instagram_post_id:string` (To prevent duplicate imports)
- *Attachment:* `has_one_attached :main_image` (Active Storage to Cloudflare R2)

---

## 🚀 Step-by-Step Implementation Plan

### Phase 1: Setup
1. Initialize Rails 8: `rails new mk_market --database=postgresql --css=tailwind`
2. Generate Auth: `bin/rails generate authentication`
3. Configure Active Storage for Cloudflare R2 in `storage.yml`.

### Phase 2: The Instagram AI Engine
1. Create `SyncInstagramJob`.
2. Logic: Fetch media from Instagram Graph API -> Pass caption to AI -> Create `Product` record -> Download image to R2.
3. Use `ActiveJob` retries to handle API rate limits.

### Phase 3: Seller Dashboard & Tiers
1. Create a "Sync Now" button that triggers the background job.
2. Implement a validation: `if user.free_tier? && user.products.count >= 10`.
3. Build the public marketplace gallery (SEO-optimized Server Side Rendering).

### Phase 4: The Boost System
1. Add a "Boost Product" button.
2. Logic: If user has credits, set `featured_until = 48.hours.from_now`.
3. Homepage Query: `Product.order(featured_until: :desc, created_at: :desc)`.

### Phase 5: Deployment
1. Initialize Kamal: `kamal init`.
2. Configure `deploy.yml` for Hetzner VPS and Docker Hub.
3. Deploy: `kamal setup`.

---

## ⚠️ Critical Constraints for AI (Cursor)
- **Do not** use `Devise` for auth; use the new Rails 8 native generator.
- **Do not** use `Sidekiq`; use `Solid Queue`.
- **Do not** use `S3`; use `Cloudflare R2` configuration.
- Always prefer **server-side rendering** with Turbo over client-side JS.