-- seed.sql — sample rows so UI works immediately
insert into municipality (name) values
  ('Surrey') on conflict do nothing;
insert into municipality (name) values
  ('Kelowna') on conflict do nothing;
insert into municipality (name) values
  ('Mission') on conflict do nothing;

insert into permit (muni_id, permit_no, status, app_type, applicant, address, lng, lat, submitted_date, raw) values
((select id from municipality where name='Surrey'), 'DP-24-001','In Review','DP','ABC Dev','13450 104 Ave, Surrey', -122.841, 49.186,'2024-11-02','{}'),
((select id from municipality where name='Surrey'), 'RZ-25-008','Council','Rezoning','UrbanCo','10275 City Pkwy, Surrey', -122.848, 49.191,'2025-05-28','{}'),
((select id from municipality where name='Kelowna'),'BP-25-019','Approved','BP','XYZ Homes','550 Doyle Ave, Kelowna', -119.494, 49.888,'2025-03-12','{}'),
((select id from municipality where name='Kelowna'),'DP-25-022','Approved','DP','LMN Dev','1200 Ellis St, Kelowna', -119.492,49.889,'2025-04-19','{}'),
((select id from municipality where name='Mission'),'BP-25-041','In Review','BP','OPQ Build','7337 Welton St, Mission', -122.311,49.132,'2025-06-03','{}'),
((select id from municipality where name='Mission'),'DVP-25-003','In Review','DVP','RST Group','33129 1 Ave, Mission', -122.308,49.131,'2025-06-12','{}');

update permit set geom = ST_SetSRID(ST_MakePoint(lng, lat), 4326) where geom is null and lng is not null and lat is not null;
