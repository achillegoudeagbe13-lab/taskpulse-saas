-- Supabase Initialization Script
-- Generated from Prisma schema (taskpilse2)
-- Database: PostgreSQL
-- Schema: public

-- ===========================================
-- ENUM TYPES
-- ===========================================

CREATE TYPE "Role" AS ENUM ('ADMIN', 'EMPLOYE', 'STAGIAIRE');
CREATE TYPE "UserStatus" AS ENUM ('ACTIF', 'INACTIF', 'SUSPENDU');
CREATE TYPE "TaskStatus" AS ENUM ('TERMINE', 'EN_COURS', 'BLOQUE', 'EN_ATTENTE');
CREATE TYPE "TaskPriority" AS ENUM ('BASSE', 'MOYENNE', 'HAUTE');
CREATE TYPE "ActivityStatus" AS ENUM ('TERMINE', 'EN_COURS', 'BLOQUE');
CREATE TYPE "JournalEntryStatus" AS ENUM ('BROUILLON', 'ENREGISTREE', 'VALIDEE', 'MODIFICATION_DEMANDEE', 'EN_ATTENTE_VALIDATION');
CREATE TYPE "PlatformRole" AS ENUM ('USER', 'PLATFORM_SUPER_ADMIN');
CREATE TYPE "OrgRole" AS ENUM ('ORGANIZATION_ADMIN', 'EMPLOYEE', 'INTERN');
CREATE TYPE "OrganizationStatus" AS ENUM ('ACTIVE', 'SUSPENDED');
CREATE TYPE "InvitationStatus" AS ENUM ('PENDING', 'ACCEPTED', 'REVOKED');
CREATE TYPE "PlanTier" AS ENUM ('T1', 'T2', 'T3', 'T4');
CREATE TYPE "PlanStatus" AS ENUM ('ACTIVE', 'EXPIRED', 'LOCKED');
CREATE TYPE "LicenseStatus" AS ENUM ('UNUSED', 'USED', 'REVOKED');
CREATE TYPE "TimeEntryMode" AS ENUM ('TIMER', 'MANUAL');
CREATE TYPE "LeaveStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED');
CREATE TYPE "MeetingAttendeeStatus" AS ENUM ('PENDING', 'ACCEPTED', 'DECLINED', 'TENTATIVE');
-- ===========================================
-- TABLES - RoleDefinition
-- ===========================================

CREATE TABLE "RoleDefinition" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "name" "Role" UNIQUE NOT NULL,
  "description" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT NOW()
);

-- ===========================================
-- TABLES - Department
-- ===========================================

CREATE TABLE "Department" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "name" TEXT NOT NULL,
  "organizationId" TEXT,
  CONSTRAINT "Department_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Department_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE SET NULL
);

-- ===========================================
-- TABLES - Organization
-- ===========================================

CREATE TABLE "Organization" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "name" TEXT,
  "slug" TEXT UNIQUE,
  "sector" TEXT,
  "country" TEXT,
  "contactEmail" TEXT,
  "phone" TEXT,
  "status" "OrganizationStatus" NOT NULL DEFAULT 'ACTIVE',
  "planTier" "PlanTier",
  "planStatus" "PlanStatus" NOT NULL DEFAULT 'ACTIVE',
  "planExpiresAt" TIMESTAMP(3),
  "licenseCodeId" TEXT UNIQUE,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT NOW()
);

-- ===========================================
-- TABLES - Membership
-- ===========================================

CREATE TABLE "Membership" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "userId" TEXT NOT NULL,
  "organizationId" TEXT NOT NULL,
  "role" "OrgRole" NOT NULL DEFAULT 'EMPLOYEE',
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT NOW(),
  CONSTRAINT "Membership_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Membership_userId_organizationId_unique" UNIQUE ("userId", "organizationId"),
  CONSTRAINT "Membership_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE
);

-- ===========================================
-- TABLES - Invitation
-- ===========================================

CREATE TABLE "Invitation" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "token" TEXT NOT NULL UNIQUE,
  "organizationId" TEXT NOT NULL,
  "email" TEXT,
  "firstName" TEXT,
  "lastName" TEXT,
  "role" "OrgRole" NOT NULL DEFAULT 'EMPLOYEE',
  "status" "InvitationStatus" NOT NULL DEFAULT 'PENDING',
  "invitedById" TEXT,
  "expiresAt" TIMESTAMP(3),
  "acceptedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT NOW(),
  CONSTRAINT "Invitation_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "Invitation_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE,
  CONSTRAINT "Invitation_invitedById_fkey" FOREIGN KEY ("invitedById") REFERENCES "User"("id") ON DELETE SET NULL
);

-- ===========================================
-- TABLES - User
-- ===========================================

CREATE TABLE "User" (
  "id" TEXT NOT NULL PRIMARY KEY DEFAULT (gen_random_uuid()),
  "firstName" TEXT NOT NULL,
  "lastName" TEXT NOT NULL,
  "username" TEXT UNIQUE NOT NULL,
  "email" TEXT UNIQUE,
  "phone" TEXT,
  "passwordHash" TEXT NOT NULL,
  "photoUrl" TEXT,
  "role" "Role" NOT NULL DEFAULT 'EMPLOYE',
  "status" "UserStatus" NOT NULL DEFAULT 'ACTIF',
  "roleDefinitionId" TEXT,
  "roleId" TEXT,
  "departmentId" TEXT,
  "lastLoginAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT NOW(),
  "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT NOW(),
  CONSTRAINT "User_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "User_roleDefinitionId_fkey" FOREIGN KEY ("roleDefinitionId") REFERENCES "RoleDefinition"("id") ON DELETE SET NULL,
  CONSTRAINT "User_roleId_fkey" FOREIGN KEY ("roleId") REFERENCES "Role"("id") ON DELETE SET NULL,
  CONSTRAINT "User_departmentId_fkey" FOREIGN KEY ("departmentId") REFERENCES "Department"("id") ON DELETE SET NULL
);
-- ===========================================
-- INDEXES
-- ===========================================

