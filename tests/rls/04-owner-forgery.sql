-- RLS tests 6 and 7: nobody can forge or reassign the owner (user_id).
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error like
--   "TEST 6: permission denied for table notes | TEST 7: permission denied for table notes | alice_still_owns = 1".
-- Any "NO ERROR (bad)" or an alice_still_owns that is not 1 is a failure.
-- The error is deliberate and rolls everything back.

do $$
declare
  r6 text := 'NO ERROR (bad)';
  r7 text := 'NO ERROR (bad)';
  still_alice int;
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.invalid');

  set local role authenticated;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  insert into public.notes (title, content) values ('Alice note', 'hello');

  perform set_config('request.jwt.claims',
    '{"sub":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","role":"authenticated"}', true);
  begin
    insert into public.notes (user_id, title, content)
      values ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Forged', 'x');
  exception when others then
    r6 := sqlerrm;
  end;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  begin
    update public.notes set user_id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb';
  exception when others then
    r7 := sqlerrm;
  end;

  select count(*) into still_alice from public.notes
    where user_id = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';

  raise exception 'TEST 6: % | TEST 7: % | alice_still_owns = %', r6, r7, still_alice;
end $$;