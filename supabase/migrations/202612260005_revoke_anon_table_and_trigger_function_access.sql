revoke all privileges on all tables in schema public from anon;
revoke all privileges on all sequences in schema public from anon;
revoke execute on function public.set_updated_at() from public, anon, authenticated, service_role;
