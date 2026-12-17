-- 1. Sign up the test account in the live app first (e.g. judge@example.com).
-- 2. Put that email below, then run this in the Supabase SQL Editor.

do $$
declare
  uid uuid;
  l1 uuid; l2 uuid;
begin
  select id into uid from auth.users where email = 'judge@example.com';
  if uid is null then raise exception 'Sign up this email in the app first'; end if;

  insert into public.lists (user_id, name) values (uid, 'Launch week') returning id into l1;
  insert into public.lists (user_id, name) values (uid, 'Groceries') returning id into l2;

  insert into public.items (list_id, user_id, text, done, due, position) values
    (l1, uid, 'Write the README', true, null, 10),
    (l1, uid, 'Record the demo video', false, current_date + 2, 20),
    (l1, uid, 'Share the repo with the judges', false, current_date - 1, 30),
    (l1, uid, 'Deploy to production', true, null, 40),
    (l2, uid, 'Rice and beans', false, null, 10),
    (l2, uid, 'Plantain', true, null, 20),
    (l2, uid, 'Pepper and tomatoes', false, current_date + 1, 30);
end $$;
