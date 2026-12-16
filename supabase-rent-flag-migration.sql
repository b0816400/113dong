alter table public.shared_calendar_entries
  add column if not exists is_rent boolean not null default false;

update public.shared_calendar_entries
set is_rent = true
where type = 'income';
