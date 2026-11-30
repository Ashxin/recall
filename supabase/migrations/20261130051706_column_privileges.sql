-- notes: the user may write only title and content
revoke insert, update on public.notes from authenticated;
grant insert (title, content), update (title, content) on public.notes to authenticated;

-- profiles: the user may write only display_name
revoke insert, update on public.profiles from authenticated;
grant insert (display_name), update (display_name) on public.profiles to authenticated;

-- reviews: the user may not set id, user_id or created_at
-- Known gap: due_at, ease_factor, interval_days and repetitions are still client-writable until Phase 7 moves them into a database function
revoke insert on public.reviews from authenticated;
grant insert (note_id, grade, ease_factor, interval_days, repetitions, due_at) on public.reviews to authenticated;