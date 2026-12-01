-- RLS test 1: the database fills in the owner (user_id) by default.
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error ending in "TEST 1 RESULT: owned_by_alice = t".
-- The error is deliberate. It rolls everything back, so nothing is saved.
-- Fake users use .invalid emails and fixed IDs that are not real accounts.

do $$
declare
  owned boolean;
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.invalid');

  set local role authenticated;
  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);

  insert into public.notes (title, content) values ('Alice note', 'hello');

  select (user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'::uuid)
    into owned from public.notes limit 1;

  raise exception 'TEST 1 RESULT: owned_by_alice = %', owned;
end $$;