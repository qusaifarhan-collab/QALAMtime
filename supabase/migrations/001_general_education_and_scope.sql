-- ============================================================
-- QALAM-Q: التعليم العام / اختبارات القبول + صلاحيات المشرفين
-- نفّذ هذا الملف في Supabase SQL Editor
-- ============================================================

-- 1) تعطيل RLS مؤقتاً لجدول المشرفين (لحل مشكلة الإضافة)
ALTER TABLE authorized_roles DISABLE ROW LEVEL SECURITY;

-- 2) إضافة عمود scope لتحديد مجال إشراف المشرف
ALTER TABLE authorized_roles
  ADD COLUMN IF NOT EXISTS scope TEXT NOT NULL DEFAULT 'university'
  CHECK (scope IN ('all', 'university', 'general_education'));

-- تحديث المدير العام الحالي ليملك صلاحية شاملة
UPDATE authorized_roles
SET scope = 'all'
WHERE role = 'super_admin';

-- ============================================================
-- 3) جداول التعليم العام والقبول
-- ============================================================

-- المسارات / المراحل (تاسع، ثالث ثانوي، اختبارات القبول)
CREATE TABLE IF NOT EXISTS general_tracks (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name        TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- المواد (مرتبطة بالمسار)
CREATE TABLE IF NOT EXISTS general_subjects (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  track_id    UUID NOT NULL REFERENCES general_tracks(id) ON DELETE CASCADE,
  name        TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_general_subjects_track_id
  ON general_subjects(track_id);

-- بنك الأسئلة (مرتبط بالمادة)
CREATE TABLE IF NOT EXISTS general_questions (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_id      UUID NOT NULL REFERENCES general_subjects(id) ON DELETE CASCADE,
  question_text   TEXT NOT NULL,
  question_type   TEXT NOT NULL CHECK (question_type IN ('mcq', 'true_false')),
  option_a        TEXT,
  option_b        TEXT,
  option_c        TEXT,
  option_d        TEXT,
  correct_answer  TEXT NOT NULL,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_general_questions_subject_id
  ON general_questions(subject_id);

-- تعطيل RLS على الجداول الجديدة (للتطوير — يمكن تفعيلها لاحقاً)
ALTER TABLE general_tracks      DISABLE ROW LEVEL SECURITY;
ALTER TABLE general_subjects    DISABLE ROW LEVEL SECURITY;
ALTER TABLE general_questions   DISABLE ROW LEVEL SECURITY;

-- ============================================================
-- 4) بيانات أولية للمسارات الافتراضية
-- ============================================================
INSERT INTO general_tracks (name)
SELECT v.name
FROM (VALUES
  ('الصف التاسع'),
  ('الثالث الثانوي'),
  ('اختبارات القبول')
) AS v(name)
WHERE NOT EXISTS (SELECT 1 FROM general_tracks LIMIT 1);
