-- RLS tests 4 and 5: other users cannot update or delete my notes.
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error ending in
--   "TEST 4+5 RESULT: alice_update = 1, bob_update = 0, bob_delete = 0, alice_delete = 1".
-- alice_update and alice_delete = 1 are the controls. The error is deliberate and rolls back.

do $$
declare
  alice_update int;
  bob_update int;
  bob_delete int;
  alice_delete int;
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.invalid');

  set local role authenticated;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  insert into public.notes (title, content) values ('Alice note', 'hello');
  update public.notes set title = 'Alice edited';
  get diagnostics alice_update = row_count;

  perform set_config('request.jwt.claims',
    '{"sub":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","role":"authenticated"}', true);
  update public.notes set title = 'Hacked by Bob';
  get diagnostics bob_update = row_count;
  delete from public.notes;
  get diagnostics bob_delete = row_count;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  delete from public.notes;
  get diagnostics alice_delete = row_count;

  raise exception 'TEST 4+5 RESULT: alice_update = %, bob_update = %, bob_delete = %, alice_delete = %',
    alice_update, bob_update, bob_delete, alice_delete;
end $$;