USE MMORPG_DB;

-- Accounts
CREATE TABLE Accounts (
    AccountID INT IDENTITY(1,1) PRIMARY KEY,
    AccountName VARCHAR(50) UNIQUE NOT NULL,
    SubscriptionExpiry DATE NOT NULL,
    Status VARCHAR(10) CHECK (Status IN ('Active','Blocked'))
);

-- Characters
CREATE TABLE Characters (
    CharacterID INT IDENTITY(1,1) PRIMARY KEY,
    Name VARCHAR(50) NOT NULL,
    Team VARCHAR(50),
    SkillLevel INT CHECK (SkillLevel >=0),
    AccountID INT NOT NULL FOREIGN KEY REFERENCES Accounts(AccountID)
);

-- Items
CREATE TABLE Items (
    ItemID INT IDENTITY(1,1) PRIMARY KEY,
    ItemName VARCHAR(50) NOT NULL,
    ItemType VARCHAR(30)
);

-- Inventory
CREATE TABLE Inventory (
    InventoryID INT IDENTITY(1,1) PRIMARY KEY,
    CharacterID INT NOT NULL FOREIGN KEY REFERENCES Characters(CharacterID),
    ItemID INT NOT NULL FOREIGN KEY REFERENCES Items(ItemID),
    SlotNo INT CHECK (SlotNo BETWEEN 1 AND 8),
    Quantity INT CHECK (Quantity > 0)
);

-- Error Log
CREATE TABLE ErrorLog (
    ErrorID INT IDENTITY(1,1) PRIMARY KEY,
    ErrorMessage VARCHAR(255),
    ErrorType VARCHAR(50),
    DateLogged DATETIME DEFAULT GETDATE()
);


-- Accounts
INSERT INTO Accounts (AccountName, SubscriptionExpiry, Status) VALUES
('VUSIMERE','2025-12-30','Active'),
('IaasIvy','2025-06-15','Blocked');

-- Characters
INSERT INTO Characters (Name, Team, SkillLevel, AccountID) VALUES
('nex','frennzy',50,1),
('Visva','turbo',70,1),
('Fanis','gaza',40,2);

-- Items
INSERT INTO Items (ItemName, ItemType) VALUES
('Sword','Weapon'),
('Potion','Consumable'),
('Shield','Armor');

-- Inventory
INSERT INTO Inventory (CharacterID, ItemID, SlotNo, Quantity) VALUES
(1,1,1,1),
(1,2,2,5),
(2,2,1,10),
(3,3,1,2);

-- Blocked Accounts
CREATE VIEW vwBlockedAccounts AS
SELECT * FROM Accounts WHERE Status='Blocked';

GO

-- Top 20 Characters
CREATE VIEW vwTopSkill AS
SELECT TOP 20 c.Name, c.SkillLevel, a.AccountName
FROM Characters c
JOIN Accounts a ON c.AccountID=a.AccountID
ORDER BY c.SkillLevel DESC;

GO

-- Top 20 Stacked Items
CREATE VIEW vwTopStackedItems AS
SELECT TOP 20 i.ItemName, SUM(inv.Quantity) AS TotalStack, c.Name AS CharacterName
FROM Inventory inv
JOIN Items i ON inv.ItemID=i.ItemID
JOIN Characters c ON inv.CharacterID=c.CharacterID
GROUP BY i.ItemName, c.Name
ORDER BY TotalStack DESC;

GO 

-- 5 Most Popular Items
CREATE VIEW vwPopItems AS
SELECT TOP 5 i.ItemName, COUNT(DISTINCT inv.CharacterID) AS CharactersWithItem
FROM Inventory inv
JOIN Items i ON inv.ItemID=i.ItemID
GROUP BY i.ItemName
ORDER BY CharactersWithItem DESC;



-- Register New Account
CREATE PROCEDURE spRegister
    @AccountName VARCHAR(50),
    @SubscriptionExpiry DATE,
    @Status VARCHAR(10)
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Accounts WHERE AccountName=@AccountName)
        PRINT 'Account already exists.';
    ELSE
        INSERT INTO Accounts (AccountName, SubscriptionExpiry, Status)
        VALUES (@AccountName, @SubscriptionExpiry, @Status);
END;
GO

-- Add Time
CREATE PROCEDURE spAddTime
    @AccountName VARCHAR(50),
    @Days INT
AS
BEGIN
    UPDATE Accounts
    SET SubscriptionExpiry = DATEADD(DAY,@Days,SubscriptionExpiry),
        Status='Active'
    WHERE AccountName=@AccountName;
END;
GO

-- Add Character
CREATE PROCEDURE spAddChar
    @Name VARCHAR(50),
    @Team VARCHAR(50),
    @SkillLevel INT,
    @AccountName VARCHAR(50)
AS
BEGIN
    DECLARE @AccID INT;
    SELECT @AccID=AccountID FROM Accounts WHERE AccountName=@AccountName;

    IF @AccID IS NULL
        PRINT 'Account does not exist.';
    ELSE
        INSERT INTO Characters(Name,Team,SkillLevel,AccountID)
        VALUES(@Name,@Team,@SkillLevel,@AccID);
END;
GO

-- Add Item
CREATE PROCEDURE spAddItem
    @CharID INT,
    @ItemID INT,
    @SlotNo INT,
    @Quantity INT
AS
BEGIN
    IF (SELECT COUNT(*) FROM Inventory WHERE CharacterID=@CharID)<8
        INSERT INTO Inventory(CharacterID,ItemID,SlotNo,Quantity)
        VALUES(@CharID,@ItemID,@SlotNo,@Quantity);
    ELSE
        PRINT 'No free slots available.';
END;
GO

-- Send Letter
CREATE PROCEDURE spSendLetter
    @IncludeNews BIT = 0
AS
BEGIN
    SELECT AccountName,
           DATEDIFF(DAY,GETDATE(),SubscriptionExpiry) AS DaysLeft,
           CASE WHEN @IncludeNews=1 THEN 'Latest news here.' ELSE '' END AS News
    FROM Accounts;
END;
GO


-- Trigger 1: Auto block expired accounts
CREATE TRIGGER trg_BlockExpired
ON Accounts
AFTER UPDATE
AS
BEGIN
    UPDATE Accounts
    SET Status='Blocked'
    WHERE SubscriptionExpiry < GETDATE();
END;
GO

-- Trigger 2: Log Inventory insert errors
CREATE TRIGGER trg_LogInventoryError
ON Inventory
AFTER INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Inserted WHERE Quantity <= 0)
        INSERT INTO ErrorLog(ErrorMessage, ErrorType)
        VALUES('Invalid Quantity inserted','InventoryError');
END;


CREATE INDEX idx_AccountName ON Accounts(AccountName);
CREATE INDEX idx_CharacterSkill ON Characters(SkillLevel);
CREATE INDEX idx_ItemName ON Items(ItemName);

