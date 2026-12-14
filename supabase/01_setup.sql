-- PV-Kalkulation SOLPRO · Supabase-Setup
-- Stand 14.12.2026
--
-- Einmal komplett im SQL-Editor des Supabase-Projekts ausführen (Region Frankfurt).
-- Legt alle Tabellen mit dem Präfix kalk_ an, schaltet Row Level Security ein und erstellt die
-- Funktionen, die das Tool aufruft. Das Skript lässt sich erneut ausführen, ohne Daten zu löschen.
--
-- Rollen
--   wartet       neu angelegt, sieht nichts, bis ein Admin eine Rolle vergibt
--   lesen        sieht alle Projekte, Stände und Erfahrungswerte, ändert nichts
--   kalkulation  wie lesen, legt Projekte an und bearbeitet alle Projekte,
--                archiviert eigene Projekte
--   admin        alles: Rollen vergeben, Erfahrungswerte ändern, Protokoll, Archiv, Löschen
--   gesperrt     kein Zugriff mehr
--
-- Jede gespeicherte Änderung einer Kalk landet als Stand in kalk_staende.
-- Rollen, Archivierung und Erfahrungswerte werden in kalk_protokoll mitgeschrieben.

-- ---------- Tabellen ----------
create table if not exists public.kalk_personen (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null default '',
  name text not null default '',
  rolle text not null default 'wartet'
    check (rolle in ('wartet', 'lesen', 'kalkulation', 'admin', 'gesperrt')),
  erstellt timestamptz not null default now(),
  geaendert timestamptz not null default now(),
  zuletzt timestamptz
);

create table if not exists public.kalk_projekte (
  id uuid primary key default gen_random_uuid(),
  nummer text,
  name text not null default 'Neues Projekt',
  modus text,
  status text,
  kwp numeric,
  vk numeric,
  kosten numeric,
  db numeric,
  marge numeric,
  daten jsonb not null,
  anlass text,
  version integer not null default 1,
  archiviert boolean not null default false,
  erstellt_von uuid references public.kalk_personen (id) on delete set null,
  erstellt timestamptz not null default now(),
  geaendert_von uuid references public.kalk_personen (id) on delete set null,
  geaendert timestamptz not null default now()
);
create index if not exists kalk_projekte_geaendert on public.kalk_projekte (archiviert, geaendert desc);

create table if not exists public.kalk_staende (
  id bigint generated always as identity primary key,
  projekt_id uuid not null references public.kalk_projekte (id) on delete cascade,
  version integer not null,
  daten jsonb not null,
  kwp numeric,
  vk numeric,
  kosten numeric,
  db numeric,
  marge numeric,
  anlass text,
  erstellt_von uuid references public.kalk_personen (id) on delete set null,
  erstellt timestamptz not null default now()
);
create index if not exists kalk_staende_projekt on public.kalk_staende (projekt_id, version desc);

create table if not exists public.kalk_erfahrungswerte (
  id bigint generated always as identity primary key,
  daten jsonb not null,
  stand text,
  erstellt_von uuid references public.kalk_personen (id) on delete set null,
  erstellt timestamptz not null default now()
);

create table if not exists public.kalk_protokoll (
  id bigint generated always as identity primary key,
  zeit timestamptz not null default now(),
  person uuid,
  person_email text,
  aktion text not null,
  objekt text,
  details jsonb
);
create index if not exists kalk_protokoll_zeit on public.kalk_protokoll (zeit desc);

alter table public.kalk_personen enable row level security;
alter table public.kalk_projekte enable row level security;
alter table public.kalk_staende enable row level security;
alter table public.kalk_erfahrungswerte enable row level security;
alter table public.kalk_protokoll enable row level security;

-- Nur das Nötigste freigeben: Spalten, die das Tool schreiben darf. Den Rest setzen Trigger.
revoke all on table public.kalk_personen, public.kalk_projekte, public.kalk_staende,
  public.kalk_erfahrungswerte, public.kalk_protokoll from anon, authenticated;
grant select on table public.kalk_personen, public.kalk_projekte, public.kalk_staende,
  public.kalk_erfahrungswerte, public.kalk_protokoll to authenticated;
grant update (rolle, name) on table public.kalk_personen to authenticated;
grant insert (nummer, name, modus, status, kwp, vk, kosten, db, marge, daten, anlass)
  on table public.kalk_projekte to authenticated;
