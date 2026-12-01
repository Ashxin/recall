-- RLS tests 8 and 9: a review can only point at a note I own.
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error like
--   "TEST 9 (control): ok | TEST 8: new row violates row-level security policy for table "reviews"".
-- TEST 9 is the control (Alice reviews her own note). The error is deliberate and rolls back.

do $$
declare
  note_a uuid;
  r8 text := 'NO ERROR (bad)';
  r9 text := 'FAILED (bad)';
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid'),
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'bob@test.invalid');

  set local role authenticated;

  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);
  insert into public.notes (title, content) values ('Alice note', 'hello')
    returning id into note_a;

  begin
    insert into public.reviews (note_id, grade, ease_factor, interval_days, repetitions, due_at)
      values (note_a, 'good', 2.50, 1, 1, now() + interval '1 day');
    r9 := 'ok';
  exception when others then
    r9 := sqlerrm;
  end;

  perform set_config('request.jwt.claims',
    '{"sub":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","role":"authenticated"}', true);
  begin
    insert into public.reviews (note_id, grade, ease_factor, interval_days, repetitions, due_at)
      values (note_a, 'good', 2.50, 1, 1, now() + interval '1 day');
  exception when others then
    r8 := sqlerrm;
  end;

  raise exception 'TEST 9 (control): % | TEST 8: %', r9, r8;
end $$;