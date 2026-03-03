-- Run this in Supabase Dashboard → SQL Editor
-- RoboAlchmist: products, categories, cart, orders, inquiries
-- Startup-standard security: rely on RLS + Supabase Auth (anonymous sign-in).

create extension if not exists pgcrypto;

-- Categories (for sidebar and landing sections)
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name text not null,
  "order" int default 0
);

-- Products
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text,
  description text,
  price int not null,
  original_price int,
  category text not null,
  image_url text,
  badge text,
  rating numeric(2,1) default 4.5,
  rating_count int default 0,
  featured boolean default false,
  created_at timestamptz default now()
);

-- Admin allowlist (industry practice): only these users can manage products & uploads
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz default now()
);

-- Cart (secure): tied to authenticated user (anonymous auth is fine)
create table if not exists public.cart_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid references public.products(id) on delete cascade,
  quantity int default 1,
  created_at timestamptz default now(),
  unique(user_id, product_id)
);

-- Orders (secure): tied to authenticated user
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  email text not null,
  total int not null,
  status text default 'pending',
  created_at timestamptz default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid references public.orders(id) on delete cascade,
  product_id uuid references public.products(id),
  quantity int not null,
  price int not null
);

-- Contact form
create table if not exists public.inquiries (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text,
  message text,
  created_at timestamptz default now()
);

-- RLS
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.admin_users enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.inquiries enable row level security;

-- Drop old/demo policies if rerun
drop policy if exists "categories read" on public.categories;
drop policy if exists "products read" on public.products;
drop policy if exists "cart_items all by session" on public.cart_items;
drop policy if exists "orders insert" on public.orders;
drop policy if exists "order_items insert" on public.order_items;
drop policy if exists "inquiries insert" on public.inquiries;
drop policy if exists "admin_users select own" on public.admin_users;

-- Storage policies (may already exist)
drop policy if exists "product-images read" on storage.objects;
drop policy if exists "product-images insert admin" on storage.objects;
drop policy if exists "product-images update admin" on storage.objects;
drop policy if exists "product-images delete admin" on storage.objects;

create policy "categories read" on public.categories for select using (true);
create policy "products read" on public.products for select using (true);

-- Admin helper for RLS checks
create or replace function public.is_admin()
returns boolean
language sql
stable
as $$
  select exists (
    select 1 from public.admin_users au
    where au.user_id = auth.uid()
  );
$$;

-- Only admins can create/update/delete products
create policy "products insert admin" on public.products
  for insert
  with check (public.is_admin());

create policy "products update admin" on public.products
  for update
  using (public.is_admin())
  with check (public.is_admin());

create policy "products delete admin" on public.products
  for delete
  using (public.is_admin());

-- Admin list is private; user can only see own row (optional)
create policy "admin_users select own" on public.admin_users
  for select using (user_id = auth.uid());

create policy "cart_items read own" on public.cart_items
  for select using (user_id = auth.uid());
create policy "cart_items insert own" on public.cart_items
  for insert with check (user_id = auth.uid());
create policy "cart_items update own" on public.cart_items
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "cart_items delete own" on public.cart_items
  for delete using (user_id = auth.uid());

create policy "orders read own" on public.orders
  for select using (user_id = auth.uid());
create policy "orders insert own" on public.orders
  for insert with check (user_id = auth.uid());

create policy "order_items read own" on public.order_items
  for select using (exists (
    select 1 from public.orders o
    where o.id = order_items.order_id and o.user_id = auth.uid()
  ));
create policy "order_items insert own" on public.order_items
  for insert with check (exists (
    select 1 from public.orders o
    where o.id = order_items.order_id and o.user_id = auth.uid()
  ));

create policy "inquiries insert" on public.inquiries for insert with check (true);

-- Storage (product-images bucket): public read, admin write
create policy "product-images read" on storage.objects
  for select
  using (bucket_id = 'product-images');

create policy "product-images insert admin" on storage.objects
  for insert
  with check (bucket_id = 'product-images' and public.is_admin());

create policy "product-images update admin" on storage.objects
  for update
  using (bucket_id = 'product-images' and public.is_admin())
  with check (bucket_id = 'product-images' and public.is_admin());

create policy "product-images delete admin" on storage.objects
  for delete
  using (bucket_id = 'product-images' and public.is_admin());

-- Atomic cart increment
create or replace function public.add_to_cart(p_product_id uuid, p_delta int default 1)
returns void
language plpgsql
as $$
begin
  insert into public.cart_items (user_id, product_id, quantity)
  values (auth.uid(), p_product_id, greatest(1, p_delta))
  on conflict (user_id, product_id)
  do update set quantity = public.cart_items.quantity + greatest(1, p_delta);
end;
$$;

-- Atomic order placement from cart
create or replace function public.place_order(p_email text)
returns uuid
language plpgsql
as $$
declare
  v_order_id uuid;
  v_total int;
begin
  if p_email is null or length(trim(p_email)) < 3 then
    raise exception 'email_required';
  end if;

  select coalesce(sum(p.price * ci.quantity), 0)::int
    into v_total
  from public.cart_items ci
  join public.products p on p.id = ci.product_id
  where ci.user_id = auth.uid();

  if v_total <= 0 then
    raise exception 'cart_empty';
  end if;

  insert into public.orders (user_id, email, total, status)
  values (auth.uid(), trim(p_email), v_total, 'pending')
  returning id into v_order_id;

  insert into public.order_items (order_id, product_id, quantity, price)
  select v_order_id, ci.product_id, ci.quantity, p.price
  from public.cart_items ci
  join public.products p on p.id = ci.product_id
  where ci.user_id = auth.uid();

  delete from public.cart_items where user_id = auth.uid();

  return v_order_id;
