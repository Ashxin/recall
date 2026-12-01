-- RLS tests 2 and 3: each user sees only their own notes.
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error ending in "TEST 2+3 RESULT: alice_sees = 1, bob_sees = 0".
-- alice_sees = 1 is the control. The error is deliberate and rolls everything back.

do $$
declare
  alice_sees int;
  bob_sees int;
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.invalid');

  set local role authenticated;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  insert into public.notes (title, content) values ('Alice note', 'hello');
  select count(*) into alice_sees from public.notes;

  perform set_config('request.jwt.claims',
    '{"sub":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","role":"authenticated"}', true);
  select count(*) into bob_sees from public.notes;

  raise exception 'TEST 2+3 RESULT: alice_sees = %, bob_sees = %', alice_sees, bob_sees;
end $$;