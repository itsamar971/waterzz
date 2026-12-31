-- Security tests for the Waterzz schema. Run after 0001_init.sql.
-- Each check raises an exception on failure, so a passing run ends with NOTICE "ALL RLS TESTS PASSED".
\set ON_ERROR_STOP on

create or replace function pg_temp.as_user(uid uuid, r text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', coalesce(uid::text, ''), false);
  execute format('set role %I', r);
end $$;

create or replace function pg_temp.as_postgres() returns void language plpgsql as $$
begin
  reset role;
  perform set_config('request.jwt.claim.sub', '', false);
end $$;

create or replace function pg_temp.assert(cond boolean, msg text) returns void language plpgsql as $$
begin
  if not cond then raise exception 'FAILED: %', msg; end if;
  raise notice 'ok - %', msg;
end $$;

do $$
declare
  admin_id uuid := '00000000-0000-0000-0000-00000000000a';
  driver_id uuid := '00000000-0000-0000-0000-00000000000d';
  driver2_id uuid := '00000000-0000-0000-0000-00000000000e';
  cust_id uuid := '00000000-0000-0000-0000-0000000000c1';
  cust2_id uuid := '00000000-0000-0000-0000-0000000000c2';
  tanker_id uuid;
  tanker2_id uuid;
  booking_id uuid;
  booking2_id uuid;
  n int;
  amt numeric;
begin
  -- Sign-ups create profiles automatically (as the auth service would).
  insert into auth.users (id, email, raw_user_meta_data) values
    (admin_id,  'admin@test.io',  '{"full_name":"Admin"}'),
    (driver_id, 'driver@test.io', '{"full_name":"Driver 1"}'),
    (driver2_id,'driver2@test.io','{"full_name":"Driver 2"}'),
    (cust_id,   'cust@test.io',   '{"full_name":"Customer 1"}'),
    (cust2_id,  'cust2@test.io',  '{"full_name":"Customer 2"}');
  perform pg_temp.assert((select count(*) from public.profiles) = 5, 'signup creates a profile for each user');
  perform pg_temp.assert((select role from public.profiles where id = cust_id) = 'customer', 'new users default to customer');

  -- Make admin (done manually in SQL editor in real life).
  update public.profiles set role = 'admin' where id = admin_id;
  update public.profiles set role = 'driver' where id in (driver_id, driver2_id);

  -- Admin creates tankers.
  perform pg_temp.as_user(admin_id, 'authenticated');
  insert into public.tankers (registration_no, name, capacity_litres, price_per_litre, driver_id)
    values ('KA-01', 'Tanker A', 10000, 2.50, driver_id) returning id into tanker_id;
  insert into public.tankers (registration_no, name, capacity_litres, price_per_litre, driver_id)
    values ('KA-02', 'Tanker B', 5000, 3.00, driver2_id) returning id into tanker2_id;
  perform pg_temp.as_postgres();

  -- Customer books; amount must come from the server, not the client.
  perform pg_temp.as_user(cust_id, 'authenticated');
  insert into public.bookings (customer_id, tanker_id, pickup_address, litres, scheduled_at, amount)
    values (cust_id, tanker_id, 'Road 1', 1000, now() + interval '1 hour', 1)
    returning id, amount into booking_id, amt;
  perform pg_temp.assert(amt = 2500.00, 'server sets amount (1000 L x 2.50), ignoring client-sent 1');

  -- Customer cannot book as someone else.
  begin
    insert into public.bookings (customer_id, tanker_id, pickup_address, litres, scheduled_at)
      values (cust2_id, tanker_id, 'X', 100, now());
    raise exception 'FAILED: customer booked on behalf of another user';
  exception when insufficient_privilege or check_violation then
    raise notice 'ok - customer cannot book for another user';
  end;

  -- Customer cannot promote self.
  update public.profiles set role = 'admin' where id = cust_id;
  perform pg_temp.assert((select role from public.profiles where id = cust_id) = 'customer', 'customer cannot change own role');
  perform pg_temp.as_postgres();

  -- Customer 2 cannot see customer 1's booking.
  perform pg_temp.as_user(cust2_id, 'authenticated');
  select count(*) into n from public.bookings;
  perform pg_temp.assert(n = 0, 'customer cannot see another customer''s bookings');
  perform pg_temp.as_postgres();

  -- Customer cancels own pending booking.
  perform pg_temp.as_user(cust_id, 'authenticated');
  update public.bookings set status = 'cancelled' where id = booking_id;
  perform pg_temp.assert((select status from public.bookings where id = booking_id) = 'cancelled', 'customer can cancel a pending booking');
  perform pg_temp.as_postgres();

  -- New booking for the driver workflow.
  perform pg_temp.as_user(cust_id, 'authenticated');
  insert into public.bookings (customer_id, tanker_id, pickup_address, litres, scheduled_at)
    values (cust_id, tanker_id, 'Road 2', 2000, now() + interval '2 hours') returning id into booking2_id;
  perform pg_temp.as_postgres();

  -- Driver 1 sees only own tanker's bookings.
  perform pg_temp.as_user(driver_id, 'authenticated');
  select count(*) into n from public.bookings;
  perform pg_temp.assert(n = 2, 'driver sees only bookings for their own tanker (2 on tanker A, none on tanker B)');

  -- Driver moves booking through valid steps.
  update public.bookings set status = 'accepted' where id = booking2_id;
  update public.bookings set status = 'on_the_way' where id = booking2_id;
  update public.bookings set status = 'arrived' where id = booking2_id;
  update public.bookings set status = 'delivered' where id = booking2_id;
  perform pg_temp.assert((select status from public.bookings where id = booking2_id) = 'delivered', 'driver can walk booking through valid steps');

  -- Invalid jump is rejected.
  begin
    update public.bookings set status = 'pending' where id = booking2_id;
    raise exception 'FAILED: driver moved delivered back to pending';
  exception when others then
    if sqlerrm like 'FAILED%' then raise; end if;
    raise notice 'ok - invalid status change is rejected';
  end;

  -- Driver cannot change own tanker's price.
  update public.tankers set price_per_litre = 0.01 where id = tanker_id;
  perform pg_temp.as_postgres();
  perform pg_temp.assert((select price_per_litre from public.tankers where id = tanker_id) = 2.50, 'driver cannot change tanker price');

  -- Driver 1 cannot touch driver 2's tanker location.
  perform pg_temp.as_user(driver_id, 'authenticated');
  update public.tankers set current_lat = 1, current_lng = 1 where id = tanker2_id;
  perform pg_temp.as_postgres();
  perform pg_temp.assert((select current_lat from public.tankers where id = tanker2_id) is null, 'driver cannot update another driver''s tanker');

  -- Admin sees everything and can block a user.
  perform pg_temp.as_user(admin_id, 'authenticated');
  select count(*) into n from public.bookings;
  perform pg_temp.assert(n = 2, 'admin sees all bookings');
  update public.profiles set is_blocked = true where id = cust2_id;
  perform pg_temp.as_postgres();
  perform pg_temp.assert((select is_blocked from public.profiles where id = cust2_id) = true, 'admin can block a user');

  raise notice 'ALL RLS TESTS PASSED';
end $$;