grant update (nummer, name, modus, status, kwp, vk, kosten, db, marge, daten, anlass, archiviert)
  on table public.kalk_projekte to authenticated;
grant delete on table public.kalk_projekte to authenticated;
grant insert (daten, stand) on table public.kalk_erfahrungswerte to authenticated;

-- ---------- Hilfsfunktionen ----------
create or replace function public.kalk_hat(variadic r text[])
returns boolean language sql stable security definer set search_path = ''
as $$
  select coalesce((select p.rolle from public.kalk_personen p where p.id = auth.uid()) = any (r), false)
$$;

create or replace function public.kalk_name(uid uuid)
returns text language sql stable security definer set search_path = ''
as $$
  select case when public.kalk_hat('lesen', 'kalkulation', 'admin') then
    (select coalesce(nullif(p.name, ''), p.email) from public.kalk_personen p where p.id = uid)
  end
$$;

create or replace function public.kalk_log(p_aktion text, p_objekt text, p_details jsonb default null)
returns void language sql security definer set search_path = ''
as $$
  insert into public.kalk_protokoll (person, person_email, aktion, objekt, details)
  values (auth.uid(), (select p.email from public.kalk_personen p where p.id = auth.uid()), p_aktion, p_objekt, p_details)
$$;

-- ---------- Trigger ----------
create or replace function public.kalk_neu_person()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.kalk_personen (id, email, name)
  values (new.id, coalesce(new.email, ''), coalesce(new.raw_user_meta_data ->> 'name', ''))
  on conflict (id) do nothing;
  return new;
end
$$;
drop trigger if exists kalk_neu_person on auth.users;
create trigger kalk_neu_person after insert on auth.users
  for each row execute function public.kalk_neu_person();

-- Personen, die schon vor dem Setup angelegt waren
insert into public.kalk_personen (id, email)
select u.id, coalesce(u.email, '') from auth.users u
on conflict (id) do nothing;

create or replace function public.kalk_personen_vor()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.rolle is distinct from old.rolle then
    if old.rolle = 'admin' and (select count(*) from public.kalk_personen p where p.rolle = 'admin') <= 1 then
      raise exception 'Es muss mindestens ein Admin bleiben.' using errcode = '42501';
    end if;
    new.geaendert := now();
  end if;
  return new;
end
$$;
drop trigger if exists kalk_personen_vor on public.kalk_personen;
create trigger kalk_personen_vor before update on public.kalk_personen
  for each row execute function public.kalk_personen_vor();

create or replace function public.kalk_personen_nach()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.rolle is distinct from old.rolle then
    perform public.kalk_log('Rolle geändert', coalesce(nullif(new.name, ''), new.email),
      jsonb_build_object('von', old.rolle, 'zu', new.rolle));
  end if;
  if new.name is distinct from old.name then
    perform public.kalk_log('Name geändert', new.email, jsonb_build_object('von', old.name, 'zu', new.name));
  end if;
  return new;
end
$$;
drop trigger if exists kalk_personen_nach on public.kalk_personen;
create trigger kalk_personen_nach after update on public.kalk_personen
  for each row execute function public.kalk_personen_nach();

create or replace function public.kalk_projekte_vor()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.erstellt_von := auth.uid();
    new.erstellt := now();
    new.geaendert_von := auth.uid();
    new.geaendert := now();
    new.version := 1;
    new.archiviert := false;
    return new;
  end if;
  if new.archiviert is distinct from old.archiviert and auth.uid() is not null
     and not public.kalk_hat('admin') and old.erstellt_von is distinct from auth.uid() then
    raise exception 'Archivieren dürfen nur Admins und wer das Projekt angelegt hat.' using errcode = '42501';
  end if;
  if new.daten is distinct from old.daten then
    new.version := old.version + 1;
    new.geaendert_von := auth.uid();
    new.geaendert := now();
  else
    new.version := old.version;
  end if;
  return new;
end
$$;
drop trigger if exists kalk_projekte_vor on public.kalk_projekte;
create trigger kalk_projekte_vor before insert or update on public.kalk_projekte
  for each row execute function public.kalk_projekte_vor();

