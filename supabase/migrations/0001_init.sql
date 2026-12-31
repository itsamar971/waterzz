-- Waterzz: initial schema, roles, and Row Level Security
-- Run in Supabase SQL editor or via `supabase db push`.

-- ---------- Enums ----------
create type user_role as enum ('customer', 'driver', 'admin');
create type tanker_status as enum ('available', 'busy', 'offline');
create type booking_status as enum (
  'pending', 'accepted', 'rejected', 'on_the_way', 'arrived', 'delivered', 'cancelled'
);

-- ---------- Tables ----------
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text,
  email       text,
  phone       text,
  avatar_url  text,
  role        user_role not null default 'customer',
  is_blocked  boolean not null default false,
  created_at  timestamptz not null default now()
);

create table public.tankers (
  id               uuid primary key default gen_random_uuid(),
  driver_id        uuid references public.profiles(id) on delete set null,
  registration_no  text not null unique,
  name             text not null,
  capacity_litres  integer not null check (capacity_litres > 0),
  price_per_litre  numeric(10,2) not null check (price_per_litre >= 0),
  status           tanker_status not null default 'offline',
  current_lat      double precision,
  current_lng      double precision,
  location_updated_at timestamptz,
  created_at       timestamptz not null default now()
);

create table public.bookings (
  id             uuid primary key default gen_random_uuid(),
  customer_id    uuid not null references public.profiles(id) on delete cascade,
  tanker_id      uuid not null references public.tankers(id) on delete restrict,
  pickup_address text not null,
  pickup_lat     double precision,
  pickup_lng     double precision,
  litres         integer not null check (litres > 0),
  amount         numeric(10,2) not null default 0,
  scheduled_at   timestamptz not null,
  status         booking_status not null default 'pending',
  cancel_reason  text,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create index bookings_customer_idx on public.bookings(customer_id);
create index bookings_tanker_idx on public.bookings(tanker_id);
create index bookings_status_idx on public.bookings(status);

-- ---------- Helper functions ----------
create or replace function public.current_role_is(r user_role)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = r and p.is_blocked = false
  );
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select public.current_role_is('admin');
$$;

-- Tanker ids owned by the signed-in driver.
create or replace function public.driver_tanker_ids()
returns setof uuid language sql stable security definer set search_path = public as $$
  select t.id from public.tankers t where t.driver_id = auth.uid();
$$;

-- ---------- Triggers ----------
-- New Google sign-ins get a profile row automatically as a customer.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name, email, avatar_url)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name'),
    new.email,
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Prevent users from changing their own role or blocked flag.
create or replace function public.protect_profile_fields()
returns trigger language plpgsql as $$
begin
  -- auth.uid() is null only for trusted server-side work (SQL editor, service role).
  if auth.uid() is not null and not public.is_admin() then
    new.role := old.role;
    new.is_blocked := old.is_blocked;
  end if;
  return new;
end;
$$;

create trigger profiles_protect
  before update on public.profiles
  for each row execute function public.protect_profile_fields();

-- Drivers may only change their tanker's status and location, not price or capacity.
create or replace function public.protect_tanker_fields()
returns trigger language plpgsql as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.registration_no := old.registration_no;
    new.name := old.name;
    new.capacity_litres := old.capacity_litres;
    new.price_per_litre := old.price_per_litre;
    new.driver_id := old.driver_id;
  end if;
  return new;
end;
$$;

create trigger tankers_protect
  before update on public.tankers
  for each row execute function public.protect_tanker_fields();

-- Bookings: only allowed status moves; keeps updated_at current.
create or replace function public.check_booking_transition()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  if old.status is distinct from new.status then
    if not (
      (old.status = 'pending'    and new.status in ('accepted', 'rejected', 'cancelled')) or
      (old.status = 'accepted'   and new.status in ('on_the_way', 'cancelled')) or
      (old.status = 'on_the_way' and new.status = 'arrived') or
      (old.status = 'arrived'    and new.status = 'delivered') or
      auth.uid() is null or
      public.is_admin()
    ) then
      raise exception 'Invalid status change from % to %', old.status, new.status;
    end if;
  end if;
  return new;
end;
$$;

create trigger bookings_status_guard
  before update on public.bookings
  for each row execute function public.check_booking_transition();

-- Server-side price: the client cannot set amount.
create or replace function public.set_booking_amount()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  p numeric(10,2);
begin
  select price_per_litre into p from public.tankers where id = new.tanker_id;
  if p is null then
    raise exception 'Tanker not found';
  end if;
  new.amount := round(p * new.litres, 2);
  return new;
end;
$$;

create trigger bookings_set_amount
  before insert on public.bookings
  for each row execute function public.set_booking_amount();

-- ---------- Row Level Security ----------
alter table public.profiles enable row level security;
alter table public.tankers  enable row level security;
alter table public.bookings enable row level security;

-- Profiles
create policy profiles_select_own_or_admin on public.profiles
  for select using (id = auth.uid() or public.is_admin());
create policy profiles_update_own on public.profiles
  for update using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

-- Tankers
create policy tankers_select_public on public.tankers
  for select using (auth.uid() is not null);
create policy tankers_admin_write on public.tankers
  for all using (public.is_admin()) with check (public.is_admin());
create policy tankers_driver_update_own on public.tankers
  for update using (driver_id = auth.uid())
  with check (driver_id = auth.uid());

-- Bookings
create policy bookings_select on public.bookings
  for select using (
    customer_id = auth.uid()
    or tanker_id in (select public.driver_tanker_ids())
    or public.is_admin()
  );
create policy bookings_customer_insert on public.bookings
  for insert with check (
    customer_id = auth.uid() and public.current_role_is('customer')
  );
create policy bookings_customer_cancel on public.bookings
  for update using (customer_id = auth.uid() and status = 'pending')
  with check (customer_id = auth.uid() and status = 'cancelled');
create policy bookings_driver_update on public.bookings
  for update using (tanker_id in (select public.driver_tanker_ids()))
  with check (tanker_id in (select public.driver_tanker_ids()));
create policy bookings_admin_all on public.bookings
  for all using (public.is_admin()) with check (public.is_admin());

-- ---------- Realtime ----------
alter publication supabase_realtime add table public.bookings;
alter publication supabase_realtime add table public.tankers;
