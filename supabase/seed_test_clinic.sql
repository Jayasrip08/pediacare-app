-- ============================================================================
-- Test Clinic + 3 Doctor Accounts (Ready for Supabase SQL Editor)
-- Run this in Supabase Dashboard -> SQL Editor -> New Query -> Run.
--
-- Shared Test Clinic: PediaCare Horizon Test Clinic (Join Code: HORIZON1)
-- Doctors:
--   1. dr.aarav@pediacare.app   / Pedia@Doctor1
--   2. dr.priya@pediacare.app   / Pedia@Doctor2
--   3. dr.vikram@pediacare.app  / Pedia@Doctor3
-- ============================================================================

create extension if not exists pgcrypto;

do $$
declare
  v_doc1 uuid := '11111111-1111-4111-8111-000000000101';
  v_doc2 uuid := '11111111-1111-4111-8111-000000000102';
  v_doc3 uuid := '11111111-1111-4111-8111-000000000103';
begin
  -- 1. Confirmed Auth Users
  insert into auth.users (
    id, instance_id, aud, role, email, encrypted_password,
    email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at, confirmation_token, email_change,
    email_change_token_new, recovery_token
  ) values
  (
    v_doc1, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'dr.aarav@pediacare.app', crypt('Pedia@Doctor1', gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role":"doctor","full_name":"Dr. Aarav Menon"}'::jsonb,
    now(), now(), '', '', '', ''
  ),
  (
    v_doc2, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'dr.priya@pediacare.app', crypt('Pedia@Doctor2', gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role":"doctor","full_name":"Dr. Priya Nair"}'::jsonb,
    now(), now(), '', '', '', ''
  ),
  (
    v_doc3, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
    'dr.vikram@pediacare.app', crypt('Pedia@Doctor3', gen_salt('bf')),
    now(), '{"provider":"email","providers":["email"]}'::jsonb,
    '{"role":"doctor","full_name":"Dr. Vikram Rao"}'::jsonb,
    now(), now(), '', '', '', ''
  )
  on conflict (id) do update set
    email = excluded.email,
    encrypted_password = excluded.encrypted_password,
    email_confirmed_at = coalesce(auth.users.email_confirmed_at, now()),
    raw_user_meta_data = excluded.raw_user_meta_data,
    updated_at = now();

  -- 2. Auth Identities (required by GoTrue password sign-in)
  insert into auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
  ) values
  (
    v_doc1, v_doc1, v_doc1::text,
    jsonb_build_object('sub', v_doc1::text, 'email', 'dr.aarav@pediacare.app'),
    'email', now(), now(), now()
  ),
  (
    v_doc2, v_doc2, v_doc2::text,
    jsonb_build_object('sub', v_doc2::text, 'email', 'dr.priya@pediacare.app'),
    'email', now(), now(), now()
  ),
  (
    v_doc3, v_doc3, v_doc3::text,
    jsonb_build_object('sub', v_doc3::text, 'email', 'dr.vikram@pediacare.app'),
    'email', now(), now(), now()
  )
  on conflict (provider_id, provider) do nothing;

  -- 3. Doctor Profiles
  insert into public.profiles (id, role, full_name, phone) values
    (v_doc1, 'doctor', 'Dr. Aarav Menon',  '+91 98401 11001'),
    (v_doc2, 'doctor', 'Dr. Priya Nair',   '+91 98401 11002'),
    (v_doc3, 'doctor', 'Dr. Vikram Rao',   '+91 98401 11003')
  on conflict (id) do update set
    role = 'doctor',
    full_name = excluded.full_name,
    phone = excluded.phone;

  -- 4. Shared Test Clinic (one clinic row per doctor_id due to unique(doctor_id))
  insert into public.clinics (
    doctor_id, name, address, phone, join_code,
    open_time, close_time, slot_minutes, department
  ) values
  (
    v_doc1, 'PediaCare Horizon Test Clinic', '42 Anna Salai, Teynampet, Chennai',
    '+91 44 2815 4400', 'HORIZON1', '09:00', '18:00', 15, 'pediatrics'
  ),
  (
    v_doc2, 'PediaCare Horizon Test Clinic', '42 Anna Salai, Teynampet, Chennai',
    '+91 44 2815 4400', 'HORIZON2', '09:00', '18:00', 15, 'pediatrics'
  ),
  (
    v_doc3, 'PediaCare Horizon Test Clinic', '42 Anna Salai, Teynampet, Chennai',
    '+91 44 2815 4400', 'HORIZON3', '09:00', '18:00', 15, 'pediatrics'
  )
  on conflict (doctor_id) do update set
    name = excluded.name,
    address = excluded.address,
    phone = excluded.phone,
    open_time = excluded.open_time,
    close_time = excluded.close_time,
    slot_minutes = excluded.slot_minutes,
    department = excluded.department;
end $$;
