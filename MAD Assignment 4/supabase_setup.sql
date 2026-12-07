-- ============================================================================
-- STUDENT RECORD MANAGEMENT SYSTEM - SUPABASE DATABASE SETUP SCRIPT
-- Project URL: https://apjumaqkrezusoelgohe.supabase.co
-- ============================================================================

-- 1. Create Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 2. Create Students Table
CREATE TABLE IF NOT EXISTS public.students (
    id UUID PRIMARY KEY,
    full_name TEXT NOT NULL,
    roll_number TEXT NOT NULL UNIQUE,
    registration_number TEXT NOT NULL UNIQUE,
    email TEXT NOT NULL,
    phone TEXT NOT NULL,
    gender TEXT NOT NULL,
    department TEXT NOT NULL,
    semester TEXT NOT NULL,
    session TEXT NOT NULL,
    address TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    admission_date DATE NOT NULL,
    profile_image TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Create Indexes for High-Performance Queries
CREATE INDEX IF NOT EXISTS idx_students_roll_number ON public.students(roll_number);
CREATE INDEX IF NOT EXISTS idx_students_registration_number ON public.students(registration_number);
CREATE INDEX IF NOT EXISTS idx_students_department ON public.students(department);
CREATE INDEX IF NOT EXISTS idx_students_semester ON public.students(semester);

-- 4. Create Trigger Function to Automatically Update updated_at Timestamp
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply Trigger to Students Table
DROP TRIGGER IF EXISTS set_students_updated_at ON public.students;
CREATE TRIGGER set_students_updated_at
BEFORE UPDATE ON public.students
FOR EACH ROW
EXECUTE FUNCTION update_modified_column();

-- 5. Grant Permissions to Anon & Authenticated Roles
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON TABLE public.students TO anon, authenticated, service_role;

-- 6. Enable Row Level Security (RLS)
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;

-- 7. Clean up any existing policies to prevent duplicate policy errors
DROP POLICY IF EXISTS "Enable read access for all users" ON public.students;
DROP POLICY IF EXISTS "Enable insert access for all users" ON public.students;
DROP POLICY IF EXISTS "Enable update access for all users" ON public.students;
DROP POLICY IF EXISTS "Enable delete access for all users" ON public.students;
DROP POLICY IF EXISTS "Enable full access for all users" ON public.students;

-- 8. Create RLS Policies for Public/Anon Access (using publishable key)
CREATE POLICY "Enable read access for all users"
ON public.students FOR SELECT
TO public, anon, authenticated
USING (true);

CREATE POLICY "Enable insert access for all users"
ON public.students FOR INSERT
TO public, anon, authenticated
WITH CHECK (true);

CREATE POLICY "Enable update access for all users"
ON public.students FOR UPDATE
TO public, anon, authenticated
USING (true)
WITH CHECK (true);

CREATE POLICY "Enable delete access for all users"
ON public.students FOR DELETE
TO public, anon, authenticated
USING (true);

-- 9. Force PostgREST Schema Cache Reload
NOTIFY pgrst, 'reload schema';

-- ============================================================================
-- VERIFICATION QUERY
-- ============================================================================
SELECT COUNT(*) AS total_students FROM public.students;
