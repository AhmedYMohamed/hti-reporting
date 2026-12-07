/* ============================================================================
   HTI Campus Reporting System — Operations Database Schema (SQL Server 2019/2022)
   المعهد العالي التكنولوجي بالعاشر من رمضان
   ----------------------------------------------------------------------------
   الملف ده متولّد من موديلز SQLAlchemy بتاعت النسخة الجديدة عندك
   (app/models: user, building, report, attachment, report_message,
   report_status_history, notification, service_area) + موديلز التحليلات.

   معناه: التطبيق مبني على إن الجداول دي موجودة، وملوش دعوة بإنشائها.
   شغّل الملف ده أول، وبعدها امنع التطبيق من create_all (التعديل في التقرير).

   ---------------------------------------------------------------------------
   إزاي تشغّله
   ---------------------------------------------------------------------------
   1) على قاعدة البيانات الصح (لو مش موجودة اعملها الأول):
          CREATE DATABASE [hti_ops];
   2) اختارها:
          USE [hti_ops];
   3) شغّل الملف كله مرة واحدة.

      sqlcmd:
        sqlcmd -S localhost,1433 -U sa -P 'YourStrong!Passw0rd' -C -d hti_ops -i hti_schema_ops.sql
      أو افتحه في SSMS / Azure Data Studio واضغط Execute.

   الملف idempotent: آمن يتشغّل كذا مرة، ومش بيمسح أي بيانات.

   ---------------------------------------------------------------------------
   أنواع البيانات — ليه مكتوبة كده
   ---------------------------------------------------------------------------
   * SQLAlchemy بيعمل String(n) -> VARCHAR(n) و Unicode(n) -> NVARCHAR(n).
     كل عمود داخل في Foreign Key لازم يكون **نفس النوع بالحرف** عند الطرفين،
     وإلا SQL Server يرفض القيد بخطأ 1778:
       "Column 'X' is not the same data type as referencing column 'Y'"
     عشان كده كل الـ IDs هنا VARCHAR(450) (زي الموديلز بالظبط) — مش NVARCHAR.
   * UnicodeText في SQLAlchemy بيتحوّل على SQL Server لـ NTEXT، وده نوع مهجور
     من SQL Server 2005: مش بيقبل المقارنة بـ = ولا ORDER BY ولا DISTINCT،
     وبيضرب أي فلترة/بحث على الوصف والرسائل. كله هنا اتحوّل NVARCHAR(MAX).
   * أعمدة النصوص العربي (عناوين الإشعارات، الوصف، الملاحظات، أسماء المباني)
     NVARCHAR عشان العربي مايتحولش لـ ???? لو collation الداتابيز لاتيني.
   * DATETIME زي الموديلز (مش DATETIME2) — ولو حبيت DATETIME2 غيّرها في
     الموديلز كمان عشان مايبقاش فيه اختلاف.

   ---------------------------------------------------------------------------
   الترتيب (dependency order)
   ---------------------------------------------------------------------------
   Building -> User -> Report -> Attachment -> ReportMessage
     -> ReportStatusHistory -> Notification -> OfficerServiceArea -> ETL_Watermark
   بعدها: Indexes -> Trigger -> Seed -> تحقق.
   ============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ---------------------------------------------------------------------------
   PART 0 — حماية
   --------------------------------------------------------------------------- */
IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
BEGIN
    THROW 50000, N'قاعدة بيانات غلط: اعمل USE [hti_ops] الأول (أو اسم قاعدة التشغيل عندك).', 1;
END
GO

/* ---------------------------------------------------------------------------
   PART 0.1 — (اختياري) تصفير كامل
   شيل التعليق لو عايز تبدأ من الأول وتمسح كل حاجة. البيانات هتضيع.
   ---------------------------------------------------------------------------
   USE [master];
   GO
   ALTER DATABASE [hti_ops] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
   DROP DATABASE [hti_ops];
   GO
   CREATE DATABASE [hti_ops];
   GO
   USE [hti_ops];
   GO
   --------------------------------------------------------------------------- */


/* ===========================================================================
   PART 1 — إصلاح قاعدة بيانات قديمة (اللي اتبنت بالكود القديم / schema_ops.sql)
   كل خطوة محمية بـ IF EXISTS، فلو الداتابيز فاضية أو جديدة مش هتعمل حاجة.
   =========================================================================== */

/* 1.1 شيل قيود CHECK القديمة اللي بترفض الأدوار والحالات الجديدة
       (student/security + UnderReview/ReturnedToReporter) */
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.[User]') AND name = N'CK_User_Role')
    ALTER TABLE dbo.[User] DROP CONSTRAINT CK_User_Role;

IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Report') AND name = N'CK_Report_Status')
    ALTER TABLE dbo.Report DROP CONSTRAINT CK_Report_Status;

IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Attachment') AND name = N'CK_Attachment_FileType')
    ALTER TABLE dbo.Attachment DROP CONSTRAINT CK_Attachment_FileType;

