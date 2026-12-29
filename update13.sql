alter table kasbon add column if not exists bank text, add column if not exists no_rek text, add column if not exists nama_rek text;
grant insert (bank, no_rek, nama_rek) on kasbon to authenticated;
