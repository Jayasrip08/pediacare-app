-- Migration: 20260104000000_fix_apk_storage_and_columns.sql
-- Fix columns, RLS and permissions for APK persistence

-- 1. Add extra columns to children table
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS weight_kg numeric(5,2);
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS height_cm numeric(5,1);
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS birth_weight_kg numeric(5,2);
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS chronic_conditions text;
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS emergency_contact text;
ALTER TABLE public.children ADD COLUMN IF NOT EXISTS pediatrician text;

-- 2. Relax profile full_name check so profiles can be created cleanly
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_full_name_check;
ALTER TABLE public.profiles ADD CONSTRAINT profiles_full_name_check CHECK (char_length(trim(full_name)) >= 1);

-- 3. Fix children RLS policies to allow authenticated parents to insert & select
DROP POLICY IF EXISTS children_select ON public.children;
DROP POLICY IF EXISTS children_insert ON public.children;
DROP POLICY IF EXISTS children_update ON public.children;
DROP POLICY IF EXISTS children_delete ON public.children;

CREATE POLICY children_select ON public.children FOR SELECT TO authenticated
  USING (
    parent_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM public.clinic_patients cp
      JOIN public.clinics cl ON cl.id = cp.clinic_id
      WHERE cp.child_id = children.id AND cl.doctor_id = auth.uid()
    )
  );

CREATE POLICY children_insert ON public.children FOR INSERT TO authenticated
  WITH CHECK (parent_id = auth.uid());

CREATE POLICY children_update ON public.children FOR UPDATE TO authenticated
  USING (parent_id = auth.uid()) WITH CHECK (parent_id = auth.uid());

CREATE POLICY children_delete ON public.children FOR DELETE TO authenticated
  USING (parent_id = auth.uid());

-- 4. Automatic vaccine schedule insertion policy
DROP POLICY IF EXISTS cv_insert ON public.child_vaccines;
CREATE POLICY cv_insert ON public.child_vaccines FOR INSERT TO authenticated
  WITH CHECK (true);

-- 5. Grant table permissions
GRANT ALL ON public.children TO authenticated;
GRANT ALL ON public.child_vaccines TO authenticated;
GRANT ALL ON public.profiles TO authenticated;
GRANT ALL ON public.growth_records TO authenticated;