create or replace function public.kalk_projekte_nach()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  obj text;
begin
  if tg_op = 'DELETE' then
    perform public.kalk_log('Projekt gelöscht', coalesce(nullif(old.nummer, ''), old.name), jsonb_build_object('id', old.id));
    return old;
  end if;
  obj := coalesce(nullif(new.nummer, ''), new.name);
  if tg_op = 'INSERT' or new.daten is distinct from old.daten then
    insert into public.kalk_staende (projekt_id, version, daten, kwp, vk, kosten, db, marge, anlass, erstellt_von)
    values (new.id, new.version, new.daten, new.kwp, new.vk, new.kosten, new.db, new.marge,
      coalesce(nullif(new.anlass, ''), 'Bearbeitung'), auth.uid());
  end if;
  if tg_op = 'INSERT' then
    perform public.kalk_log('Projekt angelegt', obj, jsonb_build_object('id', new.id));
  elsif new.archiviert is distinct from old.archiviert then
    perform public.kalk_log(case when new.archiviert then 'Projekt archiviert' else 'Projekt wiederhergestellt' end,
      obj, jsonb_build_object('id', new.id));
  end if;
  return new;
end
$$;
drop trigger if exists kalk_projekte_nach on public.kalk_projekte;
create trigger kalk_projekte_nach after insert or update or delete on public.kalk_projekte
  for each row execute function public.kalk_projekte_nach();

create or replace function public.kalk_erfahrung_vor()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.erstellt_von := auth.uid();
  new.erstellt := now();
  return new;
end
$$;
drop trigger if exists kalk_erfahrung_vor on public.kalk_erfahrungswerte;
create trigger kalk_erfahrung_vor before insert on public.kalk_erfahrungswerte
  for each row execute function public.kalk_erfahrung_vor();

create or replace function public.kalk_erfahrung_nach()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  perform public.kalk_log('Erfahrungswerte gespeichert', coalesce(new.stand, ''), jsonb_build_object('id', new.id));
  return new;
end
$$;
drop trigger if exists kalk_erfahrung_nach on public.kalk_erfahrungswerte;
create trigger kalk_erfahrung_nach after insert on public.kalk_erfahrungswerte
  for each row execute function public.kalk_erfahrung_nach();

-- ---------- Row Level Security ----------
drop policy if exists kalk_personen_sehen on public.kalk_personen;
create policy kalk_personen_sehen on public.kalk_personen for select to authenticated
  using (id = auth.uid() or public.kalk_hat('admin'));
drop policy if exists kalk_personen_aendern on public.kalk_personen;
create policy kalk_personen_aendern on public.kalk_personen for update to authenticated
  using (public.kalk_hat('admin')) with check (public.kalk_hat('admin'));

drop policy if exists kalk_projekte_sehen on public.kalk_projekte;
create policy kalk_projekte_sehen on public.kalk_projekte for select to authenticated
  using (public.kalk_hat('lesen', 'kalkulation', 'admin')
    and (not archiviert or public.kalk_hat('admin') or erstellt_von = auth.uid()));
drop policy if exists kalk_projekte_neu on public.kalk_projekte;
create policy kalk_projekte_neu on public.kalk_projekte for insert to authenticated
  with check (public.kalk_hat('kalkulation', 'admin'));
drop policy if exists kalk_projekte_aendern on public.kalk_projekte;
create policy kalk_projekte_aendern on public.kalk_projekte for update to authenticated
  using (public.kalk_hat('kalkulation', 'admin')) with check (public.kalk_hat('kalkulation', 'admin'));
drop policy if exists kalk_projekte_loeschen on public.kalk_projekte;
create policy kalk_projekte_loeschen on public.kalk_projekte for delete to authenticated
  using (public.kalk_hat('admin') and archiviert);

drop policy if exists kalk_staende_sehen on public.kalk_staende;
create policy kalk_staende_sehen on public.kalk_staende for select to authenticated
  using (exists (select 1 from public.kalk_projekte p where p.id = projekt_id));

drop policy if exists kalk_erfahrung_sehen on public.kalk_erfahrungswerte;
create policy kalk_erfahrung_sehen on public.kalk_erfahrungswerte for select to authenticated
  using (public.kalk_hat('lesen', 'kalkulation', 'admin'));
drop policy if exists kalk_erfahrung_neu on public.kalk_erfahrungswerte;
create policy kalk_erfahrung_neu on public.kalk_erfahrungswerte for insert to authenticated
  with check (public.kalk_hat('admin'));

