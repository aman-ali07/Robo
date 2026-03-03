# RoboAlchmist – Drones E‑commerce Landing

Static HTML/CSS/JS landing + store with **Supabase** as the backend. No build step; open `index.html` or run a local server.

## Tech stack

- **Frontend:** Plain HTML, CSS, and JavaScript (no React/Next.js).
- **Backend:** [Supabase](https://supabase.com) (Postgres, Auth optional, Storage optional).

This stack is a good fit for a simple, fast site and easy hosting (any static host). You can move to **React or Next.js** later if you need a bigger app (admin dashboard, SSR, complex state); for a basic landing + store, vanilla + Supabase is enough.

## Setup

1. **Create a Supabase project** at [supabase.com](https://supabase.com) → New project.

2. **Run the schema**  
   In Supabase Dashboard → **SQL Editor**, run the contents of `supabase/schema.sql`. This creates tables and seed data.

3. **Enable anonymous sign-ins (recommended)**  
   Supabase Dashboard → **Authentication** → **Providers** (or Auth settings) → enable **Anonymous sign-ins**.  
   This lets the frontend safely own cart/orders with real `auth.uid()` enforced by RLS (no visible login UX).

3. **Configure the client**  
   In `js/supabase.js`, set your project URL and anon key:
   - Dashboard → **Settings** → **API**  
   - Copy **Project URL** and **anon public** key into `SUPABASE_URL` and `SUPABASE_ANON_KEY`.

4. **Serve the site**  
   From the project folder:
   ```bash
   python3 -m http.server 8080
   ```
   Open `http://localhost:8080`. Use `index.html` (fullscreen landing), `preview.html` (scrollable home), or `store.html` (product list).

## Pages

| Page          | Role |
|---------------|------|
| `index.html`  | Fullscreen landing; products per section from Supabase; cart count. |
| `preview.html`| Scrollable home; featured products + contact form → Supabase. |
| `store.html`  | Product grid, filters, sort; add to cart → Supabase. |
| `cart.html`   | Cart from Supabase; place order → `orders` + `order_items`. |

## Supabase tables

- **products** – Catalog (category, price, image_url, badge, rating, featured).
- **categories** – For sidebar (seed only; counts come from products).
- **cart_items** – Session cart (`session_id` from `localStorage`).
- **orders** / **order_items** – Checkout.
- **inquiries** – Contact form submissions.

Cart uses a browser `session_id` (no auth required). Replace with Supabase Auth later if you want user accounts.
