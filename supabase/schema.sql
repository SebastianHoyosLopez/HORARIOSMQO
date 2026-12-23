create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  fecha date not null,
  dia text not null,
  hora text not null,
  notas text not null default '',
  lugar text not null,
  encargado text not null default '',
  pago numeric(12, 2) not null default 0 check (pago >= 0),
  num_musicos integer not null default 0 check (num_musicos >= 0),
  trans_pago numeric(12, 2) not null default 0 check (trans_pago >= 0),
  avisos text not null default '',
  created_by uuid default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.events enable row level security;

grant select on public.events to anon, authenticated;
grant insert, update, delete on public.events to authenticated;

drop policy if exists "Anyone can read events" on public.events;
create policy "Anyone can read events"
  on public.events for select
  to anon, authenticated
  using (true);

drop policy if exists "Authenticated users can create events" on public.events;
create policy "Authenticated users can create events"
  on public.events for insert
  to authenticated
  with check (auth.uid() = created_by);

drop policy if exists "Authenticated users can update events" on public.events;
create policy "Authenticated users can update events"
  on public.events for update
  to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

drop policy if exists "Authenticated users can delete events" on public.events;
create policy "Authenticated users can delete events"
  on public.events for delete
  to authenticated
  using (auth.uid() is not null);

create or replace function public.set_event_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_events_updated_at on public.events;
create trigger set_events_updated_at
  before update on public.events
  for each row
  execute function public.set_event_updated_at();

create index if not exists events_fecha_idx on public.events (fecha);
