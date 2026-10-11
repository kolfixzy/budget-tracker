-- Budget Tracker: security check. Nothing here changes anything; it only reads.
-- Run ONE query at a time (select it and click Run), because the editor shows the result of the last one.

-- CHECK 1: Row Level Security must be ON (true) for all three tables.
select tablename, rowsecurity
from pg_tables
where schemaname = 'public'
  and tablename in ('statements', 'transactions', 'category_rules');

-- CHECK 2: Each table should have one policy, for "authenticated" only.
select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public';

-- CHECK 3: "anon" (not logged in) must NOT appear in this list. Only "authenticated" should.
select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name in ('statements', 'transactions', 'category_rules')
  and grantee in ('anon', 'authenticated')
order by table_name, grantee;
