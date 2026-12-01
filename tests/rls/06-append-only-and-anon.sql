-- RLS tests 10 and 11: reviews are append-only, and logged-out visitors get nothing.
-- How to run: paste into the Supabase SQL Editor and run.
-- Expected: an error like
--   "TEST 10: update = permission denied for table reviews | delete = permission denied for table reviews
--    | reviews before/after = 1/1 || TEST 11: notes = permission denied for table notes
--    | profiles = permission denied for table profiles | reviews = permission denied for table reviews".
-- before/after = 1/1 is the control. Any "NO ERROR (bad)" is a failure.
-- The error is deliberate and rolls everything back.

do $$
declare
  note_a uuid;
  r10_update text := 'NO ERROR (bad)';
  r10_delete text := 'NO ERROR (bad)';
  reviews_before int;
  reviews_after int;
  anon_notes text := 'NO ERROR (bad)';
  anon_profiles text := 'NO ERROR (bad)';
  anon_reviews text := 'NO ERROR (bad)';
begin
  insert into auth.users (id, email) values
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'alice@test.invalid');

  set local role authenticated;
  perform set_config('request.jwt.claims',
    '{"sub":"aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa","role":"authenticated"}', true);

  insert into public.notes (title, content) values ('Alice note', 'hello')
    returning id into note_a;
  insert into public.reviews (note_id, grade, ease_factor, interval_days, repetitions, due_at)
    values (note_a, 'good', 2.50, 1, 1, now() + interval '1 day');
  select count(*) into reviews_before from public.reviews;

  begin
    update public.reviews set grade = 'easy';
  exception when others then
    r10_update := sqlerrm;
  end;
  begin
    delete from public.reviews;
  exception when others then
    r10_delete := sqlerrm;
  end;
  select count(*) into reviews_after from public.reviews;

  reset role;
  set local role anon;
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);

  begin
    perform count(*) from public.notes;
  exception when others then
    anon_notes := sqlerrm;
  end;
  begin
    perform count(*) from public.profiles;
  exception when others then
    anon_profiles := sqlerrm;
  end;
  begin
    perform count(*) from public.reviews;
  exception when others then
    anon_reviews := sqlerrm;
  end;

  raise exception 'TEST 10: update = % | delete = % | reviews before/after = %/% || TEST 11: notes = % | profiles = % | reviews = %',
    r10_update, r10_delete, reviews_before, reviews_after, anon_notes, anon_profiles, anon_reviews;
end $$;