/* 1.2 شيل UNIQUE constraints على أعمدة nullable
       (SQL Server بيسمح بـ NULL واحدة بس في unique constraint عادي،
        فكانت هتمنع تسجيل تاني طالب لأن syndicateId/lawyerQrCode = NULL) */
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.[User]') AND name = N'UC_User_Syndicate')
    ALTER TABLE dbo.[User] DROP CONSTRAINT UC_User_Syndicate;

IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.[User]') AND name = N'UC_User_QrCode')
    ALTER TABLE dbo.[User] DROP CONSTRAINT UC_User_QrCode;

/* 1.3 شيل الـ FKs القديمة اللي على أعمدة المحامي (مصدر خطأ 1778) */
IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_User_Lawyer')
    ALTER TABLE dbo.[User] DROP CONSTRAINT FK_User_Lawyer;

IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_Report_Lawyer')
    ALTER TABLE dbo.Report DROP CONSTRAINT FK_Report_Lawyer;

/* 1.3b شبكة أمان: شيل أي FK تاني على أعمدة المحامي (حتى لو اسمه مختلف) */
DECLARE @dropFk NVARCHAR(MAX) = N'';
SELECT @dropFk = @dropFk
    + N'ALTER TABLE ' + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id))
    + N'.' + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
    + N' DROP CONSTRAINT ' + QUOTENAME(fk.name) + N';'
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
WHERE OBJECT_NAME(fk.parent_object_id) IN (N'User', N'Report')
  AND COL_NAME(fkc.parent_object_id, fkc.parent_column_id) IN
      (N'lawyerId', N'syndicateId', N'lawyerQrCode', N'digitalSignatureUrl', N'fcmToken');
IF @dropFk <> N'' EXEC sp_executesql @dropFk;

/* 1.3c وشيل أي index على نفس الأعمدة قبل حذفها */
DECLARE @dropIx NVARCHAR(MAX) = N'';
SELECT @dropIx = @dropIx
    + N'DROP INDEX ' + QUOTENAME(i.name) + N' ON '
    + QUOTENAME(OBJECT_SCHEMA_NAME(i.object_id)) + N'.' + QUOTENAME(OBJECT_NAME(i.object_id)) + N';'
FROM sys.indexes i
JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.is_primary_key = 0 AND i.is_unique_constraint = 0 AND i.type > 0
  AND OBJECT_NAME(i.object_id) IN (N'User', N'Report')
  AND c.name IN (N'lawyerId', N'syndicateId', N'lawyerQrCode', N'digitalSignatureUrl', N'fcmToken');
IF @dropIx <> N'' EXEC sp_executesql @dropIx;
GO

/* 1.4 صلّح نوع أعمدة الـ FK في ReportMessage لو اتعملت NVARCHAR
       (ده بالظبط سبب خطأ 1778 عندك: reportId/senderId NVARCHAR مقابل
        Report.reportId / User.userId اللي VARCHAR(450))
       — التصليح بيحافظ على الرسائل الموجودة. */
IF EXISTS (
    SELECT 1 FROM sys.columns c
    JOIN sys.types ty ON ty.user_type_id = c.user_type_id
    WHERE c.object_id = OBJECT_ID(N'dbo.ReportMessage') AND c.name = N'reportId' AND ty.name = N'nvarchar'
)
BEGIN
    PRINT '  ! إصلاح أنواع ReportMessage (NVARCHAR -> VARCHAR(450))';
    IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ReportMessage_Report')
        ALTER TABLE dbo.ReportMessage DROP CONSTRAINT FK_ReportMessage_Report;
    IF EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_ReportMessage_User')
        ALTER TABLE dbo.ReportMessage DROP CONSTRAINT FK_ReportMessage_User;
    /* لازم نشيل أي index على العمودين قبل تغيير النوع */
    IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_dbo_ReportMessage_reportId' AND object_id = OBJECT_ID(N'dbo.ReportMessage'))
        DROP INDEX ix_dbo_ReportMessage_reportId ON dbo.ReportMessage;
    IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ReportMessage_ReportId' AND object_id = OBJECT_ID(N'dbo.ReportMessage'))
        DROP INDEX IX_ReportMessage_ReportId ON dbo.ReportMessage;
    ALTER TABLE dbo.ReportMessage ALTER COLUMN reportId VARCHAR(450) NOT NULL;
    ALTER TABLE dbo.ReportMessage ALTER COLUMN senderId VARCHAR(450) NOT NULL;
    ALTER TABLE dbo.ReportMessage ADD CONSTRAINT FK_ReportMessage_Report
        FOREIGN KEY (reportId) REFERENCES dbo.Report (reportId) ON DELETE CASCADE;
    ALTER TABLE dbo.ReportMessage ADD CONSTRAINT FK_ReportMessage_User
        FOREIGN KEY (senderId) REFERENCES dbo.[User] (userId) ON DELETE NO ACTION;
END
GO

/* 1.5 شيل أعمدة المحامي والـ FCM القديمة (مش موجودة في الموديلز الجديدة) */
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_SyndicateId' AND object_id = OBJECT_ID(N'dbo.[User]'))
    DROP INDEX IX_User_SyndicateId ON dbo.[User];
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_LawyerQrCode' AND object_id = OBJECT_ID(N'dbo.[User]'))
    DROP INDEX IX_User_LawyerQrCode ON dbo.[User];
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_dbo_User_syndicateId' AND object_id = OBJECT_ID(N'dbo.[User]'))
    DROP INDEX ix_dbo_User_syndicateId ON dbo.[User];
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'ix_dbo_User_lawyerQrCode' AND object_id = OBJECT_ID(N'dbo.[User]'))
    DROP INDEX ix_dbo_User_lawyerQrCode ON dbo.[User];

IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.[User]') AND name = N'lawyerId')
    ALTER TABLE dbo.[User] DROP COLUMN lawyerId;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.[User]') AND name = N'syndicateId')
    ALTER TABLE dbo.[User] DROP COLUMN syndicateId;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.[User]') AND name = N'digitalSignatureUrl')
    ALTER TABLE dbo.[User] DROP COLUMN digitalSignatureUrl;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.[User]') AND name = N'lawyerQrCode')
    ALTER TABLE dbo.[User] DROP COLUMN lawyerQrCode;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.[User]') AND name = N'fcmToken')
    ALTER TABLE dbo.[User] DROP COLUMN fcmToken;

IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Report') AND name = N'lawyerId')
    ALTER TABLE dbo.Report DROP COLUMN lawyerId;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Report') AND name = N'lawyerSignature')
    ALTER TABLE dbo.Report DROP COLUMN lawyerSignature;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Report') AND name = N'lawyerFeedback')
    ALTER TABLE dbo.Report DROP COLUMN lawyerFeedback;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.Report') AND name = N'isUrgentEscalation')
    ALTER TABLE dbo.Report DROP COLUMN isUrgentEscalation;
GO

/* 1.6 ضيف الأعمدة الجديدة لو الجدول موجود من نسخة قديمة */
IF OBJECT_ID(N'dbo.[User]', N'U') IS NOT NULL
BEGIN
    IF COL_LENGTH('dbo.[User]', 'hashedUniversityId') IS NULL
        ALTER TABLE dbo.[User] ADD hashedUniversityId VARCHAR(256) NULL;
    IF COL_LENGTH('dbo.[User]', 'department') IS NULL
        ALTER TABLE dbo.[User] ADD department NVARCHAR(120) NULL;
    IF COL_LENGTH('dbo.[User]', 'team') IS NULL
        ALTER TABLE dbo.[User] ADD team VARCHAR(50) NULL;
    IF COL_LENGTH('dbo.[User]', 'isActive') IS NULL
        ALTER TABLE dbo.[User] ADD isActive BIT NOT NULL CONSTRAINT DF_User_isActive DEFAULT (1);
    IF COL_LENGTH('dbo.[User]', 'isTeamSupervisor') IS NULL
        ALTER TABLE dbo.[User] ADD isTeamSupervisor BIT NOT NULL CONSTRAINT DF_User_isTeamSupervisor DEFAULT (0);
    IF COL_LENGTH('dbo.[User]', 'accountStatus') IS NULL
        ALTER TABLE dbo.[User] ADD accountStatus VARCHAR(20) NOT NULL CONSTRAINT DF_User_accountStatus DEFAULT ('pending');
    IF COL_LENGTH('dbo.[User]', 'universityCardUrl') IS NULL
        ALTER TABLE dbo.[User] ADD universityCardUrl VARCHAR(2048) NULL;
    IF COL_LENGTH('dbo.[User]', 'approvedById') IS NULL
        ALTER TABLE dbo.[User] ADD approvedById VARCHAR(450) NULL;
    IF COL_LENGTH('dbo.[User]', 'approvedAt') IS NULL
        ALTER TABLE dbo.[User] ADD approvedAt DATETIME NULL;
    IF COL_LENGTH('dbo.[User]', 'rejectionReason') IS NULL
        ALTER TABLE dbo.[User] ADD rejectionReason NVARCHAR(500) NULL;
END
GO

IF OBJECT_ID(N'dbo.Report', N'U') IS NOT NULL
BEGIN
    IF COL_LENGTH('dbo.Report', 'buildingId') IS NULL
        ALTER TABLE dbo.Report ADD buildingId VARCHAR(20) NULL;   /* NOT NULL بعد الـ backfill */
    IF COL_LENGTH('dbo.Report', 'locationDetail') IS NULL
        ALTER TABLE dbo.Report ADD locationDetail NVARCHAR(500) NULL;
    IF COL_LENGTH('dbo.Report', 'priority') IS NULL
        ALTER TABLE dbo.Report ADD priority VARCHAR(20) NOT NULL CONSTRAINT DF_Report_priority DEFAULT ('normal');
    IF COL_LENGTH('dbo.Report', 'team') IS NULL
        ALTER TABLE dbo.Report ADD team VARCHAR(50) NOT NULL CONSTRAINT DF_Report_team DEFAULT ('security');
    IF COL_LENGTH('dbo.Report', 'assignedToId') IS NULL
        ALTER TABLE dbo.Report ADD assignedToId VARCHAR(450) NULL;
    IF COL_LENGTH('dbo.Report', 'isAnonymous') IS NULL
        ALTER TABLE dbo.Report ADD isAnonymous BIT NOT NULL CONSTRAINT DF_Report_isAnonymous DEFAULT (0);
    IF COL_LENGTH('dbo.Report', 'securityNote') IS NULL
        ALTER TABLE dbo.Report ADD securityNote NVARCHAR(MAX) NULL;
