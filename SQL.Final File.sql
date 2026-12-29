USE LTDDB;
GO

-- ===== 1) الجداول =====
CREATE TABLE Devices
(
    DeviceId   INT IDENTITY(1,1) CONSTRAINT PK_Devices PRIMARY KEY,
    DeviceType NVARCHAR(100) NOT NULL,
    ModelName  NVARCHAR(100) NOT NULL
);

CREATE TABLE Zones
(
    ZoneId   INT IDENTITY(1,1) CONSTRAINT PK_Zones PRIMARY KEY,
    DeviceId INT NOT NULL CONSTRAINT FK_Zones_Devices REFERENCES Devices (DeviceId),
    ZoneName NVARCHAR(100) NOT NULL
);

CREATE TABLE Components
(
    ComponentId   INT IDENTITY(1,1) CONSTRAINT PK_Components PRIMARY KEY,
    ZoneId        INT NOT NULL CONSTRAINT FK_Components_Zones REFERENCES Zones (ZoneId),
    ComponentName NVARCHAR(100) NOT NULL
);

CREATE TABLE Solutions
(
    SolutionId    INT IDENTITY(1,1) CONSTRAINT PK_Solutions PRIMARY KEY,
    IssueTitle    NVARCHAR(200) NOT NULL,
    SolutionSteps NVARCHAR(MAX) NOT NULL
);

CREATE TABLE Questions
(
    QuestionId        INT IDENTITY(1,1) NOT NULL,
    ComponentId       INT NOT NULL,
    QuestionText      NVARCHAR(300) NOT NULL,
    IsStartQuestion   BIT NOT NULL CONSTRAINT DF_Questions_IsStart DEFAULT 0,
    YesNextQuestionId INT NULL,
    NoNextQuestionId  INT NULL,
    YesSolutionId     INT NULL,
    NoSolutionId      INT NULL,

    CONSTRAINT PK_Questions PRIMARY KEY (QuestionId),
    CONSTRAINT FK_Questions_Components  FOREIGN KEY (ComponentId)       REFERENCES Components (ComponentId),
    CONSTRAINT FK_Questions_YesNext     FOREIGN KEY (YesNextQuestionId) REFERENCES Questions (QuestionId),
    CONSTRAINT FK_Questions_NoNext      FOREIGN KEY (NoNextQuestionId)  REFERENCES Questions (QuestionId),
    CONSTRAINT FK_Questions_YesSolution FOREIGN KEY (YesSolutionId)     REFERENCES Solutions (SolutionId),
    CONSTRAINT FK_Questions_NoSolution  FOREIGN KEY (NoSolutionId)      REFERENCES Solutions (SolutionId)
);

CREATE TABLE DiagnosticLogs
(
    LogId      INT IDENTITY(1,1) CONSTRAINT PK_DiagnosticLogs PRIMARY KEY,
    QuestionId INT NULL CONSTRAINT FK_Logs_Questions REFERENCES Questions (QuestionId),
    SolutionId INT NULL CONSTRAINT FK_Logs_Solutions REFERENCES Solutions (SolutionId),
    CreatedAt  DATETIME2 NOT NULL CONSTRAINT DF_Logs_CreatedAt DEFAULT SYSDATETIME()
);
GO

-- ===== 2) البيانات الأساسية =====
INSERT INTO Devices (DeviceType, ModelName)
VALUES (N'Laptop', N'Standard Laptop');

INSERT INTO Zones (DeviceId, ZoneName)
VALUES (1, N'External'),   -- ZoneId = 1
       (1, N'Internal');   -- ZoneId = 2

INSERT INTO Components (ZoneId, ComponentName)
VALUES (1, N'Screen'),     -- ComponentId = 1
       (1, N'Keyboard'),   -- ComponentId = 2
       (2, N'Fan');        -- ComponentId = 3
GO

-- ===== 3) الحلول (الأرقام بتتولد 1 لـ 5 بالترتيب) =====
Insert Into Solutions (SolutionId,IssueTitle,SolutionSteps)
VALUES

