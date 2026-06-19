-- Task Management System Database Schema
-- Create Database
CREATE DATABASE IF NOT EXISTS TaskManagementDB;
USE TaskManagementDB;

-- Users Table
CREATE TABLE Users (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Username VARCHAR(50) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL,
    Role ENUM('Admin', 'User') NOT NULL DEFAULT 'User',
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    IsActive BOOLEAN DEFAULT TRUE,
    INDEX idx_username (Username),
    INDEX idx_role (Role)
);

-- Task Types Table
CREATE TABLE TaskTypes (
    TaskTypeID INT AUTO_INCREMENT PRIMARY KEY,
    TaskTypeName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(255),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CreatedBy INT,
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),
    INDEX idx_typename (TaskTypeName)
);

-- Task Status Table
CREATE TABLE TaskStatus (
    StatusID INT AUTO_INCREMENT PRIMARY KEY,
    StatusName VARCHAR(50) NOT NULL UNIQUE,
    Description VARCHAR(255),
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_statusname (StatusName)
);

-- Tasks Table
CREATE TABLE Tasks (
    TaskID INT AUTO_INCREMENT PRIMARY KEY,
    TaskTitle VARCHAR(200) NOT NULL,
    TaskDescription VARCHAR(500),
    TaskTypeID INT NOT NULL,
    StatusID INT NOT NULL,
    AssignedTo INT NOT NULL,
    CreatedBy INT NOT NULL,
    DueDate DATETIME,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (TaskTypeID) REFERENCES TaskTypes(TaskTypeID),
    FOREIGN KEY (StatusID) REFERENCES TaskStatus(StatusID),
    FOREIGN KEY (AssignedTo) REFERENCES Users(UserID),
    FOREIGN KEY (CreatedBy) REFERENCES Users(UserID),
    INDEX idx_assignedto (AssignedTo),
    INDEX idx_status (StatusID),
    INDEX idx_tasktype (TaskTypeID)
);

-- Task Schedule Table
CREATE TABLE TaskSchedules (
    ScheduleID INT AUTO_INCREMENT PRIMARY KEY,
    TaskID INT NOT NULL,
    ScheduledDate DATETIME NOT NULL,
    Priority ENUM('Low', 'Medium', 'High') NOT NULL DEFAULT 'Medium',
    RemindBefore INT DEFAULT 15,
    CreatedAt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (TaskID) REFERENCES Tasks(TaskID) ON DELETE CASCADE,
    INDEX idx_taskid (TaskID),
    INDEX idx_scheduleddate (ScheduledDate)
);

-- Insert default status
INSERT INTO TaskStatus (StatusName, Description) VALUES
('Pending', 'Task is pending'),
('In Progress', 'Task is currently being worked on'),
('Completed', 'Task has been completed'),
('On Hold', 'Task is on hold'),
('Cancelled', 'Task has been cancelled');

-- Insert default task types
INSERT INTO TaskTypes (TaskTypeName, Description) VALUES
('Development', 'Development related tasks'),
('Bug Fix', 'Bug fixing tasks'),
('Documentation', 'Documentation tasks'),
('Testing', 'Testing and QA tasks'),
('Maintenance', 'System maintenance tasks');

-- Insert default users (passwords will be hashed BCrypt when created in application)
-- Default Admin: admin / admin123 (hash: $2a$11$...)
-- Default User: user / user123 (hash: $2a$11$...)
INSERT INTO Users (FullName, Username, PasswordHash, Role) VALUES
('Administrator', 'admin', '$2a$11$R9h7cIPz0gi.URNN3kh2OPST9/PgBkqquzi8Ss7KIUgO2t0jWMUm2', 'Admin'),
('Regular User', 'user', '$2a$11$N9X0Z4Kn5c.pV3mQ7wL9d.hJ8vK2rT1sU4xY5zW9aB3eC6dF7gH8i', 'User');

-- Create Views for reporting
CREATE VIEW UserTaskSummary AS
SELECT 
    u.UserID,
    u.FullName,
    u.Username,
    u.Role,
    COUNT(t.TaskID) as TotalTasks,
    SUM(CASE WHEN ts.StatusName = 'Completed' THEN 1 ELSE 0 END) as CompletedTasks,
    SUM(CASE WHEN ts.StatusName = 'In Progress' THEN 1 ELSE 0 END) as InProgressTasks,
    SUM(CASE WHEN ts.StatusName = 'Pending' THEN 1 ELSE 0 END) as PendingTasks
FROM Users u
LEFT JOIN Tasks t ON u.UserID = t.AssignedTo
LEFT JOIN TaskStatus ts ON t.StatusID = ts.StatusID
GROUP BY u.UserID, u.FullName, u.Username, u.Role;
