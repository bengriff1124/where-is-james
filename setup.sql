-- Where is James: one row, reachable only through two functions that check the
-- secret code from the shared link. Replace PUT-CODE-HERE before running.
-- Safe to run again; touches nothing that doesn't start with james_.
create table if not exists public.james_where (
  code text primary key check (length(code) >= 20),
  at text not null default 'home' check (at in ('home','cam'))
);
alter table public.james_where enable row level security;
revoke all on public.james_where from public, anon, authenticated;

create or replace function public.james_get(p_code text) returns text
language sql stable security definer set search_path = '' as
$$ select w.at from public.james_where w where w.code = p_code $$;

create or replace function public.james_set(p_code text, p_at text) returns text
language sql security definer set search_path = '' as
$$ update public.james_where w set at = p_at where w.code = p_code returning w.at $$;

revoke all on function public.james_get(text), public.james_set(text, text) from public;
grant execute on function public.james_get(text), public.james_set(text, text) to anon, authenticated;

insert into public.james_where (code) values ('PUT-CODE-HERE') on conflict do nothing;
notify pgrst, 'reload schema';
