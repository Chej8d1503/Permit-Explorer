-- rpc.sql — helper functions
create or replace function permits_near(lon double precision, lat double precision, km double precision default 2)
returns table(id bigint, permit_no text, address text, app_type text, status text, submitted_date date, lng double precision, lat double precision, meters double precision)
language sql stable as $$
  select p.id, p.permit_no, p.address, p.app_type, p.status, p.submitted_date, p.lng, p.lat,
         ST_DistanceSphere(p.geom, ST_MakePoint(lon, lat)) as meters
  from permit p
  where p.geom is not null
    and ST_DWithin(p.geom::geography, ST_MakePoint(lon, lat)::geography, km*1000)
  order by meters asc
  limit 500;
$$;

create or replace function permits_in_bbox(w double precision, s double precision, e double precision, n double precision)
returns setof v_permit language sql stable as $$
  select * from v_permit
  where geom is not null
    and geom && ST_MakeEnvelope(w, s, e, n, 4326);
$$;

create or replace function permits_search(q text)
returns setof v_permit language sql stable as $$
  select * from v_permit
  where (
    permit_no ilike '%'||q||'%' or
    address   ilike '%'||q||'%' or
    app_type  ilike '%'||q||'%'
  )
  order by last_updated desc
  limit 1000;
$$;
