-- HTI Campus Reporting System - Idempotent Migration Script
-- 1. Building table
IF OBJECT_ID('dbo.Building', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Building (
        code VARCHAR(20) PRIMARY KEY,
        nameAr NVARCHAR(120) NOT NULL,
        nameEn VARCHAR(120) NOT NULL,
        facultyAr NVARCHAR(160) NULL,
        facultyEn VARCHAR(160) NULL,
        isAcademic BIT NOT NULL DEFAULT 1,
        sortOrder INT NOT NULL DEFAULT 0,
        isActive BIT NOT NULL DEFAULT 1
    );
END;

-- 2. User columns
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'hashedUniversityId')
    ALTER TABLE dbo.[User] ADD hashedUniversityId VARCHAR(256) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'department')
    ALTER TABLE dbo.[User] ADD department NVARCHAR(120) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'team')
    ALTER TABLE dbo.[User] ADD team VARCHAR(50) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'isActive')
    ALTER TABLE dbo.[User] ADD isActive BIT NOT NULL DEFAULT 1;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'isTeamSupervisor')
    ALTER TABLE dbo.[User] ADD isTeamSupervisor BIT NOT NULL DEFAULT 0;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'accountStatus')
    ALTER TABLE dbo.[User] ADD accountStatus VARCHAR(20) NOT NULL DEFAULT 'pending';
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'universityCardUrl')
    ALTER TABLE dbo.[User] ADD universityCardUrl VARCHAR(2048) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'approvedById')
    ALTER TABLE dbo.[User] ADD approvedById VARCHAR(450) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'approvedAt')
    ALTER TABLE dbo.[User] ADD approvedAt DATETIME2 NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'rejectionReason')
    ALTER TABLE dbo.[User] ADD rejectionReason NVARCHAR(500) NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.[User]') AND name = 'IX_User_HashedUniversityId')
    CREATE UNIQUE INDEX IX_User_HashedUniversityId ON dbo.[User](hashedUniversityId) WHERE hashedUniversityId IS NOT NULL;

-- 3. Report columns
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'buildingId')
BEGIN
    ALTER TABLE dbo.Report ADD buildingId VARCHAR(20) NULL;
    UPDATE dbo.Report SET buildingId = 'DEAN' WHERE buildingId IS NULL;
    ALTER TABLE dbo.Report ALTER COLUMN buildingId VARCHAR(20) NOT NULL;
END;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'locationDetail')
    ALTER TABLE dbo.Report ADD locationDetail NVARCHAR(500) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'priority')
    ALTER TABLE dbo.Report ADD priority VARCHAR(20) NOT NULL DEFAULT 'normal';
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'assignedToId')
    ALTER TABLE dbo.Report ADD assignedToId VARCHAR(450) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'team')
    ALTER TABLE dbo.Report ADD team VARCHAR(50) NOT NULL DEFAULT 'security';
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Report') AND name = 'securityNote')
    ALTER TABLE dbo.Report ADD securityNote NVARCHAR(MAX) NULL;

-- 4. ReportStatusHistory table
IF OBJECT_ID('dbo.ReportStatusHistory', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ReportStatusHistory (
        statusHistoryId VARCHAR(450) PRIMARY KEY,
        reportId VARCHAR(450) NOT NULL REFERENCES dbo.Report(reportId) ON DELETE CASCADE,
        fromStatus VARCHAR(50) NULL,
        toStatus VARCHAR(50) NOT NULL,
        changedById VARCHAR(450) NULL,
        note NVARCHAR(MAX) NULL,
        createdAt DATETIME2 NOT NULL DEFAULT GETUTCDATE()
    );
END;

-- 5. Migrate old roles & statuses & categories
UPDATE dbo.[User] SET role = 'student' WHERE role = 'citizen';
UPDATE dbo.[User] SET role = 'security' WHERE role = 'officer';
UPDATE dbo.[User] SET role = 'student', isActive = 0 WHERE role = 'lawyer';

UPDATE dbo.Report SET status = 'UnderReview' WHERE status = 'PendingLawyerReview';
UPDATE dbo.Report SET status = 'ReturnedToReporter' WHERE status = 'ReturnedToCitizen';

UPDATE dbo.Report SET categoryId = 'security_safety', team = 'security' WHERE categoryId IN ('crime', 'theft', 'trespass', 'fire_hazard', 'safety_hazard');
UPDATE dbo.Report SET categoryId = 'transport_waiting', team = 'security' WHERE categoryId IN ('traffic', 'parking');
UPDATE dbo.Report SET categoryId = 'conduct_violations', team = 'security' WHERE categoryId = 'drugs';
UPDATE dbo.Report SET categoryId = 'maintenance_faults', team = 'maintenance' WHERE categoryId IN ('maintenance', 'infrastructure');
UPDATE dbo.Report SET categoryId = 'admin_complaints', team = 'security' WHERE categoryId IN ('public_nuisance', 'environmental', 'other');