drop policy if exists kalk_protokoll_sehen on public.kalk_protokoll;
create policy kalk_protokoll_sehen on public.kalk_protokoll for select to authenticated
  using (public.kalk_hat('admin'));

-- ---------- Funktionen für das Tool ----------
create or replace function public.kalk_ich()
returns json language plpgsql security definer set search_path = ''
as $$
declare
  r public.kalk_personen;
begin
  if auth.uid() is null then
    return null;
  end if;
  update public.kalk_personen set zuletzt = now() where id = auth.uid() returning * into r;
  if r.id is null then
    insert into public.kalk_personen (id, email)
    select u.id, coalesce(u.email, '') from auth.users u where u.id = auth.uid()
    on conflict (id) do nothing
    returning * into r;
  end if;
  if r.id is null then
    return null;
  end if;
  return json_build_object('id', r.id, 'email', r.email, 'name', r.name, 'rolle', r.rolle);
end
$$;

create or replace function public.kalk_projekte_liste(p_archiv boolean default false)
returns json language sql stable security invoker set search_path = ''
as $$
  select coalesce(json_agg(json_build_object(
      'id', p.id, 'nummer', p.nummer, 'name', p.name, 'modus', p.modus, 'status', p.status,
      'kwp', p.kwp, 'vk', p.vk, 'kosten', p.kosten, 'db', p.db, 'marge', p.marge,
      'version', p.version, 'archiviert', p.archiviert,
      'erstellt', p.erstellt, 'erstellt_von', public.kalk_name(p.erstellt_von),
      'geaendert', p.geaendert, 'geaendert_von', public.kalk_name(p.geaendert_von),
      'eigen', p.erstellt_von = auth.uid()
    ) order by p.geaendert desc), '[]'::json)
  from public.kalk_projekte p
  where p.archiviert = coalesce(p_archiv, false)
$$;

create or replace function public.kalk_projekt(p_id uuid)
returns json language sql stable security invoker set search_path = ''
as $$
  select json_build_object('id', p.id, 'version', p.version, 'daten', p.daten, 'archiviert', p.archiviert,
    'eigen', p.erstellt_von = auth.uid(), 'geaendert', p.geaendert,
    'geaendert_von', public.kalk_name(p.geaendert_von), 'erstellt_von', public.kalk_name(p.erstellt_von))
  from public.kalk_projekte p where p.id = p_id
$$;

create or replace function public.kalk_speichern(p_id uuid, p_version integer, p_daten jsonb,
  p_kz jsonb default '{}'::jsonb, p_anlass text default 'Bearbeitung')
returns json language plpgsql security invoker set search_path = ''
as $$
declare
  rid uuid;
  rver integer;
  cur integer;
  wer text;
begin
  if not public.kalk_hat('kalkulation', 'admin') then
    raise exception 'Keine Berechtigung zum Speichern.' using errcode = '42501';
  end if;
  if p_daten is null or jsonb_typeof(p_daten) <> 'object' then
    raise exception 'Ungültige Daten.' using errcode = '22023';
  end if;
  p_kz := coalesce(p_kz, '{}'::jsonb);
  if p_id is null then
    insert into public.kalk_projekte (nummer, name, modus, status, kwp, vk, kosten, db, marge, daten, anlass)
    values (nullif(p_kz ->> 'nummer', ''), coalesce(nullif(p_kz ->> 'name', ''), 'Neues Projekt'),
      p_kz ->> 'modus', p_kz ->> 'status',
      nullif(p_kz ->> 'kwp', '')::numeric, nullif(p_kz ->> 'vk', '')::numeric, nullif(p_kz ->> 'kosten', '')::numeric,
      nullif(p_kz ->> 'db', '')::numeric, nullif(p_kz ->> 'marge', '')::numeric,
      p_daten, coalesce(nullif(p_anlass, ''), 'Neu angelegt'))
    returning id, version into rid, rver;
    return json_build_object('id', rid, 'version', rver);
  end if;
  update public.kalk_projekte set
    nummer = nullif(p_kz ->> 'nummer', ''), name = coalesce(nullif(p_kz ->> 'name', ''), name),
    modus = p_kz ->> 'modus', status = p_kz ->> 'status',
    kwp = nullif(p_kz ->> 'kwp', '')::numeric, vk = nullif(p_kz ->> 'vk', '')::numeric,
    kosten = nullif(p_kz ->> 'kosten', '')::numeric, db = nullif(p_kz ->> 'db', '')::numeric,
    marge = nullif(p_kz ->> 'marge', '')::numeric,
    daten = p_daten, anlass = coalesce(nullif(p_anlass, ''), 'Bearbeitung')
  where id = p_id and version = p_version
  returning id, version into rid, rver;
  if rid is null then
    select p.version, public.kalk_name(p.geaendert_von) into cur, wer from public.kalk_projekte p where p.id = p_id;
    if cur is null then
      raise exception 'Projekt nicht gefunden oder keine Berechtigung.' using errcode = 'P0002';
    end if;
    raise exception 'KONFLIKT' using errcode = 'P0001', detail = json_build_object('version', cur, 'von', wer)::text;
  end if;
  return json_build_object('id', rid, 'version', rver);
