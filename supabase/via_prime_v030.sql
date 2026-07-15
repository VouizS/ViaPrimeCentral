-- VIA PRIME v0.3.0
-- Execute este arquivo no SQL Editor do projeto Supabase.
-- Antes de usar em producao, revise as politicas com a equipe.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'customer'
    check (role in ('customer', 'driver', 'admin')),
  full_name text,
  phone text,
  driver_approved boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  driver_id uuid not null unique references public.profiles(id) on delete cascade,
  model text not null,
  color text not null,
  plate text not null,
  passenger_capacity integer not null default 4
    check (passenger_capacity between 1 and 8),
  luggage_capacity text,
  payment_methods text[] not null default '{}',
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.driver_locations (
  driver_id uuid primary key references public.profiles(id) on delete cascade,
  is_online boolean not null default false,
  status text not null default 'offline'
    check (
      status in (
        'offline',
        'available',
        'receiving_request',
        'going_to_pickup',
        'waiting_for_passenger',
        'in_ride',
        'paused'
      )
    ),
  latitude double precision,
  longitude double precision,
  heading double precision not null default 0,
  accuracy_m double precision,
  updated_at timestamptz not null default now()
);

create table if not exists public.ride_requests (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id) on delete restrict,
  driver_id uuid references public.profiles(id) on delete set null,
  pickup_latitude double precision not null,
  pickup_longitude double precision not null,
  pickup_address text,
  destination_latitude double precision not null,
  destination_longitude double precision not null,
  destination_address text,
  passenger_count integer not null default 1
    check (passenger_count between 1 and 8),
  baggage_type text,
  baggage_count integer not null default 0
    check (baggage_count >= 0),
  stops jsonb not null default '[]'::jsonb,
  notes text,
  payment_method text,
  status text not null default 'requested'
    check (
      status in (
        'requested',
        'accepted',
        'driver_on_the_way',
        'driver_arrived',
        'in_progress',
        'completed',
        'cancelled'
      )
    ),
  created_at timestamptz not null default now(),
  accepted_at timestamptz,
  started_at timestamptz,
  completed_at timestamptz,
  updated_at timestamptz not null default now()
);

create table if not exists public.ride_events (
  id bigint generated always as identity primary key,
  ride_id uuid not null references public.ride_requests(id) on delete cascade,
  actor_id uuid references public.profiles(id) on delete set null,
  event_type text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists vehicles_set_updated_at on public.vehicles;
create trigger vehicles_set_updated_at
before update on public.vehicles
for each row execute function public.set_updated_at();

drop trigger if exists rides_set_updated_at on public.ride_requests;
create trigger rides_set_updated_at
before update on public.ride_requests
for each row execute function public.set_updated_at();

create or replace function public.handle_new_via_prime_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  requested_role text;
begin
  requested_role := coalesce(new.raw_user_meta_data ->> 'role', 'customer');

  if requested_role not in ('customer', 'driver') then
    requested_role := 'customer';
  end if;

  insert into public.profiles (id, role, full_name, phone)
  values (
    new.id,
    requested_role,
    new.raw_user_meta_data ->> 'full_name',
    new.phone
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created_via_prime on auth.users;
create trigger on_auth_user_created_via_prime
after insert on auth.users
for each row execute function public.handle_new_via_prime_user();

create or replace function public.is_approved_driver()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'driver'
      and driver_approved = true
  );
$$;

create or replace function public.accept_ride_request(p_ride_id uuid)
returns public.ride_requests
language plpgsql
security definer
set search_path = public
as $$
declare
  accepted_ride public.ride_requests;
begin
  if not public.is_approved_driver() then
    raise exception 'Motorista nao autorizado';
  end if;

  update public.ride_requests
  set
    driver_id = auth.uid(),
    status = 'accepted',
    accepted_at = now(),
    updated_at = now()
  where id = p_ride_id
    and status = 'requested'
    and driver_id is null
  returning * into accepted_ride;

  if accepted_ride.id is null then
    raise exception 'Solicitacao indisponivel';
  end if;

  insert into public.ride_events (
    ride_id,
    actor_id,
    event_type
  )
  values (
    accepted_ride.id,
    auth.uid(),
    'ride_accepted'
  );

  return accepted_ride;
end;
$$;

alter table public.profiles enable row level security;
alter table public.vehicles enable row level security;
alter table public.driver_locations enable row level security;
alter table public.ride_requests enable row level security;
alter table public.ride_events enable row level security;

drop policy if exists "profiles_select_own" on public.profiles;
create policy "profiles_select_own"
on public.profiles
for select
to authenticated
using (id = auth.uid());

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own"
on public.profiles
for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

drop policy if exists "vehicles_select_active" on public.vehicles;
create policy "vehicles_select_active"
on public.vehicles
for select
to authenticated
using (active = true or driver_id = auth.uid());

drop policy if exists "vehicles_manage_own" on public.vehicles;
create policy "vehicles_manage_own"
on public.vehicles
for all
to authenticated
using (driver_id = auth.uid())
with check (driver_id = auth.uid());

drop policy if exists "driver_locations_select_online" on public.driver_locations;
create policy "driver_locations_select_online"
on public.driver_locations
for select
to authenticated
using (is_online = true or driver_id = auth.uid());

drop policy if exists "driver_locations_manage_own" on public.driver_locations;
create policy "driver_locations_manage_own"
on public.driver_locations
for all
to authenticated
using (driver_id = auth.uid())
with check (
  driver_id = auth.uid()
  and public.is_approved_driver()
);

drop policy if exists "rides_insert_customer" on public.ride_requests;
create policy "rides_insert_customer"
on public.ride_requests
for insert
to authenticated
with check (
  customer_id = auth.uid()
  and driver_id is null
  and status = 'requested'
);

drop policy if exists "rides_select_participants" on public.ride_requests;
create policy "rides_select_participants"
on public.ride_requests
for select
to authenticated
using (
  customer_id = auth.uid()
  or driver_id = auth.uid()
  or (
    status = 'requested'
    and public.is_approved_driver()
  )
);

drop policy if exists "rides_customer_cancel" on public.ride_requests;
create policy "rides_customer_cancel"
on public.ride_requests
for update
to authenticated
using (
  customer_id = auth.uid()
  and status in ('requested', 'accepted')
)
with check (
  customer_id = auth.uid()
  and status in ('requested', 'cancelled')
);

drop policy if exists "rides_driver_update_assigned" on public.ride_requests;
create policy "rides_driver_update_assigned"
on public.ride_requests
for update
to authenticated
using (
  driver_id = auth.uid()
  and public.is_approved_driver()
)
with check (
  driver_id = auth.uid()
  and public.is_approved_driver()
);

drop policy if exists "events_select_participants" on public.ride_events;
create policy "events_select_participants"
on public.ride_events
for select
to authenticated
using (
  exists (
    select 1
    from public.ride_requests ride
    where ride.id = ride_events.ride_id
      and (
        ride.customer_id = auth.uid()
        or ride.driver_id = auth.uid()
      )
  )
);

drop policy if exists "events_insert_participants" on public.ride_events;
create policy "events_insert_participants"
on public.ride_events
for insert
to authenticated
with check (
  actor_id = auth.uid()
  and exists (
    select 1
    from public.ride_requests ride
    where ride.id = ride_events.ride_id
      and (
        ride.customer_id = auth.uid()
        or ride.driver_id = auth.uid()
      )
  )
);

grant execute on function public.accept_ride_request(uuid) to authenticated;
