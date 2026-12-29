grant delete on notif to authenticated;
drop policy if exists n_hapus on notif;
create policy n_hapus on notif for delete to authenticated using (user_id = auth.uid());

create or replace function rapikan_notif() returns trigger language plpgsql security definer set search_path = public as $$
begin
  delete from notif where user_id = new.user_id and pesan = new.pesan and id <> new.id;
  if new.pesan like '% sudah mengganti kata sandi baru.' then
    delete from notif where user_id = new.user_id
      and pesan = 'PERMINTAAN KATA SANDI: ' || replace(new.pesan, ' sudah mengganti kata sandi baru.', '');
  end if;
  delete from notif where user_id = new.user_id and id not in
    (select id from notif where user_id = new.user_id order by id desc limit 10);
  return null;
end $$;
drop trigger if exists t_rapikan on notif;
create trigger t_rapikan after insert on notif for each row execute function rapikan_notif();

-- bersihkan tumpukan lama
delete from notif a using notif b where a.user_id = b.user_id and a.pesan = b.pesan and a.id < b.id;