end
$$;

create or replace function public.kalk_archivieren(p_id uuid, p_archiv boolean)
returns void language plpgsql security invoker set search_path = ''
as $$
begin
  if not public.kalk_hat('kalkulation', 'admin') then
    raise exception 'Keine Berechtigung.' using errcode = '42501';
  end if;
  update public.kalk_projekte set archiviert = coalesce(p_archiv, true) where id = p_id;
  if not found then
    raise exception 'Projekt nicht gefunden oder keine Berechtigung.' using errcode = 'P0002';
  end if;
end
$$;

create or replace function public.kalk_loeschen(p_id uuid)
returns void language plpgsql security invoker set search_path = ''
as $$
begin
  if not public.kalk_hat('admin') then
    raise exception 'Nur Admins löschen Projekte.' using errcode = '42501';
  end if;
  delete from public.kalk_projekte where id = p_id and archiviert;
  if not found then
    raise exception 'Nur archivierte Projekte lassen sich löschen.' using errcode = 'P0002';
  end if;
end
$$;

create or replace function public.kalk_staende_liste(p_id uuid)
returns json language sql stable security invoker set search_path = ''
as $$
  select coalesce(json_agg(json_build_object('id', s.id, 'version', s.version, 'erstellt', s.erstellt,
      'von', public.kalk_name(s.erstellt_von), 'anlass', s.anlass,
      'kwp', s.kwp, 'vk', s.vk, 'kosten', s.kosten, 'db', s.db, 'marge', s.marge) order by s.version desc), '[]'::json)
  from (select * from public.kalk_staende x where x.projekt_id = p_id order by x.version desc limit 500) s
$$;

create or replace function public.kalk_stand(p_stand bigint)
returns json language sql stable security invoker set search_path = ''
as $$
  select json_build_object('id', s.id, 'projekt_id', s.projekt_id, 'version', s.version, 'daten', s.daten)
  from public.kalk_staende s where s.id = p_stand
$$;

create or replace function public.kalk_erfahrung()
returns json language sql stable security invoker set search_path = ''
as $$
  select json_build_object('id', e.id, 'daten', e.daten, 'stand', e.stand, 'erstellt', e.erstellt,
    'von', public.kalk_name(e.erstellt_von))
  from public.kalk_erfahrungswerte e order by e.id desc limit 1
$$;

create or replace function public.kalk_erfahrung_speichern(p_daten jsonb, p_stand text)
returns json language plpgsql security invoker set search_path = ''
as $$
declare
  rid bigint;
  rzeit timestamptz;
begin
  if not public.kalk_hat('admin') then
    raise exception 'Nur Admins ändern Erfahrungswerte.' using errcode = '42501';
  end if;
  if p_daten is null or jsonb_typeof(p_daten) <> 'object' then
    raise exception 'Ungültige Daten.' using errcode = '22023';
  end if;
  insert into public.kalk_erfahrungswerte (daten, stand) values (p_daten, p_stand) returning id, erstellt into rid, rzeit;
  return json_build_object('id', rid, 'erstellt', rzeit);
end
$$;

create or replace function public.kalk_erfahrung_verlauf()
returns json language sql stable security invoker set search_path = ''
as $$
  select coalesce(json_agg(json_build_object('id', e.id, 'stand', e.stand, 'erstellt', e.erstellt,
      'von', public.kalk_name(e.erstellt_von)) order by e.id desc), '[]'::json)
  from (select * from public.kalk_erfahrungswerte x order by x.id desc limit 300) e
$$;