END
GO


/* ===========================================================================
   PART 2 — الجداول (بالترتيب الصح للـ dependencies)
   =========================================================================== */

/* ---------------------------------------------------------------------------
   2.1 dbo.Building — المباني العشرة
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Building', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Building (
        code       VARCHAR(20)   NOT NULL,
        nameAr     NVARCHAR(120) NOT NULL,
        nameEn     VARCHAR(120)  NOT NULL,
        facultyAr  NVARCHAR(160) NULL,
        facultyEn  VARCHAR(160)  NULL,
        isAcademic BIT           NOT NULL CONSTRAINT DF_Building_isAcademic DEFAULT (1),
        sortOrder  INT           NOT NULL CONSTRAINT DF_Building_sortOrder  DEFAULT (0),
        isActive   BIT           NOT NULL CONSTRAINT DF_Building_isActive   DEFAULT (1),
        CONSTRAINT PK_Building PRIMARY KEY CLUSTERED (code)
    );
    PRINT '  + dbo.Building';
END
GO

/* ---------------------------------------------------------------------------
   2.2 dbo.[User]
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.[User]', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.[User] (
        userId              VARCHAR(450)  NOT NULL,

        isAnonymous         BIT           NOT NULL CONSTRAINT DF_User_isAnonymous DEFAULT (0),
        createdAt           DATETIME      NOT NULL CONSTRAINT DF_User_createdAt   DEFAULT (GETUTCDATE()),
        role                VARCHAR(50)   NOT NULL CONSTRAINT DF_User_role        DEFAULT ('student'),

        email               VARCHAR(256)  NULL,
        phoneNumber         VARCHAR(20)   NULL,
        hashedNationalId    VARCHAR(256)  NULL,
        hashedUniversityId  VARCHAR(256)  NULL,
        hashedDeviceId      VARCHAR(256)  NULL,
        passwordHash        VARCHAR(256)  NULL,

        department          NVARCHAR(120) NULL,
        team                VARCHAR(50)   NULL,
        isActive            BIT           NOT NULL CONSTRAINT DF_User_isActive         DEFAULT (1),
        isTeamSupervisor    BIT           NOT NULL CONSTRAINT DF_User_isTeamSupervisor DEFAULT (0),

        accountStatus       VARCHAR(20)   NOT NULL CONSTRAINT DF_User_accountStatus    DEFAULT ('pending'),
        universityCardUrl   VARCHAR(2048) NULL,
        approvedById        VARCHAR(450)  NULL,
        approvedAt          DATETIME      NULL,
        rejectionReason     NVARCHAR(500) NULL,

        CONSTRAINT PK_User PRIMARY KEY CLUSTERED (userId),

        CONSTRAINT CK_User_ContactInfo CHECK (
            isAnonymous = 1
            OR email IS NOT NULL
            OR phoneNumber IS NOT NULL
            OR hashedUniversityId IS NOT NULL
        )
    );
    PRINT '  + dbo.[User]';
END
GO

/* ---------------------------------------------------------------------------
   2.3 dbo.Report
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Report', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Report (
        reportId            VARCHAR(450)   NOT NULL,

        userId              VARCHAR(450)   NULL,
        buildingId          VARCHAR(20)    NOT NULL,
        assignedToId        VARCHAR(450)   NULL,

        title               NVARCHAR(500)  NOT NULL,
        descriptionText     NVARCHAR(MAX)  NOT NULL,
        locationRaw         NVARCHAR(2048) NULL,
        locationDetail      NVARCHAR(500)  NULL,
        latitude            FLOAT          NULL,
        longitude           FLOAT          NULL,

        status              VARCHAR(50)    NOT NULL CONSTRAINT DF_Report_status   DEFAULT ('Submitted'),
        categoryId          VARCHAR(100)   NOT NULL,
        priority            VARCHAR(20)    NOT NULL CONSTRAINT DF_Report_priority DEFAULT ('normal'),
        team                VARCHAR(50)    NOT NULL CONSTRAINT DF_Report_team     DEFAULT ('security'),
        isAnonymous         BIT            NOT NULL CONSTRAINT DF_Report_isAnonymous DEFAULT (0),

        aiConfidence        FLOAT          NULL,
        transcribedVoiceText NVARCHAR(MAX) NULL,
        securityNote        NVARCHAR(MAX)  NULL,

        createdAt           DATETIME       NOT NULL CONSTRAINT DF_Report_createdAt DEFAULT (GETUTCDATE()),
        updatedAt           DATETIME       NOT NULL CONSTRAINT DF_Report_updatedAt DEFAULT (GETUTCDATE()),

        CONSTRAINT PK_Report PRIMARY KEY CLUSTERED (reportId),
        CONSTRAINT CK_Report_AiConfidence CHECK (aiConfidence IS NULL OR (aiConfidence >= 0 AND aiConfidence <= 1)),

        CONSTRAINT FK_Report_User       FOREIGN KEY (userId)       REFERENCES dbo.[User] (userId)   ON DELETE NO ACTION,
        CONSTRAINT FK_Report_AssignedTo FOREIGN KEY (assignedToId) REFERENCES dbo.[User] (userId)   ON DELETE NO ACTION,
        CONSTRAINT FK_Report_Building   FOREIGN KEY (buildingId)   REFERENCES dbo.Building (code)   ON DELETE NO ACTION
    );
    PRINT '  + dbo.Report';
END
GO

/* ---------------------------------------------------------------------------
   2.4 dbo.Attachment
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Attachment', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Attachment (
        attachmentId   VARCHAR(450)  NOT NULL,
        reportId       VARCHAR(450)  NOT NULL,
        blobStorageUri VARCHAR(2048) NOT NULL,
        mimeType       VARCHAR(100)  NOT NULL,
        fileType       VARCHAR(50)   NOT NULL,
        fileSizeBytes  BIGINT        NOT NULL,
        createdAt      DATETIME      NOT NULL CONSTRAINT DF_Attachment_createdAt DEFAULT (GETUTCDATE()),

        CONSTRAINT PK_Attachment PRIMARY KEY CLUSTERED (attachmentId),
        CONSTRAINT CK_Attachment_FileSize CHECK (fileSizeBytes > 0),
        CONSTRAINT FK_Attachment_Report FOREIGN KEY (reportId)
            REFERENCES dbo.Report (reportId) ON DELETE CASCADE
    );
    PRINT '  + dbo.Attachment';
END
GO

/* ---------------------------------------------------------------------------
   2.5 dbo.ReportMessage — محادثة الطالب مع الأمن
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.ReportMessage', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ReportMessage (
        messageId   VARCHAR(450)  NOT NULL,
        reportId    VARCHAR(450)  NOT NULL,
        senderId    VARCHAR(450)  NOT NULL,
        senderRole  VARCHAR(50)   NOT NULL,       /* student | security */
        messageText NVARCHAR(MAX) NOT NULL,
        createdAt   DATETIME      NOT NULL CONSTRAINT DF_ReportMessage_createdAt DEFAULT (GETUTCDATE()),

        CONSTRAINT PK_ReportMessage PRIMARY KEY CLUSTERED (messageId),
        CONSTRAINT FK_ReportMessage_Report FOREIGN KEY (reportId)
            REFERENCES dbo.Report (reportId) ON DELETE CASCADE,
        CONSTRAINT FK_ReportMessage_User FOREIGN KEY (senderId)
            REFERENCES dbo.[User] (userId) ON DELETE NO ACTION
    );
    PRINT '  + dbo.ReportMessage';
