-- VIA PRIME v0.3.1
-- Execute depois do schema via_prime_v030.sql.
-- Viagens longas permanecem em revisao manual ate a frota confirmar:
-- 1. limite que separa corrida local e viagem longa;
-- 2. valor por km ou tabela por destino;
-- 3. se os valores incluem ida e volta.

create table if not exists public.fare_rules (
  id integer primary key default 1 check (id = 1),
  base_fare numeric(12,2) not null default 20.00,
  included_distance_km numeric(10,2) not null default 5.00,
  extra_km_rate numeric(12,2) not null default 2.50,
  free_wait_minutes_per_stop integer not null default 10,
  wait_minute_rate numeric(12,2) not null default 1.00,
  fleet_commission_rate numeric(6,5) not null default 0.10,
  quote_validity_minutes integer not null default 10,
  long_trip_mode text not null default 'manual_review'
    check (long_trip_mode in ('manual_review', 'per_km', 'route_table')),
  long_trip_threshold_km numeric(10,2),
  long_trip_rate_per_km numeric(12,2),
  long_trip_round_trip boolean,
  updated_at timestamptz not null default now()
);

insert into public.fare_rules (
  id,
  base_fare,
  included_distance_km,
  extra_km_rate,
  free_wait_minutes_per_stop,
  wait_minute_rate,
  fleet_commission_rate,
  quote_validity_minutes,
  long_trip_mode,
  long_trip_threshold_km,
  long_trip_rate_per_km,
  long_trip_round_trip
)
values (
  1,
  20.00,
  5.00,
  2.50,
  10,
  1.00,
  0.10,
  10,
  'manual_review',
  null,
  null,
  null
)
on conflict (id) do update set
  base_fare = excluded.base_fare,
  included_distance_km = excluded.included_distance_km,
  extra_km_rate = excluded.extra_km_rate,
  free_wait_minutes_per_stop = excluded.free_wait_minutes_per_stop,
  wait_minute_rate = excluded.wait_minute_rate,
  fleet_commission_rate = excluded.fleet_commission_rate,
  quote_validity_minutes = excluded.quote_validity_minutes,
  updated_at = now();

create table if not exists public.long_trip_routes (
  id uuid primary key default gen_random_uuid(),
  origin_label text not null,
  destination_label text not null,
  one_way_price numeric(12,2),
  round_trip_price numeric(12,2),
  active boolean not null default true,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (one_way_price is not null or round_trip_price is not null)
);

