-- Migration: 20260105000000_strengthen_rbac_and_rls.sql
-- Strengthen Role-Based Access Control (RBAC) and Row Level Security (RLS) across all tables

-- 1. Tighten child_vaccines insert policy (replace WITH CHECK (true) with ownership/clinic check)
DROP POLICY IF EXISTS cv_insert ON public.child_vaccines;
CREATE POLICY cv_insert ON public.child_vaccines
  FOR INSERT TO authenticated
  WITH CHECK (public.can_access_child(child_id));

-- 2. Prevent privilege escalation on profiles:
--    New self-registered profiles via client may only insert role = 'parent' or 'doctor'
--    (and role updates remain strictly blocked by trigger profiles_no_role_change).
DROP POLICY IF EXISTS profiles_insert ON public.profiles;
CREATE POLICY profiles_insert ON public.profiles
  FOR INSERT TO authenticated
  WITH CHECK (
    id = auth.uid()
    AND role IN ('parent', 'doctor')
  );

-- 3. Ensure clinics_insert strictly requires verified doctor role
DROP POLICY IF EXISTS clinics_insert ON public.clinics;
CREATE POLICY clinics_insert ON public.clinics
  FOR INSERT TO authenticated
  WITH CHECK (
    doctor_id = auth.uid()
    AND public.is_doctor()
  );

-- 4. Add missing RLS policies for department sub-tables that had RLS enabled
--    in 20260102000000_multi_department_clinics.sql without policies.

-- derma_sessions
DROP POLICY IF EXISTS derma_sessions_parent_select ON public.derma_sessions;
DROP POLICY IF EXISTS derma_sessions_doctor_all ON public.derma_sessions;
CREATE POLICY derma_sessions_parent_select ON public.derma_sessions
  FOR SELECT TO authenticated
  USING (public.is_child_parent(patient_id));
CREATE POLICY derma_sessions_doctor_all ON public.derma_sessions
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- anc_checkups
DROP POLICY IF EXISTS anc_checkups_parent_select ON public.anc_checkups;
DROP POLICY IF EXISTS anc_checkups_doctor_all ON public.anc_checkups;
CREATE POLICY anc_checkups_parent_select ON public.anc_checkups
  FOR SELECT TO authenticated
  USING (public.is_child_parent(patient_id));
CREATE POLICY anc_checkups_doctor_all ON public.anc_checkups
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- eye_exam_records
DROP POLICY IF EXISTS eye_exam_parent_select ON public.eye_exam_records;
DROP POLICY IF EXISTS eye_exam_doctor_all ON public.eye_exam_records;
CREATE POLICY eye_exam_parent_select ON public.eye_exam_records
  FOR SELECT TO authenticated
  USING (public.is_child_parent(patient_id));
CREATE POLICY eye_exam_doctor_all ON public.eye_exam_records
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- therapy_notes
DROP POLICY IF EXISTS therapy_notes_parent_select ON public.therapy_notes;
DROP POLICY IF EXISTS therapy_notes_doctor_all ON public.therapy_notes;
CREATE POLICY therapy_notes_parent_select ON public.therapy_notes
  FOR SELECT TO authenticated
  USING (public.is_child_parent(patient_id));
CREATE POLICY therapy_notes_doctor_all ON public.therapy_notes
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- coping_goals
DROP POLICY IF EXISTS coping_goals_parent_select ON public.coping_goals;
DROP POLICY IF EXISTS coping_goals_doctor_all ON public.coping_goals;
CREATE POLICY coping_goals_parent_select ON public.coping_goals
  FOR SELECT TO authenticated
  USING (public.is_child_parent(patient_id));
CREATE POLICY coping_goals_doctor_all ON public.coping_goals
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- 5. Tighten doctor policies on primary department tables with WITH CHECK + is_doctor()
DROP POLICY IF EXISTS "dental_doctor_all" ON public.dental_tooth_records;
CREATE POLICY "dental_doctor_all" ON public.dental_tooth_records
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

DROP POLICY IF EXISTS "derma_doctor_all" ON public.derma_comparisons;
CREATE POLICY "derma_doctor_all" ON public.derma_comparisons
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

DROP POLICY IF EXISTS "pregnancy_doctor_all" ON public.pregnancy_records;
CREATE POLICY "pregnancy_doctor_all" ON public.pregnancy_records
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

DROP POLICY IF EXISTS "ophthalmology_doctor_all" ON public.ophthalmology_refractions;
CREATE POLICY "ophthalmology_doctor_all" ON public.ophthalmology_refractions
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

DROP POLICY IF EXISTS "psychiatry_doctor_all" ON public.psychiatry_screeners;
CREATE POLICY "psychiatry_doctor_all" ON public.psychiatry_screeners
  FOR ALL TO authenticated
  USING (public.is_doctor() AND public.can_access_child(patient_id))
  WITH CHECK (public.is_doctor() AND public.can_access_child(patient_id));

-- 6. Grant permissions on department tables to authenticated users (enforced by RLS)
GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.dental_tooth_records,
  public.derma_comparisons,
  public.derma_sessions,
  public.pregnancy_records,
  public.anc_checkups,
  public.ophthalmology_refractions,
  public.eye_exam_records,
  public.psychiatry_screeners,
  public.therapy_notes,
  public.coping_goals
TO authenticated;
