-- Padel Stand: logboek. Eenmalig uitvoeren in Supabase > SQL Editor.
-- Legt elke toevoeging, wijziging en verwijdering van potjes en spelers vast.

create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  actor uuid,
  actor_email text,
  tbl text not null,
  op text not null,
  row_id uuid,
  old_data jsonb,
  new_data jsonb
);

alter table public.audit_log enable row level security;
grant select on public.audit_log to authenticated;
-- Iedereen die is ingelogd mag het logboek lezen; niemand mag het aanpassen of wissen.
create policy "logboek lezen" on public.audit_log for select to authenticated using (true);

create or replace function public.log_change() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  who uuid := auth.uid();
  mail text := auth.jwt() ->> 'email';
begin
  if TG_OP = 'DELETE' then
    insert into public.audit_log (actor, actor_email, tbl, op, row_id, old_data, new_data)
    values (who, mail, TG_TABLE_NAME, TG_OP, OLD.id, to_jsonb(OLD), null);
    return OLD;
  elsif TG_OP = 'UPDATE' then
    insert into public.audit_log (actor, actor_email, tbl, op, row_id, old_data, new_data)
    values (who, mail, TG_TABLE_NAME, TG_OP, NEW.id, to_jsonb(OLD), to_jsonb(NEW));
    return NEW;
  else
    insert into public.audit_log (actor, actor_email, tbl, op, row_id, old_data, new_data)
    values (who, mail, TG_TABLE_NAME, TG_OP, NEW.id, null, to_jsonb(NEW));
    return NEW;
  end if;
end $$;

drop trigger if exists log_matches on public.matches;
create trigger log_matches after insert or update or delete on public.matches
  for each row execute function public.log_change();

drop trigger if exists log_players on public.players;
create trigger log_players after insert or update or delete on public.players
  for each row execute function public.log_change();
