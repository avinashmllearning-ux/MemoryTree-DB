-----------------------------------------------------
-- ?? 1??  Create Database
-----------------------------------------------------
CREATE DATABASE MemoryTreeDB;
GO

USE MemoryTreeDB;
GO

-----------------------------------------------------
-- ?? 2??  Create Schema
-----------------------------------------------------
CREATE SCHEMA mt;
GO

-----------------------------------------------------
-- ?? USERS
-----------------------------------------------------
CREATE TABLE mt.[User] (
    Id UNIQUEIDENTIFIER DEFAULT NEWID() PRIMARY KEY,
    Email NVARCHAR(256) NOT NULL UNIQUE,
    DisplayName NVARCHAR(100) NOT NULL,
    PasswordHash VARBINARY(512) NULL,
    PasswordSalt VARBINARY(256) NULL,
    ProfileImageUrl NVARCHAR(512) NULL,
    IsActive BIT DEFAULT 1,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NULL
);
GO

-----------------------------------------------------
-- ?? OTP CODES
-----------------------------------------------------
CREATE TABLE mt.OtpCode (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserId UNIQUEIDENTIFIER NOT NULL,
    Code NVARCHAR(10) NOT NULL,
    ExpiresAt DATETIME2 NOT NULL,
    ConsumedAt DATETIME2 NULL,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    FOREIGN KEY (UserId) REFERENCES mt.[User](Id)
);
GO

-----------------------------------------------------
-- ?? TREES (My Plants)
-----------------------------------------------------
CREATE TABLE mt.Tree (
    Id UNIQUEIDENTIFIER DEFAULT NEWID() PRIMARY KEY,
    OwnerId UNIQUEIDENTIFIER NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    Description NVARCHAR(1000) NULL,
    CoverImageUrl NVARCHAR(512) NULL,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    UpdatedAt DATETIME2 NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (OwnerId) REFERENCES mt.[User](Id)
);
GO

-----------------------------------------------------
-- ?? TREE SHARES
-----------------------------------------------------
CREATE TABLE mt.TreeShare (
    Id UNIQUEIDENTIFIER DEFAULT NEWID() PRIMARY KEY,
    TreeId UNIQUEIDENTIFIER NOT NULL,
    InvitedEmail NVARCHAR(256) NOT NULL,
    InvitedUserId UNIQUEIDENTIFIER NULL,
    SharedByUserId UNIQUEIDENTIFIER NOT NULL,
    Accepted BIT DEFAULT 0,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    FOREIGN KEY (TreeId) REFERENCES mt.Tree(Id),
    FOREIGN KEY (SharedByUserId) REFERENCES mt.[User](Id)
);
GO

-----------------------------------------------------
-- ?? LEAVES (Memories)
-----------------------------------------------------
CREATE TABLE mt.Leaf (
    Id UNIQUEIDENTIFIER DEFAULT NEWID() PRIMARY KEY,
    TreeId UNIQUEIDENTIFIER NOT NULL,
    Description NVARCHAR(1000) NOT NULL,
    CreatedBy UNIQUEIDENTIFIER NOT NULL,
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (TreeId) REFERENCES mt.Tree(Id),
    FOREIGN KEY (CreatedBy) REFERENCES mt.[User](Id)
);
GO

-----------------------------------------------------
-- ??? LEAF MEDIA (Images / Videos)
-----------------------------------------------------
CREATE TABLE mt.LeafMedia (
    Id UNIQUEIDENTIFIER DEFAULT NEWID() PRIMARY KEY,
    LeafId UNIQUEIDENTIFIER NOT NULL,
    MediaUrl NVARCHAR(512) NOT NULL,
    MediaType NVARCHAR(10) CHECK (MediaType IN ('image','video')),
    CreatedAt DATETIME2 DEFAULT SYSUTCDATETIME(),
    FOREIGN KEY (LeafId) REFERENCES mt.Leaf(Id)
);
GO

-----------------------------------------------------
-- ? Indexes for Performance
-----------------------------------------------------
CREATE INDEX IX_User_Email ON mt.[User](Email);
CREATE INDEX IX_Tree_OwnerId ON mt.Tree(OwnerId);
CREATE INDEX IX_Leaf_TreeId ON mt.Leaf(TreeId);
CREATE INDEX IX_LeafMedia_LeafId ON mt.LeafMedia(LeafId);
CREATE INDEX IX_TreeShare_TreeId ON mt.TreeShare(TreeId);
CREATE INDEX IX_TreeShare_InvitedEmail ON mt.TreeShare(InvitedEmail);
GO

-----------------------------------------------------
-- ? Database ready for use!
-----------------------------------------------------
PRINT '? Database MemoryTreeDB created successfully with schema mt.';
GO
