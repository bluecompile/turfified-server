/***************************************************************
 * Turfified - Full Schema (Masters seeded)
 * Run in order: this script is ordered so FKs resolve.
 * PK naming style: Id
 ***************************************************************/

SET NOCOUNT ON;
-- Optional: set the DB context: USE [Turfified_db];

-- ================
-- MASTER TABLES
-- ================

CREATE TABLE MasterUserTypes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserType NVARCHAR(100) NOT NULL UNIQUE,   -- Admin, Owner, Player
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterUserTypeModules (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserTypeId INT NOT NULL,                  -- FK to MasterUserTypes.Id
    UserTypeModule NVARCHAR(150) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_MasterUserTypeModules_MasterUserTypes FOREIGN KEY (UserTypeId)
        REFERENCES MasterUserTypes(Id),
    CONSTRAINT UQ_MasterUserTypeModules_UserType_Module UNIQUE (UserTypeId, UserTypeModule)
);

CREATE TABLE MasterAmenities (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Amenity NVARCHAR(150) NOT NULL UNIQUE,    -- corrected spelling
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterTurfTypes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfType NVARCHAR(100) NOT NULL UNIQUE,   -- Cricket, Tennis, Soccer
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterBookingTypes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    BookingType NVARCHAR(100) NOT NULL UNIQUE,  -- Play, Maintenance
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterPaymentStatuses (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    PaymentStatus NVARCHAR(100) NOT NULL UNIQUE, -- Pending, Paid, Refunded
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterPaymentModes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    PaymentMode NVARCHAR(100) NOT NULL UNIQUE,  -- UPI, Card, NetBanking
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterServiceRequestTypes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserTypeId INT NULL,                       -- FK to MasterUserTypes (optional)
    ServiceRequestType NVARCHAR(150) NOT NULL,
    Description NVARCHAR(400) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_MasterServiceRequestTypes_MasterUserTypes FOREIGN KEY (UserTypeId)
        REFERENCES MasterUserTypes(Id)
);

CREATE TABLE MasterServiceRequestStatuses (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ServiceRequestStatus NVARCHAR(100) NOT NULL UNIQUE, -- Open, Pending, Hold, Closed
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE MasterCommunicationTypes (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    CommunicationType NVARCHAR(100) NOT NULL UNIQUE, -- SMS, Email, WhatsApp, Push
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- optional notification channels table (useful for queues/workers)
CREATE TABLE NotificationChannels (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ChannelName NVARCHAR(100) NOT NULL UNIQUE,  -- 'SMS','WhatsApp','Email','Push'
    Description NVARCHAR(250) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- ================
-- SEED MASTER DATA
-- ================

-- MasterUserTypes
INSERT INTO MasterUserTypes (UserType, IsActive) VALUES
('Admin', 1),
('Owner', 1),
('Player', 1);

-- MasterUserTypeModules (sample modules — adjust as needed)
INSERT INTO MasterUserTypeModules (UserTypeId, UserTypeModule, IsActive) VALUES
((SELECT Id FROM MasterUserTypes WHERE UserType='Admin'), 'UserManagement', 1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Admin'), 'TurfManagement', 1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Owner'), 'TurfManagement', 1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Owner'), 'BookingManagement', 1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Player'), 'Booking', 1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Player'), 'Reviews', 1);

-- MasterAmenities
INSERT INTO MasterAmenities (Amenity, IsActive) VALUES
('Parking',1),
('Changing Room',1),
('Washroom',1),
('Lights',1),
('Drinking Water',1),
('Cafeteria',1);

-- MasterTurfTypes
INSERT INTO MasterTurfTypes (TurfType, IsActive) VALUES
('Cricket',1),
('Tennis',1),
('Soccer',1),
('Basketball',1),
('Multi-sport',1);

-- MasterBookingTypes
INSERT INTO MasterBookingTypes (BookingType, IsActive) VALUES
('Play',1),
('Maintenance',1);

-- MasterPaymentStatuses
INSERT INTO MasterPaymentStatuses (PaymentStatus, IsActive) VALUES
('Pending',1),
('Paid',1),
('Refunded',1),
('Failed',1);

-- MasterPaymentModes
INSERT INTO MasterPaymentModes (PaymentMode, IsActive) VALUES
('UPI',1),
('Card',1),
('NetBanking',1),
('Cash',1);

-- MasterServiceRequestTypes (sample rows)
INSERT INTO MasterServiceRequestTypes (UserTypeId, ServiceRequestType, Description, IsActive) VALUES
((SELECT Id FROM MasterUserTypes WHERE UserType='Owner'),'FacilityRepair','Report issue with turf facilities',1),
((SELECT Id FROM MasterUserTypes WHERE UserType='Owner'),'EquipmentRequest','Request additional equipment',1),
(NULL,'GeneralQuery','General support request',1);

-- MasterServiceRequestStatuses
INSERT INTO MasterServiceRequestStatuses (ServiceRequestStatus, IsActive) VALUES
('Open',1),
('Pending',1),
('Hold',1),
('Closed',1);

-- MasterCommunicationTypes
INSERT INTO MasterCommunicationTypes (CommunicationType, IsActive) VALUES
('SMS',1),
('Email',1),
('WhatsApp',1),
('Push',1);

-- NotificationChannels (mirror communication types for worker usage)
INSERT INTO NotificationChannels (ChannelName, Description) VALUES
('SMS','SMS providers e.g., Twilio, Fast2SMS'),
('Email','Email providers e.g., SendGrid, SES'),
('WhatsApp','WhatsApp Cloud API / providers'),
('Push','FCM / APNs push notifications');

-- ================
-- TRANSACTIONAL TABLES
-- ================

-- UserRoles (transactional) - roles scoped under user types
CREATE TABLE UserRoles (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserTypeId INT NOT NULL,                   -- FK to MasterUserTypes
    UserRole NVARCHAR(150) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_UserRoles_MasterUserTypes FOREIGN KEY (UserTypeId) REFERENCES MasterUserTypes(Id),
    CONSTRAINT UQ_UserRoles_UserType_Role UNIQUE (UserTypeId, UserRole)
);

-- RolePermissions
CREATE TABLE RolePermissions (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserRoleId INT NOT NULL,                   -- FK to UserRoles
    UserTypeModuleId INT NOT NULL,             -- FK to MasterUserTypeModules
    [Read] BIT NOT NULL DEFAULT 0,
    [Create] BIT NOT NULL DEFAULT 0,
    [Update] BIT NOT NULL DEFAULT 0,
    [Delete] BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_RolePermissions_UserRole FOREIGN KEY (UserRoleId) REFERENCES UserRoles(Id),
    CONSTRAINT FK_RolePermissions_UserTypeModule FOREIGN KEY (UserTypeModuleId) REFERENCES MasterUserTypeModules(Id),
    CONSTRAINT UQ_RolePermissions_Role_Module UNIQUE (UserRoleId, UserTypeModuleId)
);

-- Users
CREATE TABLE Users (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserTypeId INT NOT NULL,                   -- FK to MasterUserTypes
    UserRoleId INT NULL,                       -- FK to UserRoles (optional until assigned)
    UserName NVARCHAR(150) NOT NULL,
    PhoneNumber NVARCHAR(30) NULL,
    EmailAddress NVARCHAR(150) NULL,
    HashPassword NVARCHAR(500) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CreatedBy INT NULL,                        -- FK to Users.Id (self-ref) OR system user
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Users_MasterUserTypes FOREIGN KEY (UserTypeId) REFERENCES MasterUserTypes(Id),
    CONSTRAINT FK_Users_UserRoles FOREIGN KEY (UserRoleId) REFERENCES UserRoles(Id),
    CONSTRAINT UQ_Users_Email UNIQUE (EmailAddress)
);

-- TurfifiedAuditLogs (note: you said separate DB; schema included here for convenience)
CREATE TABLE TurfifiedAuditLogs (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NULL,                            -- FK to Users(Id)
    FunctionName NVARCHAR(200) NOT NULL,
    Message NVARCHAR(MAX) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_TurfifiedAuditLogs_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- OwnerDetails
CREATE TABLE OwnerDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE,                 -- one-to-one
    AddressDetails NVARCHAR(500) NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,
    Pincode NVARCHAR(20) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_OwnerDetails_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- PlayerDetails
CREATE TABLE PlayerDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE,
    -- additional player-specific fields can be added here
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_PlayerDetails_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- AdminDetails
CREATE TABLE AdminDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL UNIQUE,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_AdminDetails_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- UserBankDetails
CREATE TABLE UserBankDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,                        -- FK to Users
    BankName NVARCHAR(200) NULL,
    AccountNumber NVARCHAR(100) NULL,
    IFSC_Code NVARCHAR(20) NULL,
    UPIId NVARCHAR(100) NULL,
    Verified BIT NOT NULL DEFAULT 0,
    IsPrimary BIT NOT NULL DEFAULT 0,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_UserBankDetails_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- Turfs
CREATE TABLE Turfs (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfName NVARCHAR(250) NOT NULL,
    OwnerId INT NOT NULL,                       -- FK to Users (owner)
    Description NVARCHAR(MAX) NULL,
    GeoLocation NVARCHAR(200) NULL,             -- e.g., "lat,lng"
    AddressDetails NVARCHAR(500) NULL,
    Area NVARCHAR(100) NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,
    Pincode NVARCHAR(20) NULL,
    TurfTypeId INT NULL,                        -- FK to MasterTurfTypes
    TurfSize NVARCHAR(50) NULL,                 -- free or consider MasterTurfSizes
    HourlyRate DECIMAL(10,2) NULL DEFAULT 0,
    IsCancellable BIT NOT NULL DEFAULT 1,
    CancellableBefore INT NULL,                 -- hours before booking
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Turfs_Owner FOREIGN KEY (OwnerId) REFERENCES Users(Id),
    CONSTRAINT FK_Turfs_TurfType FOREIGN KEY (TurfTypeId) REFERENCES MasterTurfTypes(Id)
);

CREATE INDEX IX_Turfs_OwnerId ON Turfs(OwnerId);

-- TurfAmenities
CREATE TABLE TurfAmenities (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfId INT NOT NULL,
    AmenityId INT NOT NULL,                     -- FK to MasterAmenities
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_TurfAmenities_Turfs FOREIGN KEY (TurfId) REFERENCES Turfs(Id),
    CONSTRAINT FK_TurfAmenities_Amenities FOREIGN KEY (AmenityId) REFERENCES MasterAmenities(Id),
    CONSTRAINT UQ_TurfAmenities_Turf_Amenity UNIQUE (TurfId, AmenityId)
);

-- TurfImages
CREATE TABLE TurfImages (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfId INT NOT NULL,
    ImageUrl NVARCHAR(1000) NOT NULL,
    UploadedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_TurfImages_Turfs FOREIGN KEY (TurfId) REFERENCES Turfs(Id)
);

-- TurfSlots
CREATE TABLE TurfSlots (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfId INT NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    DayOfWeek TINYINT NOT NULL,                 -- 1=Mon .. 7=Sun
    IsAvailable BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_TurfSlots_Turfs FOREIGN KEY (TurfId) REFERENCES Turfs(Id),
    CONSTRAINT UQ_TurfSlots_Turf_Day_Start_End UNIQUE (TurfId, DayOfWeek, StartTime, EndTime)
);

CREATE INDEX IX_TurfSlots_TurfId ON TurfSlots(TurfId);

-- Bookings
CREATE TABLE Bookings (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfId INT NOT NULL,
    UserId INT NOT NULL,                        -- player or booking creator
    SlotId INT NOT NULL,
    BookingTypeId INT NULL,                     -- FK to MasterBookingTypes
    BookingDate DATE NOT NULL,                  -- date of slot
    AmountPaid DECIMAL(10,2) NULL DEFAULT 0,
    PaymentStatusId INT NULL,                   -- FK to MasterPaymentStatuses
    CreatedBy INT NULL,                         -- FK to Users.Id
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Bookings_Turfs FOREIGN KEY (TurfId) REFERENCES Turfs(Id),
    CONSTRAINT FK_Bookings_Users FOREIGN KEY (UserId) REFERENCES Users(Id),
    CONSTRAINT FK_Bookings_Slots FOREIGN KEY (SlotId) REFERENCES TurfSlots(Id),
    CONSTRAINT FK_Bookings_BookingType FOREIGN KEY (BookingTypeId) REFERENCES MasterBookingTypes(Id),
    CONSTRAINT FK_Bookings_PaymentStatus FOREIGN KEY (PaymentStatusId) REFERENCES MasterPaymentStatuses(Id)
);

CREATE INDEX IX_Bookings_UserId ON Bookings(UserId);
CREATE INDEX IX_Bookings_TurfId ON Bookings(TurfId);
CREATE INDEX IX_Bookings_BookingDate ON Bookings(BookingDate);

-- BookingPayments
CREATE TABLE BookingPayments (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    BookingId INT NOT NULL,
    -- PaymentTypeId removed for clarity; use PaymentModeId + Status
    Amount DECIMAL(10,2) NOT NULL,
    PaymentModeId INT NULL,                     -- FK to MasterPaymentModes
    PaymentStatusId INT NULL,                   -- FK to MasterPaymentStatuses
    ProviderTransactionRef NVARCHAR(250) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_BookingPayments_Booking FOREIGN KEY (BookingId) REFERENCES Bookings(Id),
    CONSTRAINT FK_BookingPayments_PaymentMode FOREIGN KEY (PaymentModeId) REFERENCES MasterPaymentModes(Id),
    CONSTRAINT FK_BookingPayments_PaymentStatus FOREIGN KEY (PaymentStatusId) REFERENCES MasterPaymentStatuses(Id)
);

CREATE INDEX IX_BookingPayments_BookingId ON BookingPayments(BookingId);

-- TurfReviews
CREATE TABLE TurfReviews (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    TurfId INT NOT NULL,
    PlayerId INT NOT NULL,                      -- FK to Users (player)
    Rating TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment NVARCHAR(1000) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_TurfReviews_Turfs FOREIGN KEY (TurfId) REFERENCES Turfs(Id),
    CONSTRAINT FK_TurfReviews_Players FOREIGN KEY (PlayerId) REFERENCES Users(Id)
);

CREATE INDEX IX_TurfReviews_TurfId ON TurfReviews(TurfId);

-- ServiceRequests
CREATE TABLE ServiceRequests (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ServiceRequestTypeId INT NULL,               -- FK to MasterServiceRequestTypes
    UserId INT NOT NULL,
    Description NVARCHAR(MAX) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_ServiceRequests_Type FOREIGN KEY (ServiceRequestTypeId) REFERENCES MasterServiceRequestTypes(Id),
    CONSTRAINT FK_ServiceRequests_User FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- ServiceRequestStatus (history)
CREATE TABLE ServiceRequestStatus (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ServiceRequestId INT NOT NULL,
    ServiceRequestStatusId INT NOT NULL,         -- FK to MasterServiceRequestStatuses
    ChangedBy INT NULL,                           -- FK to Users.Id
    Notes NVARCHAR(1000) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_ServiceRequestStatus_Request FOREIGN KEY (ServiceRequestId) REFERENCES ServiceRequests(Id),
    CONSTRAINT FK_ServiceRequestStatus_Status FOREIGN KEY (ServiceRequestStatusId) REFERENCES MasterServiceRequestStatuses(Id),
    CONSTRAINT FK_ServiceRequestStatus_ChangedBy FOREIGN KEY (ChangedBy) REFERENCES Users(Id)
);

-- ServiceRequestComments
CREATE TABLE ServiceRequestComments (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ServiceRequestId INT NOT NULL,
    UserId INT NOT NULL,
    Comments NVARCHAR(MAX) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_ServiceRequestComments_Request FOREIGN KEY (ServiceRequestId) REFERENCES ServiceRequests(Id),
    CONSTRAINT FK_ServiceRequestComments_User FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- CommunicationTemplates
CREATE TABLE CommunicationTemplates (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(250) NOT NULL,
    Message NVARCHAR(MAX) NOT NULL,              -- template body with tokens like {{UserName}}
    CommunicationTypeId INT NOT NULL,             -- FK to MasterCommunicationTypes
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CreatedBy INT NULL,
    CONSTRAINT FK_CommunicationTemplates_CommunicationType FOREIGN KEY (CommunicationTypeId) REFERENCES MasterCommunicationTypes(Id),
    CONSTRAINT FK_CommunicationTemplates_CreatedBy FOREIGN KEY (CreatedBy) REFERENCES Users(Id)
);

-- Otps
CREATE TABLE Otps (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    Recipient NVARCHAR(200) NOT NULL,             -- phone or email
    CommunicationTemplateId INT NULL,             -- optional mapping
    OtpHash NVARCHAR(400) NOT NULL,
    Salt NVARCHAR(200) NULL,
    ExpiresAt DATETIME2 NOT NULL,
    IsUsed BIT NOT NULL DEFAULT 0,
    AttemptCount INT NOT NULL DEFAULT 0,
    MaxAttempts INT NOT NULL DEFAULT 5,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Otps_CommunicationTemplate FOREIGN KEY (CommunicationTemplateId) REFERENCES CommunicationTemplates(Id)
);

CREATE INDEX IX_Otps_Recipient ON Otps(Recipient);

-- CommunicationQueues
CREATE TABLE CommunicationQueues (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    TemplateId INT NOT NULL,                      -- FK to CommunicationTemplates(Id)
    ChannelId INT NOT NULL,                       -- FK to NotificationChannels(Id)
    Recipient NVARCHAR(300) NOT NULL,             -- recipient contact (phone/email/device)
    Payload NVARCHAR(MAX) NULL,                   -- json tokens or rendered message
    Status NVARCHAR(30) NOT NULL DEFAULT 'Pending', -- Pending, Processing, Sent, Failed, Cancelled
    RetryCount INT NOT NULL DEFAULT 0,
    MaxRetries INT NOT NULL DEFAULT 5,
    ScheduledAt DATETIME2 NULL,
    IdempotencyKey NVARCHAR(200) NULL,
    LastError NVARCHAR(1000) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ProcessedAt DATETIME2 NULL,
    CONSTRAINT FK_CommunicationQueues_Template FOREIGN KEY (TemplateId) REFERENCES CommunicationTemplates(Id),
    CONSTRAINT FK_CommunicationQueues_Channel FOREIGN KEY (ChannelId) REFERENCES NotificationChannels(Id)
);

CREATE INDEX IX_CommunicationQueues_Status_ScheduledAt ON CommunicationQueues(Status, ScheduledAt);

-- Optional: CommunicationLogs (provider responses)
CREATE TABLE CommunicationLogs (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    QueueId BIGINT NULL,                           -- FK to CommunicationQueues.Id
    ChannelId INT NOT NULL,
    ProviderMessageId NVARCHAR(200) NULL,
    ProviderResponse NVARCHAR(MAX) NULL,
    Status NVARCHAR(30) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_CommunicationLogs_Queue FOREIGN KEY (QueueId) REFERENCES CommunicationQueues(Id),
    CONSTRAINT FK_CommunicationLogs_Channel FOREIGN KEY (ChannelId) REFERENCES NotificationChannels(Id)
);

-- Device tokens for app push
CREATE TABLE UserDeviceTokens (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    Platform NVARCHAR(50) NULL,                    -- Android, iOS, Web
    DeviceToken NVARCHAR(1000) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    LastSeen DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_UserDeviceTokens_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

CREATE INDEX IX_UserDeviceTokens_UserId ON UserDeviceTokens(UserId);

-- CommunicationAudit (optional)
CREATE TABLE CommunicationAudit (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NULL,
    Action NVARCHAR(100) NOT NULL,
    ReferenceId NVARCHAR(200) NULL,
    Details NVARCHAR(MAX) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_CommunicationAudit_Users FOREIGN KEY (UserId) REFERENCES Users(Id)
);

-- ================
-- END OF SCHEMA
-- ================

-- Helpful note: review FK cascade rules as needed. By default, constraints above use NO ACTION,
-- which avoids accidental cascade deletes. Modify FK definitions to add ON DELETE SET NULL or CASCADE if desired.

PRINT 'Turfified schema created and master tables seeded.';
