-- Update auth trigger to hydrate public.users from auth metadata

create or replace function public.handle_auth_user_created()
returns trigger as $$
declare
  meta jsonb := new.raw_user_meta_data;
begin
  insert into public.users (
    user_id,
    name,
    prn,
    phone_no,
    college_email,
    personal_email,
    dob,
    department,
    division,
    current_semester,
    passout_year,
    interests,
    created_at
  )
  values (
    new.id,
    meta->>'name',
    meta->>'prn',
    meta->>'phone_no',
    coalesce(meta->>'college_email', new.email),
    meta->>'personal_email',
    nullif(meta->>'dob', '')::date,
    nullif(meta->>'department', '')::department_enum,
    meta->>'division',
    nullif(meta->>'current_semester', '')::int,
    nullif(meta->>'passout_year', '')::int,
    case
      when jsonb_typeof(meta->'interests') = 'array'
        then (select array_agg(value) from jsonb_array_elements_text(meta->'interests') as value)
      else array[]::text[]
    end,
    now()
  )
  on conflict (user_id) do update set
    name = excluded.name,
    prn = excluded.prn,
    phone_no = excluded.phone_no,
    college_email = excluded.college_email,
    personal_email = excluded.personal_email,
    dob = excluded.dob,
    department = excluded.department,
    division = excluded.division,
    current_semester = excluded.current_semester,
    passout_year = excluded.passout_year,
    interests = excluded.interests,
    updated_at = now();

  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_auth_user_created();
