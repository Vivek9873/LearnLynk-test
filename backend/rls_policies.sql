-- LearnLynk Tech Test - Task 2: RLS Policies on leads

alter table public.leads enable row level security;

-- Example helper: assume JWT has tenant_id, user_id, role.
-- You can use: current_setting('request.jwt.claims', true)::jsonb

-- TODO: write a policy so:
-- - counselors see leads where they are owner_id OR in one of their teams
-- - admins can see all leads of their tenant


-- Example skeleton for SELECT (replace with your own logic):

create policy "leads_select_policy"
on public.leads
for select
using (
  -- true
  -- TODO: add real RLS logic here, refer to README instructions
  (
    -- admin: all leads in same tenant
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'admin'
    AND tenant_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'tenant_id')::uuid
  )
  OR
  (
    -- counselor: only if they own the lead
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') = 'counselor'
    AND (
      owner_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'user_id')::uuid
      OR EXISTS (
        select 1
        from user_teams ut
        join teams t ON t.id = ut.team_id
        where ut.user_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'user_id')::uuid
          and t.tenant_id = tenant_id
      )
    )
  )
);


-- TODO: add INSERT policy that:
-- - allows counselors/admins to insert leads for their tenant
-- - ensures tenant_id is correctly set/validated
create policy "leads_insert_policy"
on public.leads
for insert
with check (
  (
    (current_setting('request.jwt.claims', true)::jsonb ->> 'role') in ('admin','counselor')
  )
  AND
  (
    tenant_id = (current_setting('request.jwt.claims', true)::jsonb ->> 'tenant_id')::uuid
  )
);
