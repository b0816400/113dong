alter table public.shared_calendar_entries
  add column if not exists rent_month text;

update public.shared_calendar_entries
set rent_month = to_char(entry_date, 'YYYY-MM')
where type = 'income'
  and is_rent = true
  and rent_month is null;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'public.shared_calendar_entries'::regclass
      and conname = 'shared_calendar_entries_rent_month_check'
  ) then
    alter table public.shared_calendar_entries
      add constraint shared_calendar_entries_rent_month_check
      check (rent_month is null or rent_month ~ '^[0-9]{4}-(0[1-9]|1[0-2])$')
      not valid;
  end if;
end
$$;

alter table public.shared_calendar_entries
  validate constraint shared_calendar_entries_rent_month_check;
