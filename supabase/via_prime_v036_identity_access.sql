-- VIA PRIME v0.3.6
-- Fundacao de contas, perfis e banco real.
-- Revisar no Supabase antes de aplicar em producao.

create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key,
  role text not null check (role in ('customer', 'driver', 'fleet_admin', 'support')),
  display_name text not null default '',
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.fleet_settings (
  id uuid primary key default gen_random_uuid(),
  fleet_name text not null default 'Via Prime',
  base_fare numeric(12,2) not null default 20.00,
  included_km numeric(12,2) not null default 5.00,
  extra_km_rate numeric(12,2) not null default 2.50,
  free_wait_minutes integer not null default 10,
  wait_minute_rate numeric(12,2) not null default 1.00,
  fleet_commission_percent numeric(5,2) not null default 10.00,
  intercity_mode text not null default 'manual_quote',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (profile_id)
);

create table if not exists public.drivers (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  approval_status text not null default 'pending' check (approval_status in ('pending', 'approved', 'blocked')),
  document_number text,
  cnh_number text,
  cnh_expires_at date,
  address text,
  photo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (profile_id)
);

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.drivers(id) on delete cascade,
  plate text not null,
  model text not null default '',
  color text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.driver_wallets (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.drivers(id) on delete cascade,
  balance numeric(12,2) not null default 0.00,
  is_blocked boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (driver_id)
);

create table if not exists public.ride_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid references public.customers(id) on delete set null,
  driver_id uuid references public.drivers(id) on delete set null,
  status text not null default 'requested' check (status in ('requested','accepted','driver_on_way','driver_arrived','in_progress','completed','cancelled')),
  pickup_label text not null default '',
  destination_label text not null default '',
  estimated_distance_km numeric(12,2),
  estimated_minutes integer,
  estimated_total numeric(12,2),
  final_total numeric(12,2),
  fleet_commission numeric(12,2),
  driver_earning numeric(12,2),
  payment_method text,
  requested_at timestamptz not null default now(),
  completed_at timestamptz,
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ride_status_events (
  id uuid primary key default gen_random_uuid(),
  ride_id uuid not null references public.ride_requests(id) on delete cascade,
  status text not null,
  actor_profile_id uuid references public.profiles(id) on delete set null,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.wallet_ledger (
  id uuid primary key default gen_random_uuid(),
  wallet_id uuid not null references public.driver_wallets(id) on delete cascade,
  driver_id uuid not null references public.drivers(id) on delete cascade,
  ride_id uuid references public.ride_requests(id) on delete set null,
  entry_type text not null check (entry_type in ('credit', 'debit', 'commission', 'adjustment')),
  amount numeric(12,2) not null,
  balance_before numeric(12,2) not null,
  balance_after numeric(12,2) not null,
  responsible_profile_id uuid references public.profiles(id) on delete set null,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.ride_payments (
  id uuid primary key default gen_random_uuid(),
  ride_id uuid not null references public.ride_requests(id) on delete cascade,
  amount numeric(12,2) not null,
  method text,
  status text not null default 'pending' check (status in ('pending', 'confirmed', 'failed', 'refunded')),
  confirmed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.notification_preferences (
  profile_id uuid primary key references public.profiles(id) on delete cascade,
  ride_alerts boolean not null default true,
  wallet_alerts boolean not null default true,
  fleet_alerts boolean not null default true,
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.fleet_settings enable row level security;
alter table public.customers enable row level security;
alter table public.drivers enable row level security;
alter table public.vehicles enable row level security;
alter table public.driver_wallets enable row level security;
alter table public.wallet_ledger enable row level security;
alter table public.ride_requests enable row level security;
alter table public.ride_status_events enable row level security;
alter table public.ride_payments enable row level security;
alter table public.notification_preferences enable row level security;

create or replace function public.current_profile_role()
returns text
language sql
stable
as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.is_fleet_admin()
returns boolean
language sql
stable
as $$
  select coalesce(public.current_profile_role() in ('fleet_admin', 'support'), false)
$$;

drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin" on public.profiles for select
using (id = auth.uid() or public.is_fleet_admin());

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin" on public.profiles for update
using (id = auth.uid() or public.is_fleet_admin())
with check (id = auth.uid() or public.is_fleet_admin());

drop policy if exists "fleet_settings_select_authenticated" on public.fleet_settings;
create policy "fleet_settings_select_authenticated" on public.fleet_settings for select
using (auth.uid() is not null);

drop policy if exists "fleet_settings_admin_write" on public.fleet_settings;
create policy "fleet_settings_admin_write" on public.fleet_settings for all
using (public.is_fleet_admin())
with check (public.is_fleet_admin());

drop policy if exists "customers_select_own_or_admin" on public.customers;
create policy "customers_select_own_or_admin" on public.customers for select
using (profile_id = auth.uid() or public.is_fleet_admin());

drop policy if exists "customers_write_own_or_admin" on public.customers;
create policy "customers_write_own_or_admin" on public.customers for all
using (profile_id = auth.uid() or public.is_fleet_admin())
with check (profile_id = auth.uid() or public.is_fleet_admin());

drop policy if exists "drivers_select_own_or_admin" on public.drivers;
create policy "drivers_select_own_or_admin" on public.drivers for select
using (profile_id = auth.uid() or public.is_fleet_admin());

drop policy if exists "drivers_write_own_or_admin" on public.drivers;
create policy "drivers_write_own_or_admin" on public.drivers for all
using (profile_id = auth.uid() or public.is_fleet_admin())
with check (profile_id = auth.uid() or public.is_fleet_admin());

drop policy if exists "vehicles_select_driver_or_admin" on public.vehicles;
create policy "vehicles_select_driver_or_admin" on public.vehicles for select
using (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = vehicles.driver_id and d.profile_id = auth.uid())
);

drop policy if exists "vehicles_write_driver_or_admin" on public.vehicles;
create policy "vehicles_write_driver_or_admin" on public.vehicles for all
using (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = vehicles.driver_id and d.profile_id = auth.uid())
)
with check (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = vehicles.driver_id and d.profile_id = auth.uid())
);

drop policy if exists "driver_wallets_select_driver_or_admin" on public.driver_wallets;
create policy "driver_wallets_select_driver_or_admin" on public.driver_wallets for select
using (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = driver_wallets.driver_id and d.profile_id = auth.uid())
);

