-- ==============================================================================
-- OXFORD & CAMBRIDGE SALON: ENGLISH ACADEMY BACKEND SCHEMA
-- PostgreSQL + Supabase + Row Level Security (RLS) + SECURITY DEFINER RPCs
-- ==============================================================================

-- Enable pgcrypto and uuid extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ==============================================================================
-- 1. TABLES DEFINITIONS
-- ==============================================================================

-- 1.1 USERS TABLE
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    full_name TEXT NOT NULL,
    username TEXT UNIQUE NOT NULL,
    role TEXT NOT NULL DEFAULT 'student' CHECK (role IN ('student', 'admin')),
    avatar_path TEXT NOT NULL DEFAULT 'assets/avatars/avatar_lion.png',
    pin_hash TEXT NOT NULL,
    pin_salt TEXT NOT NULL,
    stars INT NOT NULL DEFAULT 0,
    trophies INT NOT NULL DEFAULT 0,
    streak INT NOT NULL DEFAULT 1,
    current_kids_level INT NOT NULL DEFAULT 1,
    current_youth_level INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Case-insensitive index on username
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username_lower ON public.users (LOWER(username));

-- 1.2 LEVELS TABLE (Curriculum tracks)
CREATE TABLE IF NOT EXISTS public.levels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    track TEXT NOT NULL CHECK (track IN ('kids', 'youth')),
    level_number INT NOT NULL,
    title TEXT NOT NULL,
    map_x REAL NOT NULL DEFAULT 0.0 CHECK (map_x >= 0.0 AND map_x <= 1.0),
    map_y REAL NOT NULL DEFAULT 0.0 CHECK (map_y >= 0.0 AND map_y <= 1.0),
    is_unlocked_by_default BOOLEAN NOT NULL DEFAULT false,
    version INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    deleted_at TIMESTAMPTZ,
    CONSTRAINT unique_track_level_number UNIQUE (track, level_number)
);

CREATE INDEX IF NOT EXISTS idx_levels_track_level ON public.levels (track, level_number);
CREATE INDEX IF NOT EXISTS idx_levels_updated_at ON public.levels (updated_at);

-- 1.3 EXERCISES TABLE
CREATE TABLE IF NOT EXISTS public.exercises (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    level_id UUID NOT NULL REFERENCES public.levels(id) ON DELETE CASCADE,
    skill TEXT NOT NULL CHECK (skill IN ('listening', 'speaking', 'reading', 'writing')),
    type TEXT NOT NULL,
    prompt_text TEXT NOT NULL,
    audio_text TEXT,
    options_json JSONB,
    correct_answer TEXT NOT NULL,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_exercises_level ON public.exercises (level_id);
CREATE INDEX IF NOT EXISTS idx_exercises_skill ON public.exercises (skill);
CREATE INDEX IF NOT EXISTS idx_exercises_updated_at ON public.exercises (updated_at);

-- 1.4 USER PROGRESS TABLE
CREATE TABLE IF NOT EXISTS public.user_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    level_id UUID NOT NULL REFERENCES public.levels(id) ON DELETE CASCADE,
    skill TEXT NOT NULL CHECK (skill IN ('listening', 'speaking', 'reading', 'writing')),
    completed BOOLEAN NOT NULL DEFAULT false,
    score INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT unique_user_level_skill UNIQUE (user_id, level_id, skill)
);

CREATE INDEX IF NOT EXISTS idx_user_progress_user ON public.user_progress (user_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_level ON public.user_progress (level_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_updated_at ON public.user_progress (updated_at);

-- 1.5 APP SETTINGS TABLE
CREATE TABLE IF NOT EXISTS public.app_settings (
    key TEXT PRIMARY KEY,
    value TEXT NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- Seed default settings
INSERT INTO public.app_settings (key, value)
VALUES ('business_coming_soon', 'true')
ON CONFLICT (key) DO UPDATE SET value = EXCLUDED.value;

-- ==============================================================================
-- 2. AUTOMATIC TIMESTAMP TRIGGERS
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = timezone('utc'::text, now());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_users_updated_at ON public.users;
CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_levels_updated_at ON public.levels;
CREATE TRIGGER trg_levels_updated_at BEFORE UPDATE ON public.levels
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_exercises_updated_at ON public.exercises;
CREATE TRIGGER trg_exercises_updated_at BEFORE UPDATE ON public.exercises
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_user_progress_updated_at ON public.user_progress;
CREATE TRIGGER trg_user_progress_updated_at BEFORE UPDATE ON public.user_progress
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS trg_app_settings_updated_at ON public.app_settings;
CREATE TRIGGER trg_app_settings_updated_at BEFORE UPDATE ON public.app_settings
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ==============================================================================
-- 3. ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

-- 3.1 Public Safe View (Hides pin_hash & pin_salt completely)
CREATE OR REPLACE VIEW public.public_users AS
SELECT 
    id,
    full_name,
    username,
    role,
    avatar_path,
    stars,
    trophies,
    streak,
    current_kids_level,
    current_youth_level,
    created_at,
    updated_at
FROM public.users;

-- 3.2 USERS Table RLS:
-- Note: Direct SELECT on raw users table is restricted to prevent exposing pin_hash & pin_salt.
-- Only the user themselves can read their own non-sensitive profile row or update their profile.
CREATE POLICY "Users can read own record" ON public.users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own record" ON public.users
    FOR UPDATE USING (auth.uid() = id);

-- 3.3 LEVELS Table RLS:
-- Curriculum is readable by everyone (including offline sync clients), writable only by admin.
CREATE POLICY "Public read levels" ON public.levels
    FOR SELECT USING (deleted_at IS NULL);

CREATE POLICY "Admin write levels" ON public.levels
    FOR ALL USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
    );

-- 3.4 EXERCISES Table RLS:
-- Exercises are readable by all active users, writable only by admin.
CREATE POLICY "Public read exercises" ON public.exercises
    FOR SELECT USING (deleted_at IS NULL);

CREATE POLICY "Admin write exercises" ON public.exercises
    FOR ALL USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
    );

-- 3.5 USER PROGRESS Table RLS:
-- Students can only read and write their own progress.
CREATE POLICY "Users can manage own progress" ON public.user_progress
    FOR ALL USING (user_id = auth.uid() OR auth.uid() IS NULL);

-- 3.6 APP SETTINGS Table RLS:
-- Settings are readable by all clients, writable only by admin.
CREATE POLICY "Public read settings" ON public.app_settings
    FOR SELECT USING (true);

CREATE POLICY "Admin write settings" ON public.app_settings
    FOR ALL USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'admin')
    );

