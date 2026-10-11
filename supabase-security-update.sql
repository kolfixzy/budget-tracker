-- Budget Tracker: security update (run AFTER supabase-setup.sql)
-- Where: Supabase dashboard > SQL Editor > New query > paste all > Run.

-- 1. Make sure people who are NOT logged in have no permissions on your tables.
--    (Row Level Security already blocks them. This is a second lock on the same door.)
revoke all on public.statements     from anon;
revoke all on public.transactions   from anon;
revoke all on public.category_rules from anon;

-- 2. Lets a logged-in user delete their own login account.
--    It only ever deletes the person who is calling it (auth.uid()), never anyone else.
--    Their saved data disappears with it, because the tables are linked to the account.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'You must be logged in.';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