create table if not exists public.fare_quotes (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete restrict,
  ride_id uuid references public.ride_requests(id) on delete set null,
  trip_type text not null default 'local'
    check (trip_type in ('local', 'intercity')),
  status text not null default 'quoted'
    check (status in ('quoted', 'manual_review', 'expired', 'paid', 'cancelled')),
  distance_km numeric(10,3),
  duration_minutes numeric(10,2),
  stop_count integer not null default 0,
  reserved_wait_minutes integer not null default 0,
  free_wait_minutes integer not null default 0,
  billable_wait_minutes integer not null default 0,
  base_fare numeric(12,2),
  distance_charge numeric(12,2),
  wait_reserve_charge numeric(12,2),
  total numeric(12,2),
  currency text not null default 'BRL',
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.driver_wallets (
  driver_id uuid primary key references public.profiles(id) on delete cascade,
  balance numeric(14,2) not null default 0,
  currency text not null default 'BRL',
  updated_at timestamptz not null default now()
);

create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null references public.profiles(id) on delete restrict,
  ride_id uuid references public.ride_requests(id) on delete set null,
  transaction_type text not null
    check (transaction_type in ('top_up', 'commission', 'commission_refund', 'admin_adjustment')),
  amount numeric(14,2) not null,
  balance_before numeric(14,2) not null,
  balance_after numeric(14,2) not null,
  idempotency_key text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.ride_wait_events (
  id uuid primary key default gen_random_uuid(),
  ride_id uuid not null references public.ride_requests(id) on delete cascade,
  driver_id uuid not null references public.profiles(id) on delete restrict,
  stop_index integer not null default 0,
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  start_latitude double precision,
  start_longitude double precision,
  end_latitude double precision,
  end_longitude double precision,
  free_minutes integer not null default 10,
  billable_minutes integer not null default 0,
  charged_amount numeric(12,2) not null default 0,
  status text not null default 'running'
    check (status in ('running', 'completed', 'cancelled', 'review'))
);

create table if not exists public.payment_intents (
  id uuid primary key default gen_random_uuid(),
  quote_id uuid not null references public.fare_quotes(id) on delete restrict,
  ride_id uuid references public.ride_requests(id) on delete set null,
  customer_id uuid not null references public.profiles(id) on delete restrict,
  provider text,
  provider_reference text,
  method text not null check (method in ('pix', 'card')),
  amount numeric(12,2) not null,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'failed', 'cancelled', 'refunded', 'partially_refunded')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.calculate_via_prime_quote(
  p_distance_km numeric,
  p_duration_minutes numeric,
  p_stop_count integer,
  p_reserved_wait_minutes integer,
  p_intercity boolean default false
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  rules public.fare_rules;
  excess_km numeric;
  free_wait integer;
  billable_wait integer;
  distance_charge numeric;
  wait_charge numeric;
  total_value numeric;
begin
  select * into rules from public.fare_rules where id = 1;

  if p_intercity then
    return jsonb_build_object(
      'status', 'manual_review',
      'trip_type', 'intercity',
      'distance_km', p_distance_km,
      'duration_minutes', p_duration_minutes,
      'total', null,
      'long_trip_round_trip', rules.long_trip_round_trip
    );
  end if;

  excess_km := greatest(0, coalesce(p_distance_km, 0) - rules.included_distance_km);
  free_wait := greatest(0, coalesce(p_stop_count, 0)) * rules.free_wait_minutes_per_stop;
  billable_wait := greatest(0, coalesce(p_reserved_wait_minutes, 0) - free_wait);
  distance_charge := excess_km * rules.extra_km_rate;
  wait_charge := billable_wait * rules.wait_minute_rate;
  total_value := rules.base_fare + distance_charge + wait_charge;

  return jsonb_build_object(
    'status', 'quoted',
    'trip_type', 'local',
    'base_fare', rules.base_fare,
    'included_distance_km', rules.included_distance_km,
    'extra_km_rate', rules.extra_km_rate,
    'distance_km', p_distance_km,
    'duration_minutes', p_duration_minutes,
    'excess_distance_km', excess_km,
    'distance_charge', distance_charge,
    'free_wait_minutes', free_wait,
    'billable_wait_minutes', billable_wait,
    'wait_charge', wait_charge,
    'total', total_value,
    'fleet_commission', total_value * rules.fleet_commission_rate,
    'expires_at', now() + make_interval(mins => rules.quote_validity_minutes)
  );
end;
$$;

alter table public.fare_rules enable row level security;
alter table public.long_trip_routes enable row level security;
alter table public.fare_quotes enable row level security;
alter table public.driver_wallets enable row level security;
alter table public.wallet_transactions enable row level security;
alter table public.ride_wait_events enable row level security;
alter table public.payment_intents enable row level security;

drop policy if exists "fare_rules_read_authenticated" on public.fare_rules;
create policy "fare_rules_read_authenticated"
on public.fare_rules
for select
to authenticated
using (true);

drop policy if exists "long_trip_routes_read_active" on public.long_trip_routes;
create policy "long_trip_routes_read_active"
on public.long_trip_routes
for select
to authenticated
using (active = true);

drop policy if exists "fare_quotes_read_own" on public.fare_quotes;
create policy "fare_quotes_read_own"
on public.fare_quotes
for select
to authenticated
using (customer_id = auth.uid());

drop policy if exists "fare_quotes_insert_own" on public.fare_quotes;
create policy "fare_quotes_insert_own"
on public.fare_quotes
for insert
to authenticated
with check (customer_id = auth.uid());

drop policy if exists "driver_wallet_read_own" on public.driver_wallets;
create policy "driver_wallet_read_own"
on public.driver_wallets
for select
to authenticated
using (driver_id = auth.uid());

drop policy if exists "wallet_transactions_read_own" on public.wallet_transactions;
create policy "wallet_transactions_read_own"
on public.wallet_transactions
for select
to authenticated
using (driver_id = auth.uid());

drop policy if exists "wait_events_read_participants" on public.ride_wait_events;
create policy "wait_events_read_participants"
on public.ride_wait_events
for select
to authenticated
using (
  driver_id = auth.uid()
  or exists (
    select 1
    from public.ride_requests ride
    where ride.id = ride_wait_events.ride_id
      and ride.customer_id = auth.uid()
  )
);

drop policy if exists "payment_intents_read_own" on public.payment_intents;
create policy "payment_intents_read_own"
on public.payment_intents
for select
to authenticated
using (customer_id = auth.uid());

grant execute on function public.calculate_via_prime_quote(
  numeric,
  numeric,
  integer,
  integer,
  boolean
) to authenticated;
