-- Menutup warning security advisor: search_path mutable pada fungsi trigger.

create or replace function public.set_queue_code()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.queue_code := 'SRV-' || lpad(new.queue_seq::text, 3, '0');
  return new;
end;
$$;

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