end;
$$;

-- Seed categories
insert into public.categories (slug, name, "order") values
  ('all', 'All Products', 0),
  ('drones', 'Drones', 1),
  ('training', 'Training', 2),
  ('iot', 'IoT Projects', 2),
  ('diy', 'DIY Kits', 3),
  ('parts', 'Parts & Accessories', 4)
on conflict (slug) do nothing;

-- Seed products (match existing store look)
insert into public.products (name, category, price, original_price, image_url, badge, rating, rating_count, featured) values
  ('FPV Racing Frame 5" — Carbon Fiber', 'drones', 1299, 1799, 'https://images.unsplash.com/photo-1521405924368-64c5b84bec60?w=500&q=80', 'hot', 4.9, 128, true),
  ('Brushless Motor 2306 — 2450KV (Set of 4)', 'drones', 599, 750, 'https://images.unsplash.com/photo-1521405924368-64c5b84bec60?w=500&q=80', 'hot', 4.8, 167, true),
  ('F4 Flight Controller — Betaflight Ready', 'drones', 1599, null, 'https://images.unsplash.com/photo-1521405924368-64c5b84bec60?w=500&q=80', null, 4.9, 98, false),
  ('30A BLHeli ESC — 4-in-1 Board', 'drones', 890, null, 'https://images.unsplash.com/photo-1521405924368-64c5b84bec60?w=500&q=80', 'new', 4.7, 54, false),
  ('FPV Goggles — 5.8GHz 40CH HD', 'drones', 2499, null, 'https://images.unsplash.com/photo-1521405924368-64c5b84bec60?w=500&q=80', null, 4.8, 76, false),
  ('Student Micro Drone', 'training', 2499, null, 'https://images.unsplash.com/photo-1506947411487-a56738267384?q=80&w=800&auto=format&fit=crop', null, 4.8, 45, false),
  ('Beginner Radio Tx', 'training', 1899, null, 'https://images.unsplash.com/photo-1473968512647-3e447244af8f?q=80&w=800&auto=format&fit=crop', null, 4.7, 32, false),
  ('Carbon FPV Frame 5"', 'drones', 1299, null, 'https://images.unsplash.com/photo-1527977966376-1c8408f9f108?q=80&w=800&auto=format&fit=crop', null, 4.9, 100, true),
  ('2306 Brushless Motors', 'drones', 599, null, 'https://images.unsplash.com/photo-1508614589041-895b88991e3e?q=80&w=800&auto=format&fit=crop', null, 4.8, 80, true),
  ('ESP32 Dev Board — Dual Core Wi-Fi + Bluetooth', 'iot', 349, null, 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80', 'new', 5.0, 312, true),
  ('Smart Weather Kit', 'iot', 1150, null, 'https://images.unsplash.com/photo-1517077304055-6e89abbf09b0?q=80&w=800&auto=format&fit=crop', null, 4.6, 63, false),
  ('Raspberry Pi 4 Model B — 4GB RAM', 'iot', 4499, null, 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80', null, 5.0, 445, true),
  ('NodeMCU ESP8266 — Wi-Fi Module Board', 'iot', 199, null, 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80', 'hot', 4.6, 289, false),
  ('LoRa SX1278 Module — 433MHz Long Range', 'iot', 799, null, 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80', 'new', 4.7, 63, false),
  ('Arduino MKR WiFi 1010 — Cloud Ready', 'iot', 3499, null, 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&q=80', null, 4.9, 81, false),
  ('4WD Robot Car Kit — Arduino Controlled', 'diy', 1099, 1499, 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500&q=80', 'sale', 4.8, 89, true),
  ('Arduino Uno Starter Kit — 30+ Components', 'diy', 799, null, 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=500&q=80', 'hot', 4.9, 204, true),
  ('6-DOF Robotic Arm Kit — Servo Controlled', 'diy', 1499, null, 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500&q=80', null, 4.7, 47, false),
  ('Line Follower Robot Kit — Beginner Friendly', 'diy', 599, null, 'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=500&q=80', 'new', 4.8, 132, false),
  ('Ultimate Starter Kit', 'diy', 3450, null, 'https://images.unsplash.com/photo-1553406830-ef2513451d76?q=80&w=800&auto=format&fit=crop', null, 4.8, 90, false),
  ('4WD Robot Chassis', 'diy', 850, null, 'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?q=80&w=800&auto=format&fit=crop', null, 4.7, 55, false),
  ('0.96" OLED Display Module — I2C SSD1306', 'parts', 149, null, 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=500&q=80', null, 4.6, 321, false),
  ('37-in-1 Sensor Module Kit for Arduino', 'parts', 899, 1199, 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=500&q=80', 'new', 4.9, 213, true),
  ('Jumper Wire Bundle — M/F/F Pack 120pcs', 'parts', 249, null, 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=500&q=80', null, 4.5, 412, false),
  ('830-Point Breadboard — Full Size', 'parts', 179, null, 'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?w=500&q=80', null, 4.7, 278, false);