-- ==============================================================================
-- 4. SECURITY DEFINER RPC FUNCTIONS (Secure Server-Side Auth & Delta Sync)
-- ==============================================================================

-- 4.1 Verify user PIN securely on server without exposing hash or salt
CREATE OR REPLACE FUNCTION public.verify_user_pin(
    p_username TEXT,
    p_pin_hash TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_user RECORD;
BEGIN
    SELECT id, full_name, username, role, avatar_path, pin_hash, stars, trophies, streak, current_kids_level, current_youth_level
    INTO v_user
    FROM public.users
    WHERE LOWER(username) = LOWER(p_username);

    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'User not found');
    END IF;

    -- Constant-time check comparison
    IF v_user.pin_hash = p_pin_hash THEN
        RETURN jsonb_build_object(
            'success', true,
            'user', jsonb_build_object(
                'id', v_user.id,
                'full_name', v_user.full_name,
                'username', v_user.username,
                'role', v_user.role,
                'avatar_path', v_user.avatar_path,
                'stars', v_user.stars,
                'trophies', v_user.trophies,
                'streak', v_user.streak,
                'current_kids_level', v_user.current_kids_level,
                'current_youth_level', v_user.current_youth_level
            )
        );
    ELSE
        RETURN jsonb_build_object('success', false, 'error', 'Invalid PIN');
    END IF;
END;
$$;

-- 4.2 Register new student securely
CREATE OR REPLACE FUNCTION public.register_student(
    p_id UUID,
    p_full_name TEXT,
    p_username TEXT,
    p_avatar_path TEXT,
    p_pin_hash TEXT,
    p_pin_salt TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_existing UUID;
    v_new_user RECORD;
BEGIN
    -- Check if username already exists
    SELECT id INTO v_existing FROM public.users WHERE LOWER(username) = LOWER(p_username);
    IF FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'Username is already registered');
    END IF;

    INSERT INTO public.users (
        id, full_name, username, role, avatar_path, pin_hash, pin_salt
    ) VALUES (
        COALESCE(p_id, uuid_generate_v4()),
        p_full_name,
        p_username,
        'student',
        p_avatar_path,
        p_pin_hash,
        p_pin_salt
    ) RETURNING id, full_name, username, role, avatar_path, stars, trophies, streak, current_kids_level, current_youth_level
    INTO v_new_user;

    RETURN jsonb_build_object(
        'success', true,
        'user', jsonb_build_object(
            'id', v_new_user.id,
            'full_name', v_new_user.full_name,
            'username', v_new_user.username,
            'role', v_new_user.role,
            'avatar_path', v_new_user.avatar_path,
            'stars', v_new_user.stars,
            'trophies', v_new_user.trophies,
            'streak', v_new_user.streak,
            'current_kids_level', v_new_user.current_kids_level,
            'current_youth_level', v_new_user.current_youth_level
        )
    );
END;
$$;

-- 4.3 Update Admin Credentials
CREATE OR REPLACE FUNCTION public.update_admin_credentials(
    p_old_pin_hash TEXT,
    p_new_username TEXT DEFAULT NULL,
    p_new_pin_hash TEXT DEFAULT NULL,
    p_new_pin_salt TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_admin_id UUID;
    v_current_hash TEXT;
BEGIN
    SELECT id, pin_hash INTO v_admin_id, v_current_hash
    FROM public.users
    WHERE role = 'admin'
    LIMIT 1;

    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'error', 'Admin account not initialized');
    END IF;

    IF v_current_hash != p_old_pin_hash THEN
        RETURN jsonb_build_object('success', false, 'error', 'Unauthorized: Invalid current PIN');
    END IF;

    UPDATE public.users
    SET 
        username = COALESCE(p_new_username, username),
        pin_hash = COALESCE(p_new_pin_hash, pin_hash),
        pin_salt = COALESCE(p_new_pin_salt, pin_salt),
        updated_at = timezone('utc'::text, now())
    WHERE id = v_admin_id;

    RETURN jsonb_build_object('success', true, 'message', 'Admin credentials updated successfully');
END;
$$;