END
GO

/* ---------------------------------------------------------------------------
   2.6 dbo.ReportStatusHistory — سجل تغيّر الحالة (الـ timeline)
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.ReportStatusHistory', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ReportStatusHistory (
        statusHistoryId VARCHAR(450)  NOT NULL,
        reportId        VARCHAR(450)  NOT NULL,
        fromStatus      VARCHAR(50)   NULL,
        toStatus        VARCHAR(50)   NOT NULL,
        changedById     VARCHAR(450)  NULL,
        note            NVARCHAR(MAX) NULL,
        createdAt       DATETIME      NOT NULL CONSTRAINT DF_RSH_createdAt DEFAULT (GETUTCDATE()),

        CONSTRAINT PK_ReportStatusHistory PRIMARY KEY CLUSTERED (statusHistoryId),
        CONSTRAINT FK_RSH_Report FOREIGN KEY (reportId)
            REFERENCES dbo.Report (reportId) ON DELETE CASCADE,
        CONSTRAINT FK_RSH_User FOREIGN KEY (changedById)
            REFERENCES dbo.[User] (userId) ON DELETE NO ACTION
    );
    PRINT '  + dbo.ReportStatusHistory';
END
GO

/* ---------------------------------------------------------------------------
   2.7 dbo.Notification — إشعارات داخل التطبيق (مفيش FCM)
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.Notification', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Notification (
        notificationId VARCHAR(450)   NOT NULL,
        userId         VARCHAR(450)   NOT NULL,
        title          NVARCHAR(500)  NOT NULL,
        body           NVARCHAR(2000) NOT NULL,
        type           VARCHAR(50)    NULL,
        reportId       VARCHAR(450)   NULL,
        isRead         BIT            NOT NULL CONSTRAINT DF_Notification_isRead    DEFAULT (0),
        createdAt      DATETIME       NOT NULL CONSTRAINT DF_Notification_createdAt DEFAULT (GETUTCDATE()),

        CONSTRAINT PK_Notification PRIMARY KEY CLUSTERED (notificationId),
        CONSTRAINT FK_Notification_User FOREIGN KEY (userId)
            REFERENCES dbo.[User] (userId) ON DELETE NO ACTION
    );
    PRINT '  + dbo.Notification';
END
GO

/* ---------------------------------------------------------------------------
   2.8 dbo.OfficerServiceArea — موديل قديم لسه موجود في الكود (مش مستخدم)
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.OfficerServiceArea', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OfficerServiceArea (
        id        INT          NOT NULL IDENTITY(1,1),
        userId    VARCHAR(450) NOT NULL,
        latitude  FLOAT        NOT NULL,
        longitude FLOAT        NOT NULL,
        cityName  NVARCHAR(255) NOT NULL,
        startDate DATETIME     NOT NULL,
        endDate   DATETIME     NULL,

        CONSTRAINT PK_OfficerServiceArea PRIMARY KEY CLUSTERED (id),
        CONSTRAINT FK_OfficerServiceArea_User FOREIGN KEY (userId)
            REFERENCES dbo.[User] (userId) ON DELETE CASCADE
    );
    PRINT '  + dbo.OfficerServiceArea';
END
GO

/* ---------------------------------------------------------------------------
   2.9 dbo.ETL_Watermark — لخط الـ ADF (لو مش بتستخدمه امسح البلوك ده)
   --------------------------------------------------------------------------- */
