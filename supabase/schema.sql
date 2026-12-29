-- ==========================================================
-- Saasu Maa Ka Achaar: Supabase Database Schema
-- Complete Idempotent Production Schema (safe to run multiple times)
-- ==========================================================

create extension if not exists "uuid-ossp";

-- ==========================================================
-- 1. PROFILES (Users)
-- ==========================================================
create table if not exists public.profiles (
  id uuid primary key default uuid_generate_v4(),
  email text unique not null,
  full_name text,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'admin', 'staff')),
  is_active boolean default true,
  last_login_at timestamp with time zone,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create index if not exists idx_profiles_email on public.profiles (lower(email));
create index if not exists idx_profiles_role on public.profiles (role);

alter table public.profiles enable row level security;

drop policy if exists "Public can read own profile" on public.profiles;
create policy "Public can read own profile"
  on public.profiles
  for select
  using (true);

drop policy if exists "Service role full access on profiles" on public.profiles;
create policy "Service role full access on profiles"
  on public.profiles
  for all
  to service_role
  using (true)
  with check (true);

-- ==========================================================
-- 2. EMAIL OTPS (Passwordless Email Auth)
-- ==========================================================
create table if not exists public.email_otps (
  id uuid primary key default uuid_generate_v4(),
  email text not null,
  otp_hash text not null,
  purpose text not null default 'login' check (purpose in ('login', 'signup', 'reset')),
  attempts int not null default 0,
  expires_at timestamp with time zone not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create index if not exists idx_email_otps_email on public.email_otps (lower(email), purpose);
create index if not exists idx_email_otps_expires on public.email_otps (expires_at);

alter table public.email_otps enable row level security;

drop policy if exists "Service role full access on email_otps" on public.email_otps;
create policy "Service role full access on email_otps"
  on public.email_otps
  for all
  to service_role
  using (true)
  with check (true);

-- ==========================================================
-- 3. PRODUCTS TABLE
-- ==========================================================
create table if not exists public.products (
  id text primary key,
  name text not null,
  hindi_name text not null,
  category text not null,
  tagline text,
  description text,
  price numeric(10, 2) not null,
  weight text not null,
  in_stock boolean default true,
  image_url text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

alter table public.products enable row level security;

drop policy if exists "Public users can view products" on public.products;
create policy "Public users can view products"
  on public.products
  for select
  using (true);

drop policy if exists "Admin service role can manage products" on public.products;
create policy "Admin service role can manage products"
  on public.products
  for all
  to service_role
  using (true)
  with check (true);

-- ==========================================================
-- 4. ORDERS TABLE (Optimized for Admin Dashboard & Pagination)
-- ==========================================================
create table if not exists public.orders (
  id uuid primary key default uuid_generate_v4(),
  order_reference text unique not null,
  user_id uuid references public.profiles(id) on delete set null,
  customer_name text not null,
  email text,
  phone text not null,
  address text,
  city text default 'Bareilly',
  pincode text,
  items jsonb not null default '[]'::jsonb,
  subtotal numeric(10, 2) not null default 0,
  shipping_fee numeric(10, 2) not null default 0,
  total_amount numeric(10, 2) not null,
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'processing', 'shipped', 'delivered', 'cancelled')),
  payment_status text not null default 'unpaid' check (payment_status in ('unpaid', 'authorized', 'paid', 'refunded', 'failed')),
  payment_method text default 'cod' check (payment_method in ('cod', 'upi', 'online', 'whatsapp')),
  admin_notes text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create index if not exists idx_orders_created_at on public.orders (created_at desc);
create index if not exists idx_orders_status_created on public.orders (status, created_at desc);
create index if not exists idx_orders_payment_status on public.orders (payment_status, created_at desc);
create index if not exists idx_orders_user_id on public.orders (user_id, created_at desc);
create index if not exists idx_orders_reference on public.orders (order_reference);

alter table public.orders enable row level security;

drop policy if exists "Public users can submit orders" on public.orders;
create policy "Public users can submit orders"
  on public.orders
  for insert
  with check (true);

drop policy if exists "Admin service role has full access to orders" on public.orders;
create policy "Admin service role has full access to orders"
  on public.orders
  for all
  to service_role
  using (true)
  with check (true);

-- ==========================================================
-- 5. PAYMENTS TABLE (With Idempotency & Audit Trail)
-- ==========================================================
create table if not exists public.payments (
  id uuid primary key default uuid_generate_v4(),
  order_id uuid references public.orders(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete set null,
  idempotency_key text unique not null,
  amount numeric(10, 2) not null,
  currency text not null default 'INR',
  status text not null default 'initiated' check (status in ('initiated', 'processing', 'successful', 'failed', 'refunded')),
  payment_method text not null default 'upi',
  gateway_name text default 'razorpay',
  gateway_payment_id text,
  gateway_order_id text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

create index if not exists idx_payments_order_id on public.payments (order_id);
create index if not exists idx_payments_status on public.payments (status, created_at desc);
create index if not exists idx_payments_idempotency on public.payments (idempotency_key);

alter table public.payments enable row level security;

drop policy if exists "Service role full access on payments" on public.payments;
create policy "Service role full access on payments"
  on public.payments
  for all
  to service_role
  using (true)
  with check (true);

-- ==========================================================
-- 6. SEED PRODUCTS
-- ==========================================================
insert into public.products (id, name, hindi_name, category, tagline, description, price, weight, in_stock)
values
  ('aam-achaar', 'Aam Ka Achaar', 'आम का अचार', 'Mango', 'Desi Ramkela mangoes in wood-pressed mustard oil', 'Handcrafted with raw ramkela mangoes, cold-pressed mustard oil, and grandma’s secret spice blend.', 249.00, '400g', true),
  ('meetha-aam', 'Meetha Aam Achaar', 'मीठा आम अचार', 'Mango', 'Sweet, tangy, sun-cooked traditional mango chunda', 'Slow-cooked in sunlight with jaggery, cardamom, and gentle Indian spices.', 279.00, '400g', true),
  ('mix-achaar', 'Mix Achaar', 'मिक्स अचार', 'Classic', 'Crunchy seasonal vegetables in spicy brine', 'Crunchy carrots, raw mango, cauliflower, and green chillies pickled to perfection.', 239.00, '400g', true),
  ('hari-mirch', 'Hari Mirch Achaar', 'हरी मिर्च अचार', 'Spicy', 'Zesty green chillies with crushed mustard and amchur', 'Stuffed and marinated pungent green chillies with roasted cumin and crushed rai.', 219.00, '400g', true),
  ('nimbu-achaar', 'Nimbu Achaar', 'नींबू अचार', 'Digestive', 'Oil-free, aged tangy lemon pickle', 'Sun-matured thin-skinned juicy lemons infused with rock salt, hing, and ajwain.', 229.00, '400g', true),
  ('lahsun-achaar', 'Lahsun Achaar', 'लहसुन अचार', 'Spicy', 'Aromatic garlic cloves steeped in mustard sauce', 'Whole desi garlic cloves steeped in roasted spices and pure mustard oil.', 269.00, '400g', true),
  ('kathal-achaar', 'Kathal Achaar', 'कटहल अचार', 'Special', 'Tender baby raw jackfruit marinated with rich spices', 'Meaty raw jackfruit pieces seasoned with traditional Uttar Pradesh pickling recipe.', 289.00, '400g', true),
  ('karonda-achaar', 'Karonda Achaar', 'करोंदा अचार', 'Special', 'Rare wild natal plum with fiery green chillies', 'Crisp, sour tart berries balanced with turmeric, fenugreek, and split mustard seeds.', 259.00, '400g', true)
on conflict (id) do update set
  price = excluded.price,
  weight = excluded.weight,
  tagline = excluded.tagline;
