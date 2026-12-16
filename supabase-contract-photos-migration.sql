alter table public.shared_calendar_rooms
  add column if not exists contract_image_path text;

alter table public.shared_calendar_rooms
  drop constraint if exists shared_calendar_rooms_contract_image_path_check;

alter table public.shared_calendar_rooms
  add constraint shared_calendar_rooms_contract_image_path_check
  check (contract_image_path is null or contract_image_path in (
    '201/contract-image', '202/contract-image', '203/contract-image', '204/contract-image', '205/contract-image',
    '301/contract-image', '302/contract-image', '303/contract-image', '304/contract-image', '305/contract-image',
    '401/contract-image', '402/contract-image', '403/contract-image', '405/contract-image', '406/contract-image'
  )) not valid;

alter table public.shared_calendar_rooms
  validate constraint shared_calendar_rooms_contract_image_path_check;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'thranchai-contract-images',
  'thranchai-contract-images',
  true,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp']::text[]
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

grant usage on schema storage to anon, authenticated;
grant select, insert, update on storage.objects to anon, authenticated;

drop policy if exists "Anyone can read Thranchai contract images"
  on storage.objects;
create policy "Anyone can read Thranchai contract images"
  on storage.objects for select to anon, authenticated
  using (
    bucket_id = 'thranchai-contract-images'
    and name ~ '^(201|202|203|204|205|301|302|303|304|305|401|402|403|405|406)/contract-image$'
  );

drop policy if exists "Anyone can upload Thranchai contract images"
  on storage.objects;
create policy "Anyone can upload Thranchai contract images"
  on storage.objects for insert to anon, authenticated
  with check (
    bucket_id = 'thranchai-contract-images'
    and name ~ '^(201|202|203|204|205|301|302|303|304|305|401|402|403|405|406)/contract-image$'
  );

drop policy if exists "Anyone can replace Thranchai contract images"
  on storage.objects;
create policy "Anyone can replace Thranchai contract images"
  on storage.objects for update to anon, authenticated
  using (
    bucket_id = 'thranchai-contract-images'
    and name ~ '^(201|202|203|204|205|301|302|303|304|305|401|402|403|405|406)/contract-image$'
  )
  with check (
    bucket_id = 'thranchai-contract-images'
    and name ~ '^(201|202|203|204|205|301|302|303|304|305|401|402|403|405|406)/contract-image$'
  );