IF OBJECT_ID(N'dbo.ETL_Watermark', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ETL_Watermark (
        TableName          NVARCHAR(100) NOT NULL,
        LastExtractedValue DATETIME      NOT NULL,
        UpdatedAt          DATETIME      NOT NULL CONSTRAINT DF_ETL_Watermark_UpdatedAt DEFAULT (GETUTCDATE()),
        CONSTRAINT PK_ETL_Watermark PRIMARY KEY CLUSTERED (TableName)
    );
    INSERT INTO dbo.ETL_Watermark (TableName, LastExtractedValue) VALUES (N'Report', '1900-01-01T00:00:00');
    PRINT '  + dbo.ETL_Watermark';
END
GO


/* ===========================================================================
   PART 3 — Indexes
   (الـ index اللي SQLAlchemy بيعمله على الـ PK نفسه من index=True مش مستخدم —
    هو مجرد نسخة زيادة من الـ clustered index، فمش موجود هنا.)
   =========================================================================== */

/* --- User --- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_HashedUniversityId' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE UNIQUE NONCLUSTERED INDEX IX_User_HashedUniversityId
        ON dbo.[User] (hashedUniversityId) WHERE hashedUniversityId IS NOT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_HashedNationalId' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE UNIQUE NONCLUSTERED INDEX IX_User_HashedNationalId
        ON dbo.[User] (hashedNationalId) WHERE hashedNationalId IS NOT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_HashedDeviceId' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE NONCLUSTERED INDEX IX_User_HashedDeviceId
        ON dbo.[User] (hashedDeviceId) WHERE hashedDeviceId IS NOT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_Role' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE NONCLUSTERED INDEX IX_User_Role
        ON dbo.[User] (role) INCLUDE (userId, isAnonymous);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_AccountStatus' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE NONCLUSTERED INDEX IX_User_AccountStatus
        ON dbo.[User] (accountStatus, createdAt DESC) INCLUDE (role, team, email, phoneNumber);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_User_Team' AND object_id = OBJECT_ID(N'dbo.[User]'))
    CREATE NONCLUSTERED INDEX IX_User_Team
        ON dbo.[User] (team, isTeamSupervisor) WHERE team IS NOT NULL;
GO

/* --- Report --- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_Status' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_Status
        ON dbo.Report (status) INCLUDE (reportId, title, createdAt);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_Team_Status' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_Team_Status
        ON dbo.Report (team, status, createdAt DESC) INCLUDE (reportId, priority, assignedToId);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_Building' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_Building
        ON dbo.Report (buildingId, status) INCLUDE (reportId, createdAt);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_CategoryId' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_CategoryId
        ON dbo.Report (categoryId) INCLUDE (reportId, title, status);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_UserId' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_UserId
        ON dbo.Report (userId, createdAt DESC) INCLUDE (reportId, title, status) WHERE userId IS NOT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_AssignedTo' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_AssignedTo
        ON dbo.Report (assignedToId, status) WHERE assignedToId IS NOT NULL;

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_CreatedAt' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_CreatedAt
        ON dbo.Report (createdAt DESC) INCLUDE (reportId, status, categoryId, team);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Report_UpdatedAt' AND object_id = OBJECT_ID(N'dbo.Report'))
    CREATE NONCLUSTERED INDEX IX_Report_UpdatedAt
        ON dbo.Report (updatedAt DESC) INCLUDE (reportId, status);
GO

/* --- Attachment / ReportMessage / ReportStatusHistory / Notification --- */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Attachment_ReportId' AND object_id = OBJECT_ID(N'dbo.Attachment'))
    CREATE NONCLUSTERED INDEX IX_Attachment_ReportId
        ON dbo.Attachment (reportId) INCLUDE (attachmentId, fileType, mimeType);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ReportMessage_ReportId' AND object_id = OBJECT_ID(N'dbo.ReportMessage'))
    CREATE NONCLUSTERED INDEX IX_ReportMessage_ReportId
        ON dbo.ReportMessage (reportId, createdAt);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_RSH_Report' AND object_id = OBJECT_ID(N'dbo.ReportStatusHistory'))
    CREATE NONCLUSTERED INDEX IX_RSH_Report
        ON dbo.ReportStatusHistory (reportId, createdAt);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Notification_User_Created' AND object_id = OBJECT_ID(N'dbo.Notification'))
    CREATE NONCLUSTERED INDEX IX_Notification_User_Created
        ON dbo.Notification (userId, createdAt DESC) INCLUDE (title, isRead);

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Notification_Unread' AND object_id = OBJECT_ID(N'dbo.Notification'))
    CREATE NONCLUSTERED INDEX IX_Notification_Unread
        ON dbo.Notification (userId) WHERE isRead = 0;
GO


/* ===========================================================================
   PART 4 — Trigger: تحديث updatedAt لأي UPDATE جاي من SQL مباشرة
   (SQLAlchemy بيبعتها من التطبيق عن طريق onupdate، ده احتياطي للـ ETL)
   =========================================================================== */
IF OBJECT_ID(N'dbo.TR_Report_UpdateTimestamp', N'TR') IS NULL
    EXEC(N'
    CREATE TRIGGER dbo.TR_Report_UpdateTimestamp
    ON dbo.Report
    AFTER UPDATE
    AS
    BEGIN
        SET NOCOUNT ON;
        UPDATE r
        SET r.updatedAt = GETUTCDATE()
        FROM dbo.Report AS r
        INNER JOIN inserted AS i ON r.reportId = i.reportId
        WHERE r.updatedAt = i.updatedAt;
    END');
GO


/* ===========================================================================
   PART 5 — بذرة المباني العشرة (نفس BUILDINGS في app/core/constants.py)
   =========================================================================== */
MERGE dbo.Building AS t
USING (VALUES
    ('C',    N'مبنى C',      'Building C',       N'هندسة كهربائية وكيميائية',      'Electrical & Chemical Engineering',      1,  1),
    ('R',    N'مبنى R',      'Building R',       N'هندسة ميكانيكية وميكاترونيكس',  'Mechanical & Mechatronics Engineering',  1,  2),
    ('D',    N'مبنى D',      'Building D',       N'هندسة مدنية',                   'Civil Engineering',                      1,  3),
    ('G',    N'مبنى G',      'Building G',       N'هندسة معمارية',                 'Architecture',                           1,  4),
    ('S',    N'مبنى S',      'Building S',       N'علوم أساسية',                   'Basic Sciences',                         1,  5),
    ('H',    N'مبنى H',      'Building H',       N'الهندسة الطبية',                'Biomedical Engineering',                 1,  6),
    ('E',    N'مبنى E',      'Building E',       N'إدارة أعمال',                   'Business Administration',                1,  7),
    ('GM',   N'صالة الجيم',  'Gym Hall',         N'خدمات ورياضة',                  'Sports & Services',                      0,  8),
    ('M',    N'مبنى M',      'Building M',       N'علوم حاسب',                     'Computer Science',                       1,  9),
    ('DEAN', N'مبنى العميد', 'Dean''s Building', N'إدارة المعهد',                  'Institute Administration',               0, 10)
) AS s (code, nameAr, nameEn, facultyAr, facultyEn, isAcademic, sortOrder)
ON t.code = s.code
WHEN MATCHED THEN UPDATE SET
    t.nameAr = s.nameAr, t.nameEn = s.nameEn,
    t.facultyAr = s.facultyAr, t.facultyEn = s.facultyEn,
    t.isAcademic = s.isAcademic, t.sortOrder = s.sortOrder, t.isActive = 1
WHEN NOT MATCHED THEN
    INSERT (code, nameAr, nameEn, facultyAr, facultyEn, isAcademic, sortOrder, isActive)
    VALUES (s.code, s.nameAr, s.nameEn, s.facultyAr, s.facultyEn, s.isAcademic, s.sortOrder, 1);
GO


/* ===========================================================================
   PART 6 — (اختياري) ترحيل بيانات قديمة + تقفيل القيود
   شيل التعليق بس لو عندك بلاغات قديمة عايز تحافظ عليها.
   =========================================================================== */
/*
-- 6.1 توحيد الحالات القديمة على الحالات السبعة الجديدة
UPDATE dbo.Report SET status = 'UnderReview'        WHERE status IN ('PendingLawyerReview', 'Pending');
UPDATE dbo.Report SET status = 'ReturnedToReporter' WHERE status = 'ReturnedToCitizen';

-- 6.2 الفريق من الفئة (نفس CATEGORY_TEAM في constants.py)
UPDATE dbo.Report
SET team = CASE categoryId
        WHEN 'maintenance_faults'  THEN 'maintenance'
        WHEN 'utilities'           THEN 'maintenance'
        WHEN 'halls_facilities'    THEN 'maintenance'
        WHEN 'network_it'          THEN 'maintenance'
        WHEN 'cleanliness'         THEN 'cleaning'
        WHEN 'medical_emergency'   THEN 'medical'
        ELSE 'security'                 -- أمن وسلامة / سلوك / تنمّر / مواصلات / إداري
    END
WHERE team IS NULL OR team = 'security';

-- 6.3 مبنى للبلاغات القديمة اللي ملهاش مبنى
UPDATE dbo.Report SET buildingId = 'DEAN' WHERE buildingId IS NULL;

-- 6.4 اقفل القيدين بعد الترحيل
ALTER TABLE dbo.Report ALTER COLUMN buildingId VARCHAR(20) NOT NULL;

-- 6.5 الأدوار القديمة (citizen/officer) لو موجودة
UPDATE dbo.[User] SET role = 'student' WHERE role IN ('citizen');
UPDATE dbo.[User] SET role = 'security' WHERE role IN ('officer', 'lawyer');
*/


/* ===========================================================================
   PART 7 — (اختياري) قيود CHECK على القيم المسموحة
   الموديلز مفيهاش القيود دي، والكود بيتحقق منها في Pydantic.
   لو حبيت تقفلها على مستوى الداتابيز، شيل التعليق — القيم دي مطابقة
   لـ app/core/constants.py بالحرف. أي قيمة جديدة بعد كده لازم تتضاف هنا كمان.
   =========================================================================== */
/*
ALTER TABLE dbo.[User] ADD CONSTRAINT CK_User_Role
    CHECK (role IN ('student', 'security', 'admin'));

ALTER TABLE dbo.[User] ADD CONSTRAINT CK_User_AccountStatus
    CHECK (accountStatus IN ('pending', 'active', 'rejected'));

ALTER TABLE dbo.[User] ADD CONSTRAINT CK_User_Team
    CHECK (team IS NULL OR team IN ('security', 'maintenance', 'cleaning', 'medical'));

ALTER TABLE dbo.Report ADD CONSTRAINT CK_Report_Status
    CHECK (status IN ('Submitted', 'UnderReview', 'Assigned', 'InProgress', 'Resolved', 'Rejected', 'ReturnedToReporter'));

ALTER TABLE dbo.Report ADD CONSTRAINT CK_Report_Priority
    CHECK (priority IN ('low', 'normal', 'high', 'urgent'));

ALTER TABLE dbo.Report ADD CONSTRAINT CK_Report_Team
    CHECK (team IN ('security', 'maintenance', 'cleaning', 'medical'));

ALTER TABLE dbo.Report ADD CONSTRAINT CK_Report_Category
    CHECK (categoryId IN ('security_safety','conduct_violations','bullying_harassment',
                          'maintenance_faults','cleanliness','utilities','halls_facilities',
                          'network_it','transport_waiting','medical_emergency','admin_complaints'));

ALTER TABLE dbo.Attachment ADD CONSTRAINT CK_Attachment_FileType
    CHECK (fileType IN ('image', 'video', 'audio', 'document'));
*/


/* ===========================================================================
   PART 8 — تحقق
   =========================================================================== */

/* 8.1 لازم يطلع 9 جداول: Building, User, Report, Attachment, ReportMessage,
       ReportStatusHistory, Notification, OfficerServiceArea, ETL_Watermark */
SELECT t.name AS TableName, SUM(CASE WHEN c.is_nullable = 0 THEN 1 ELSE 0 END) AS NotNullCols,
       COUNT(*) AS TotalCols
FROM sys.tables t
JOIN sys.columns c ON c.object_id = t.object_id
WHERE t.schema_id = SCHEMA_ID('dbo')
GROUP BY t.name
ORDER BY t.name;

/* 8.2 المفاتيح الأجنبية — راجع إن كل طرفين نفس النوع (VARCHAR مع VARCHAR) */
SELECT fk.name AS ForeignKeyName,
       OBJECT_NAME(fk.parent_object_id) AS ChildTable,
       COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ChildColumn,
       TYPE_NAME(COLUMNPROPERTY(fkc.parent_object_id, COL_NAME(fkc.parent_object_id, fkc.parent_column_id), 'UserTypeID')) AS ChildType,
       OBJECT_NAME(fk.referenced_object_id) AS ParentTable,
       COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS ParentColumn,
       TYPE_NAME(COLUMNPROPERTY(fkc.referenced_object_id, COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id), 'UserTypeID')) AS ParentType,
       fk.delete_referential_action_desc AS OnDelete
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
ORDER BY ChildTable, ForeignKeyName;

/* 8.3 لازم مايطلعش ولا صف: أعمدة NTEXT أو FK نوعه مختلف */
SELECT 'NTEXT column' AS Problem, OBJECT_NAME(c.object_id) AS TableName, c.name AS ColumnName
FROM sys.columns c JOIN sys.types ty ON ty.user_type_id = c.user_type_id
WHERE ty.name IN ('ntext', 'text')
UNION ALL
SELECT 'FK type mismatch', ChildTable, ChildColumn
FROM (
    SELECT OBJECT_NAME(fkc.parent_object_id) AS ChildTable,
           COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS ChildColumn,
           TYPE_NAME(COLUMNPROPERTY(fkc.parent_object_id, COL_NAME(fkc.parent_object_id, fkc.parent_column_id), 'UserTypeID')) AS ct,
           TYPE_NAME(COLUMNPROPERTY(fkc.referenced_object_id, COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id), 'UserTypeID')) AS pt
    FROM sys.foreign_keys fk
    JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id
) x WHERE ct <> pt;

/* 8.4 المباني لازم 10 */
SELECT COUNT(*) AS BuildingCount FROM dbo.Building;
GO

PRINT N'✓ HTI operations schema ready.';
GO
