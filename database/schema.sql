-- schema.sql — run in Supabase SQL editor
create extension if not exists postgis;
create extension if not exists postgis_topology;
create extension if not exists pg_trgm;

create table if not exists municipality (
  id bigserial primary key,
  name text unique not null
);

create table if not exists permit (
  id bigserial primary key,
  muni_id bigint references municipality(id) on delete set null,
  permit_no text,
  status text,
  app_type text,
  applicant text,
  address text,
  lng double precision,
  lat double precision,
  submitted_date date,
  last_updated timestamptz default now(),
  raw jsonb
);

select AddGeometryColumn('public','permit','geom',4326,'POINT',2);

create unique index if not exists ux_permit_muni_no on permit(muni_id, permit_no) where permit_no is not null;
create index if not exists idx_permit_geom on permit using gist (geom);
create index if not exists idx_permit_text on permit using gin ((
  coalesce(permit_no,'') || ' ' || coalesce(app_type,'') || ' ' || coalesce(address,'')
) gin_trgm_ops);
create index if not exists idx_permit_status on permit(status);
create index if not exists idx_permit_muni on permit(muni_id);

create or replace view v_permit as
select p.*, m.name as municipality
from permit p left join municipality m on m.id = p.muni_id;