CREATE INDEX "Department_organizationId_idx" ON "Department"("organizationId");
CREATE INDEX "SystemSetting_organizationId_key_idx" ON "SystemSetting"("organizationId", "key");
CREATE INDEX "Organization_slug_idx" ON "Organization"("slug");
CREATE INDEX "Membership_userId_organizationId_idx" ON "Membership"("userId", "organizationId");
CREATE INDEX "Membership_organizationId_idx" ON "Membership"("organizationId");
CREATE INDEX "Invitation_organizationId_status_idx" ON "Invitation"("organizationId", "status");
CREATE INDEX "Invitation_token_idx" ON "Invitation"("token");
CREATE INDEX "User_username_idx" ON "User"("username");
CREATE INDEX "User_email_idx" ON "User"("email");
CREATE INDEX "User_roleId_idx" ON "User"("roleId");
CREATE INDEX "User_departmentId_idx" ON "User"("departmentId");
CREATE INDEX "Profile_userId_idx" ON "Profile"("userId");
CREATE INDEX "Session_userId_idx" ON "Session"("userId");
CREATE INDEX "Task_creatorId_idx" ON "Task"("creatorId");
CREATE INDEX "Task_assigneeId_idx" ON "Task"("assigneeId");
CREATE INDEX "Task_departmentId_idx" ON "Task"("departmentId");
CREATE INDEX "Task_organizationId_idx" ON "Task"("organizationId");
CREATE INDEX "TaskComment_taskId_idx" ON "TaskComment"("taskId");
CREATE INDEX "TaskComment_authorId_idx" ON "TaskComment"("authorId");
CREATE INDEX "Attendance_userId_idx" ON "Attendance"("userId");
CREATE INDEX "Attendance_organizationId_idx" ON "Attendance"("organizationId");
CREATE INDEX "Activity_userId_idx" ON "Activity"("userId");
CREATE INDEX "Activity_organizationId_idx" ON "Activity"("organizationId");
CREATE INDEX "Announcement_authorId_idx" ON "Announcement"("authorId");
CREATE INDEX "Announcement_organizationId_idx" ON "Announcement"("organizationId");
CREATE INDEX "AnnouncementComment_announcementId_idx" ON "AnnouncementComment"("announcementId");
CREATE INDEX "AnnouncementComment_authorId_idx" ON "AnnouncementComment"("authorId");
CREATE INDEX "AnnouncementReaction_announcementId_userId_idx" ON "AnnouncementReaction"("announcementId", "userId");
CREATE INDEX "Message_senderId_idx" ON "Message"("senderId");
CREATE INDEX "Message_recipientId_idx" ON "Message"("recipientId");
CREATE INDEX "Notification_userId_idx" ON "Notification"("userId");
CREATE INDEX "AuditLog_userId_idx" ON "AuditLog"("userId");
CREATE INDEX "AuditLog_createdAt_idx" ON "AuditLog"("createdAt");
CREATE INDEX "LeaveRequest_userId_idx" ON "LeaveRequest"("userId");
CREATE INDEX "LeaveRequest_status_idx" ON "LeaveRequest"("status");
CREATE INDEX "Meeting_createdById_idx" ON "Meeting"("createdById");
CREATE INDEX "MeetingRoom_organizationId_idx" ON "MeetingRoom"("organizationId");
CREATE INDEX "MeetingRoom_departmentId_idx" ON "MeetingRoom"("departmentId");
CREATE INDEX "MeetingAttendee_meetingId_userId_idx" ON "MeetingAttendee"("meetingId", "userId");
CREATE INDEX "PasswordReset_tokenHash_idx" ON "PasswordReset"("tokenHash");
CREATE INDEX "LicenseCode_tier_status_idx" ON "LicenseCode"("tier", "status");
CREATE INDEX "TimeEntry_userId_idx" ON "TimeEntry"("userId");
CREATE INDEX "TimeEntry_taskId_idx" ON "TimeEntry"("taskId");
CREATE INDEX "ActivityEvent_actorId_idx" ON "ActivityEvent"("actorId");
CREATE INDEX "ActivityEvent_organizationId_idx" ON "ActivityEvent"("organizationId");
CREATE INDEX "MeetingNote_meetingId_idx" ON "MeetingNote"("meetingId");
CREATE INDEX "MeetingNote_authorId_idx" ON "MeetingNote"("authorId");
CREATE INDEX "ProjectDocument_organizationId_idx" ON "ProjectDocument"("organizationId");
CREATE INDEX "ProjectDocument_taskId_idx" ON "ProjectDocument"("taskId");
CREATE INDEX "PlanRequest_organizationId_idx" ON "PlanRequest"("organizationId");
CREATE INDEX "SupportMessage_requestId_idx" ON "SupportMessage"("requestId");