create or replace function public.kalk_erfahrung_stand(p_id bigint)
returns json language sql stable security invoker set search_path = ''
as $$
  select json_build_object('id', e.id, 'daten', e.daten, 'stand', e.stand, 'erstellt', e.erstellt)
  from public.kalk_erfahrungswerte e where e.id = p_id
$$;

create or replace function public.kalk_personen_liste()
returns json language sql stable security invoker set search_path = ''
as $$
  select coalesce(json_agg(json_build_object('id', p.id, 'email', p.email, 'name', p.name, 'rolle', p.rolle,
      'erstellt', p.erstellt, 'zuletzt', p.zuletzt, 'ich', p.id = auth.uid())
    order by (p.rolle = 'wartet') desc, lower(coalesce(nullif(p.name, ''), p.email))), '[]'::json)
  from public.kalk_personen p
$$;

create or replace function public.kalk_person_setzen(p_id uuid, p_rolle text, p_name text default null)
returns void language plpgsql security invoker set search_path = ''
as $$
begin
  if not public.kalk_hat('admin') then
    raise exception 'Nur Admins vergeben Rollen.' using errcode = '42501';
  end if;
  if p_rolle not in ('wartet', 'lesen', 'kalkulation', 'admin', 'gesperrt') then
    raise exception 'Unbekannte Rolle.' using errcode = '22023';
  end if;
  update public.kalk_personen set rolle = p_rolle, name = coalesce(p_name, name) where id = p_id;
  if not found then
    raise exception 'Person nicht gefunden.' using errcode = 'P0002';
  end if;
end
$$;

create or replace function public.kalk_protokoll_liste(p_limit integer default 300)
returns json language sql stable security invoker set search_path = ''
as $$
  select coalesce(json_agg(json_build_object('zeit', l.zeit,
      'person', coalesce(nullif(pp.name, ''), l.person_email, case when l.person is null then 'System' end),
      'aktion', l.aktion, 'objekt', l.objekt, 'details', l.details) order by l.zeit desc, l.id desc), '[]'::json)
  from (select * from public.kalk_protokoll x order by x.zeit desc, x.id desc
        limit least(greatest(coalesce(p_limit, 300), 1), 2000)) l
  left join public.kalk_personen pp on pp.id = l.person
$$;

-- Ausführen nur für angemeldete Personen; interne Funktionen gar nicht von außen
revoke execute on function public.kalk_hat(text[]), public.kalk_name(uuid), public.kalk_log(text, text, jsonb),
  public.kalk_neu_person(), public.kalk_personen_vor(), public.kalk_personen_nach(),
  public.kalk_projekte_vor(), public.kalk_projekte_nach(), public.kalk_erfahrung_vor(), public.kalk_erfahrung_nach()
  from public, anon, authenticated;
grant execute on function public.kalk_hat(text[]), public.kalk_name(uuid) to authenticated;
revoke execute on function public.kalk_ich(), public.kalk_projekte_liste(boolean), public.kalk_projekt(uuid),
  public.kalk_speichern(uuid, integer, jsonb, jsonb, text), public.kalk_archivieren(uuid, boolean),
  public.kalk_loeschen(uuid), public.kalk_staende_liste(uuid), public.kalk_stand(bigint),
  public.kalk_erfahrung(), public.kalk_erfahrung_speichern(jsonb, text), public.kalk_erfahrung_verlauf(),
  public.kalk_erfahrung_stand(bigint), public.kalk_personen_liste(), public.kalk_person_setzen(uuid, text, text),
  public.kalk_protokoll_liste(integer)
  from public, anon;
grant execute on function public.kalk_ich(), public.kalk_projekte_liste(boolean), public.kalk_projekt(uuid),
  public.kalk_speichern(uuid, integer, jsonb, jsonb, text), public.kalk_archivieren(uuid, boolean),
  public.kalk_loeschen(uuid), public.kalk_staende_liste(uuid), public.kalk_stand(bigint),
  public.kalk_erfahrung(), public.kalk_erfahrung_speichern(jsonb, text), public.kalk_erfahrung_verlauf(),
  public.kalk_erfahrung_stand(bigint), public.kalk_personen_liste(), public.kalk_person_setzen(uuid, text, text),
  public.kalk_protokoll_liste(integer)
  to authenticated;

-- Danach: eigene Person zum Admin machen (E-Mail anpassen) –
-- update public.kalk_personen set rolle = 'admin' where email = 'vorname.nachname@solpro.at';