/*SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Solutions';
*/
-- Problem 1: Overheating and Running Slow
(1, N'Clean the fan and replace the thermal paste',
 N'1. Shut down the laptop and unplug the charger.
2. Open the bottom cover and clean the fan and vents with compressed air.
3. Replace the old thermal paste on the CPU with a thin new layer.'),

(2, N'Restart and update Windows and drivers',
 N'1. Restart the laptop.
2. Go to Settings > Windows Update and install the latest updates.
3. Update the graphics and chipset drivers.'),

(3, N'Scan for viruses and reduce startup programs',
 N'1. Run a full antivirus scan.
2. In Task Manager > Startup, disable unnecessary programs.
3. Find any process using the CPU heavily and end it.'),

(4, N'Close heavy programs and improve cooling',
 N'1. Open Task Manager with Ctrl + Shift + Esc.
2. Close heavy programs running in the background.
3. Use the laptop on a hard, flat surface or a cooling pad.'),

(5, N'Free up hard drive space',
 N'1. Delete temporary files and programs you do not use.
2. Move large files to a flash drive or external drive.
3. Consider upgrading to an SSD.'),

(6, N'Improve overall performance',
 N'1. Check RAM usage in Task Manager > Performance.
2. If usage is always high, add more RAM.
3. Reset Windows as a last resort, after backing up your files.'),

-- Problem 2: Black Screen and No Display
(7, N'The laptop is not receiving power',
 N'1. Try a different charger and a different power outlet.
2. Disconnect the charger and remove the battery if it is removable.
3. Hold the power button for 30 seconds, then reconnect the charger and power on.'),

(8, N'Backlight problem',
 N'1. Increase the brightness using Fn with the brightness key.
2. If there is still no backlight, the backlight or inverter needs to be checked.'),

(9, N'Graphics driver problem',
 N'1. Start the laptop using the external monitor.
2. Boot into Safe Mode if needed.
3. Uninstall the graphics driver and install the latest version.'),

(10, N'Faulty internal screen or its cable',
 N'1. The image appears only on the external monitor, so the fault is in the screen or its cable.
2. Have the screen cable checked or replace the screen.'),

(11, N'RAM problem',
 N'1. Disconnect the charger and battery.
2. Open the laptop, remove the RAM, clean the contacts and reseat it.
3. Try one RAM module at a time.'),

(12, N'Motherboard or graphics card problem',
 N'1. There is no simple home fix for this case.
2. Take the laptop to a specialist repair shop.'),

-- Problem 3: Laptop Not Charging
(13, N'Charger, cable or power outlet',
 N'1. Change the power outlet and the cable.
2. Try another compatible charger.'),

(14, N'Battery driver',
 N'1. Open Device Manager.
2. Expand Batteries and uninstall the Microsoft ACPI-Compliant Control Method Battery driver.
3. Restart and let Windows install the driver again.'),

(15, N'Weak or old battery',
 N'1. Check the battery age using powercfg /batteryreport.
2. If the battery is damaged, have it replaced by a technician.'),

(16, N'Faulty battery or weak charger',
 N'1. Try an original charger with the wattage the laptop requires.
2. If shutdowns continue, replace the battery.'),

(17, N'Check battery health and replace it',
 N'1. Open CMD as administrator.
2. Type powercfg /batteryreport
3. Compare design capacity with full charge capacity; if the gap is large, replace the battery.'),

(18, N'Power settings and updates',
 N'1. In Settings > Power, choose Balanced mode.
2. Update the BIOS and chipset drivers from the manufacturer''s website.'),

-- Problem 4: Keyboard or Touchpad
(19, N'Clean and inspect the key',
 N'1. Clean around the key with compressed air.
2. If the key is still stuck or unresponsive, inspect or replace it.'),

(20, N'Driver or settings problem',
 N'1. Update the keyboard or touchpad driver in Device Manager.
2. Make sure the touchpad is not disabled with Fn or in Settings.'),

(21, N'Software conflict or update',
 N'1. Uninstall the last program or update you installed.
2. Try System Restore to a point before the problem started.'),

(22, N'Faulty internal keyboard or its cable',
 N'1. The keyboard fails even outside Windows, so the fault is in the hardware.
2. Check the internal cable or replace the keyboard.'),

(23, N'Liquid or impact damage',
 N'1. Shut down immediately and unplug the charger.
2. Turn the laptop upside down to drain it, let it dry, and do not power it on.
3. Take it to a technician for inspection and cleaning.'),

(24, N'Motherboard or USB port problem',
 N'1. Try another USB port and one last restart.
2. If the problem persists, take it to a specialist repair shop.');

--SET IDENTITY_INSERT Solutions OFF;
INSERT INTO Questions (ComponentId, QuestionText, IsStartQuestion)
VALUES

(6, N'Is the fan making a loud, constant noise?', 1),
(6, N'Does the laptop get hot underneath as soon as you open a single program?', 0),
(6, N'Is the laptop slow even when opening ordinary files?', 0),
(6, N'Does Task Manager show CPU usage close to 100% with no programs open?', 0),
(6, N'Is the free space on the hard drive below 10%?', 0),
(1, N'Is the power light on or the fan running?', 1),
(1, N'If you shine a flashlight on the screen, can you see a faint image?', 0),
(1, N'If you connect an external monitor, does the image appear?', 0),
(1, N'Does the startup screen (manufacturer logo) appear before the screen goes black?', 0),
(1, N'Does the laptop beep, or does the fan spin up and then stop?', 0),
(3, N'Is the charger light on?', 1),
(3, N'Does Windows display "plugged in, not charging"?', 0),
(3, N'Does the laptop shut down suddenly while the charger is connected?', 0),
(3, N'When you move the charger cable at the laptop, does charging cut out and return?', 0),
(3, N'Does the battery drain quickly (in under an hour)?', 0),
(4, N'Is the problem limited to one or two keys?', 1),
(4, N'Does the keyboard or touchpad work after a restart?', 0),
(4, N'Does an external USB keyboard work normally?', 0),
(4, N'Does the internal keyboard work in Safe Mode or the BIOS screen?', 0),
(4, N'Has the laptop had liquid spilled on it or been dropped recently?', 0);

GO

UPDATE Questions SET YesNextQuestionId = 1, NoNextQuestionId = 2 WHERE QuestionId = 0;
UPDATE Questions SET YesSolutionId = 1, NoNextQuestionId = 3 WHERE QuestionId = 1;
UPDATE Questions SET YesNextQuestionId = 4, NoSolutionId = 2 WHERE QuestionId = 2;
UPDATE Questions SET YesSolutionId = 3, NoSolutionId = 4 WHERE QuestionId = 3;
UPDATE Questions SET YesSolutionId = 5, NoSolutionId = 6 WHERE QuestionId = 4;

UPDATE Questions SET YesNextQuestionId = 6, NoSolutionId = 7 WHERE QuestionId = 5;
UPDATE Questions SET YesSolutionId = 8, NoNextQuestionId = 7 WHERE QuestionId = 6;
UPDATE Questions SET YesNextQuestionId = 8, NoNextQuestionId = 9 WHERE QuestionId = 7;
UPDATE Questions SET YesSolutionId = 9, NoSolutionId = 10 WHERE QuestionId = 8;
UPDATE Questions SET YesSolutionId = 11, NoSolutionId = 12 WHERE QuestionId = 9;
UPDATE Questions SET YesNextQuestionId = 11, NoSolutionId = 13 WHERE QuestionId = 10;

UPDATE Questions SET YesSolutionId = 14, NoNextQuestionId = 12 WHERE QuestionId = 11;
UPDATE Questions SET YesNextQuestionId = 13, NoNextQuestionId = 14 WHERE QuestionId = 12;
UPDATE Questions SET YesSolutionId = 15, NoSolutionId = 16 WHERE QuestionId = 13;
UPDATE Questions SET YesSolutionId = 17, NoSolutionId = 18 WHERE QuestionId = 14;


UPDATE Questions SET YesSolutionId = 19, NoNextQuestionId = 16 WHERE QuestionId = 15;
UPDATE Questions SET YesSolutionId = 20, NoNextQuestionId = 17 WHERE QuestionId = 16;
UPDATE Questions SET YesNextQuestionId = 18, NoNextQuestionId = 19 WHERE QuestionId = 17;
UPDATE Questions SET YesSolutionId = 21, NoSolutionId = 22 WHERE QuestionId = 18;
UPDATE Questions SET YesSolutionId = 23, NoSolutionId = 24 WHERE QuestionId = 19;
GO

-- ===== 5) تأكيد =====
SELECT QuestionId, QuestionText, YesNextQuestionId, YesSolutionId, NoNextQuestionId, NoSolutionId
FROM Questions
ORDER BY QuestionId;
GO