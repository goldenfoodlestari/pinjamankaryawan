alter table profiles add column if not exists sesi_id text, add column if not exists sesi_sampai timestamptz;

create or replace function klaim_sesi(p_id text) returns boolean language plpgsql security definer set search_path = public as $$
begin
  update profiles set sesi_id = p_id, sesi_sampai = now() + interval '3 minutes'
  where id = auth.uid() and (sesi_id is null or sesi_id = p_id or sesi_sampai < now());
  return found;
end $$;

create or replace function lepas_sesi(p_id text) returns void language sql security definer set search_path = public as $$
  update profiles set sesi_id = null, sesi_sampai = null where id = auth.uid() and sesi_id = p_id $$;

revoke execute on function klaim_sesi(text), lepas_sesi(text) from public, anon;
grant execute on function klaim_sesi(text), lepas_sesi(text) to authenticated;