drop policy if exists "driver_wallets_admin_write" on public.driver_wallets;
create policy "driver_wallets_admin_write" on public.driver_wallets for all
using (public.is_fleet_admin())
with check (public.is_fleet_admin());

drop policy if exists "wallet_ledger_select_driver_or_admin" on public.wallet_ledger;
create policy "wallet_ledger_select_driver_or_admin" on public.wallet_ledger for select
using (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = wallet_ledger.driver_id and d.profile_id = auth.uid())
);

drop policy if exists "wallet_ledger_admin_insert" on public.wallet_ledger;
create policy "wallet_ledger_admin_insert" on public.wallet_ledger for insert
with check (public.is_fleet_admin());

drop policy if exists "ride_requests_select_related_or_admin" on public.ride_requests;
create policy "ride_requests_select_related_or_admin" on public.ride_requests for select
using (
  public.is_fleet_admin()
  or exists (select 1 from public.customers c where c.id = ride_requests.customer_id and c.profile_id = auth.uid())
  or exists (select 1 from public.drivers d where d.id = ride_requests.driver_id and d.profile_id = auth.uid())
);

drop policy if exists "ride_requests_customer_insert" on public.ride_requests;
create policy "ride_requests_customer_insert" on public.ride_requests for insert
with check (
  public.is_fleet_admin()
  or exists (select 1 from public.customers c where c.id = customer_id and c.profile_id = auth.uid())
);

drop policy if exists "ride_requests_related_update" on public.ride_requests;
create policy "ride_requests_related_update" on public.ride_requests for update
using (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = ride_requests.driver_id and d.profile_id = auth.uid())
  or exists (select 1 from public.customers c where c.id = ride_requests.customer_id and c.profile_id = auth.uid())
)
with check (
  public.is_fleet_admin()
  or exists (select 1 from public.drivers d where d.id = ride_requests.driver_id and d.profile_id = auth.uid())
  or exists (select 1 from public.customers c where c.id = ride_requests.customer_id and c.profile_id = auth.uid())
);

drop policy if exists "notification_preferences_own_or_admin" on public.notification_preferences;
create policy "notification_preferences_own_or_admin" on public.notification_preferences for all
using (profile_id = auth.uid() or public.is_fleet_admin())
with check (profile_id = auth.uid() or public.is_fleet_admin());

create index if not exists idx_profiles_role on public.profiles(role);
create index if not exists idx_drivers_profile_id on public.drivers(profile_id);
create index if not exists idx_customers_profile_id on public.customers(profile_id);
create index if not exists idx_vehicles_driver_id on public.vehicles(driver_id);
create index if not exists idx_wallet_ledger_driver_id on public.wallet_ledger(driver_id);
create index if not exists idx_ride_requests_customer_id on public.ride_requests(customer_id);
create index if not exists idx_ride_requests_driver_id on public.ride_requests(driver_id);
create index if not exists idx_ride_requests_status on public.ride_requests(status);
