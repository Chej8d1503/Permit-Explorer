-- rls.sql — enable RLS and allow public read (adjust later)
alter table permit enable row level security;
alter table municipality enable row level security;
alter table v_permit enable row level security;

do $$ begin
  if not exists (select 1 from pg_policies where polname = 'permit_read_all') then
    create policy "permit_read_all" on permit for select using (true);
  end if;
  if not exists (select 1 from pg_policies where polname = 'municipality_read_all') then
    create policy "municipality_read_all" on municipality for select using (true);
  end if;
  if not exists (select 1 from pg_policies where polname = 'v_permit_read_all') then
    create policy "v_permit_read_all" on v_permit for select using (true);
  end if;
end $$;
