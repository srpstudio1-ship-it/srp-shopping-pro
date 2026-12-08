-- SRP Shopping Pro production marketplace schema.
-- Apply only after the selected Supabase project reports ACTIVE_HEALTHY.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  role text not null default 'customer' check (role in ('customer','seller','admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vendors (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references public.profiles(id) on delete restrict,
  store_name text not null,
  email text not null,
  phone text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','suspended')),
  rating numeric(3,2) not null default 0 check (rating between 0 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  vendor_id uuid not null references public.vendors(id) on delete restrict,
  title text not null,
  slug text not null unique,
  category text not null,
  description text not null default '',
  price numeric(12,2) not null check (price > 0),
  mrp numeric(12,2) not null check (mrp >= price),
  stock integer not null default 0 check (stock >= 0),
  image_url text,
  status text not null default 'draft' check (status in ('draft','active','archived')),
  rating numeric(3,2) not null default 0 check (rating between 0 and 5),
  sales_count bigint not null default 0 check (sales_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  recipient_name text not null,
  phone text not null,
  line1 text not null,
  line2 text,
  city text not null,
  state text not null,
  postal_code text not null,
  country text not null default 'India',
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.cart_items (
  user_id uuid not null references public.profiles(id) on delete cascade,
  product_id uuid not null references public.products(id) on delete cascade,
  quantity integer not null check (quantity between 1 and 100),
  updated_at timestamptz not null default now(),
  primary key(user_id, product_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  user_id uuid not null references public.profiles(id) on delete restrict,
  address_snapshot jsonb not null,
  subtotal numeric(12,2) not null check (subtotal >= 0),
  shipping_fee numeric(12,2) not null default 0 check (shipping_fee >= 0),
  discount numeric(12,2) not null default 0 check (discount >= 0),
  total numeric(12,2) not null check (total >= 0),
  payment_method text not null check (payment_method in ('COD','UPI','CARD','NETBANKING')),
  payment_status text not null default 'pending' check (payment_status in ('pending','authorized','paid','failed','refunded')),
  status text not null default 'placed' check (status in ('placed','confirmed','packed','shipped','out_for_delivery','delivered','cancelled','returned')),
  tracking_number text,
  courier_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  product_id uuid references public.products(id) on delete set null,
  vendor_id uuid not null references public.vendors(id) on delete restrict,
  product_title text not null,
  unit_price numeric(12,2) not null check (unit_price > 0),
  quantity integer not null check (quantity > 0),
  created_at timestamptz not null default now()
);

create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete restrict,
  provider text not null check (provider in ('razorpay','cashfree','manual')),
  provider_order_id text unique,
  provider_payment_id text unique,
  amount numeric(12,2) not null check (amount > 0),
  currency text not null default 'INR',
  status text not null default 'created' check (status in ('created','authorized','captured','failed','refunded')),
  signature_verified boolean not null default false,
  raw_event jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.shipment_events (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  courier_name text,
  tracking_number text,
  event_status text not null,
  event_description text,
  event_time timestamptz not null default now(),
  raw_event jsonb
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  order_id uuid references public.orders(id) on delete set null,
  rating integer not null check (rating between 1 and 5),
  title text,
  body text,
  is_verified_purchase boolean not null default false,
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  created_at timestamptz not null default now(),
  unique(product_id,user_id)
);

create index if not exists products_catalog_idx on public.products(status, category, created_at desc);
create index if not exists products_vendor_idx on public.products(vendor_id);
create index if not exists orders_customer_idx on public.orders(user_id, created_at desc);
create index if not exists orders_status_idx on public.orders(status, created_at desc);
create index if not exists order_items_vendor_idx on public.order_items(vendor_id, order_id);
create index if not exists shipment_events_order_idx on public.shipment_events(order_id, event_time desc);
create index if not exists reviews_product_idx on public.reviews(product_id, status, created_at desc);

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['profiles','vendors','products','cart_items','orders','payment_transactions'] loop
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format('create trigger set_updated_at before update on public.%I for each row execute function public.set_updated_at()', t);
  end loop;
end;
$$;

alter table public.profiles enable row level security;
alter table public.vendors enable row level security;
alter table public.products enable row level security;
alter table public.addresses enable row level security;
alter table public.cart_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.payment_transactions enable row level security;
alter table public.shipment_events enable row level security;
alter table public.reviews enable row level security;

-- Customers can only read/update their own profile; role changes are reserved for trusted server/admin code.
grant select on public.profiles to authenticated;
grant insert (id,full_name,phone) on public.profiles to authenticated;
grant update (full_name,phone) on public.profiles to authenticated;
create policy "profile_read_own" on public.profiles for select to authenticated using ((select auth.uid()) = id);
create policy "profile_create_own" on public.profiles for insert to authenticated with check ((select auth.uid()) = id and role = 'customer');
create policy "profile_update_own" on public.profiles for update to authenticated using ((select auth.uid()) = id) with check ((select auth.uid()) = id);

grant select on public.vendors to authenticated;
grant insert (owner_id,store_name,email,phone) on public.vendors to authenticated;
create policy "vendor_read_own" on public.vendors for select to authenticated using (owner_id = (select auth.uid()));
create policy "vendor_apply_own" on public.vendors for insert to authenticated with check (owner_id = (select auth.uid()) and status = 'pending');

grant select on public.products to anon, authenticated;
grant insert (vendor_id,title,slug,category,description,price,mrp,stock,image_url,status) on public.products to authenticated;
grant update (title,slug,category,description,price,mrp,stock,image_url,status) on public.products to authenticated;
create policy "active_products_public_read" on public.products for select to anon, authenticated using (status = 'active');
create policy "seller_read_own_products" on public.products for select to authenticated using (exists (select 1 from public.vendors v where v.id = vendor_id and v.owner_id = (select auth.uid()) and v.status = 'approved'));
create policy "seller_create_own_products" on public.products for insert to authenticated with check (exists (select 1 from public.vendors v where v.id = vendor_id and v.owner_id = (select auth.uid()) and v.status = 'approved'));
create policy "seller_update_own_products" on public.products for update to authenticated using (exists (select 1 from public.vendors v where v.id = vendor_id and v.owner_id = (select auth.uid()) and v.status = 'approved')) with check (exists (select 1 from public.vendors v where v.id = vendor_id and v.owner_id = (select auth.uid()) and v.status = 'approved'));

grant select, insert, update, delete on public.addresses to authenticated;
create policy "address_own_all" on public.addresses for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select, insert, update, delete on public.cart_items to authenticated;
create policy "cart_own_all" on public.cart_items for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select on public.orders to authenticated;
create policy "customer_read_own_orders" on public.orders for select to authenticated using (user_id = (select auth.uid()));
grant select on public.order_items to authenticated;
create policy "customer_read_own_order_items" on public.order_items for select to authenticated using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid())));
create policy "seller_read_own_order_items" on public.order_items for select to authenticated using (exists (select 1 from public.vendors v where v.id = vendor_id and v.owner_id = (select auth.uid())));

grant select on public.payment_transactions to authenticated;
create policy "customer_read_own_payments" on public.payment_transactions for select to authenticated using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid())));
grant select on public.shipment_events to authenticated;
create policy "customer_read_own_shipments" on public.shipment_events for select to authenticated using (exists (select 1 from public.orders o where o.id = order_id and o.user_id = (select auth.uid())));

grant select on public.reviews to anon, authenticated;
grant insert (product_id,user_id,order_id,rating,title,body) on public.reviews to authenticated;
create policy "published_reviews_public_read" on public.reviews for select to anon, authenticated using (status = 'published');
create policy "customer_create_own_review" on public.reviews for insert to authenticated with check (user_id = (select auth.uid()) and status = 'pending');

-- The service role is used only on the server for payment verification, stock reservation,
-- order writes, admin actions, and courier webhooks. Never expose it in browser code.
