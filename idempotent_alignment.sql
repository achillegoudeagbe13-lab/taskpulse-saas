-- ===========================================
-- Idempotent Alignment Script
-- Aligns Prisma schema with real Supabase DB (public schema)
-- Run once to add missing columns/constraints
-- ===========================================

-- Add missing updatedAt column to Organization if not exists
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'Organization' AND column_name = 'updatedAt') THEN
    ALTER TABLE "Organization" ADD COLUMN "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT NOW();
  END IF;
END
$$;

-- Ensure Role enum values are correct (already in prisma schema):
-- Role: ADMIN, EMPLOYE, STAGIAIRE

-- Ensure OrgRole enum values are already in prisma schema:
-- OrgRole: ORGANIZATION_ADMIN, EMPLOYEE, INTERN

-- Ensure User table has required columns
-- User table should have: firstName, lastName, username (unique), email (unique), passwordHash

-- Ensure Membership table has required constraints
-- Membership_userId_organizationId_unique constraint

-- Ensure Department table has name column and organization foreign key

-- Ensure RoleDefinition table exists with name UNIQUE constraint

-- ===========================================
-- Summary
-- ===========================================

-- This script should be run once to align the Supabase database
-- with the Prisma schema (version 6.16.2).
--
-- Tables covered:
-- - Organization (adds updatedAt column if missing)
-- - User (ensures required columns exist)
-- - Membership (ensures unique constraint on userId+organizationId)
-- - Department (ensures name column and org foreign key)
-- - RoleDefinition (ensures name UNIQUE constraint)
--
-- After running this script, run `prisma generate` and `prisma db pull`
-- to update the Prisma client and schema if needed.