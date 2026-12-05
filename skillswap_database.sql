-- =====================================================================
--  SkillSwap - Skill Exchange Management System
--  DBMS Mini Project | VIT Chennai
--
--  Run this top to bottom in MySQL Workbench / phpMyAdmin / CLI.
--  Take screenshots at every point marked  >>> SNAPSHOT <<<
-- =====================================================================

DROP DATABASE IF EXISTS skillswap;
CREATE DATABASE skillswap;
USE skillswap;


-- =====================================================================
--  SECTION 1 : TABLE CREATION (DDL)
-- =====================================================================

CREATE TABLE User (
    UserID   INT PRIMARY KEY,
    Name     VARCHAR(50)  NOT NULL,
    Email    VARCHAR(100) NOT NULL UNIQUE,
    Phone    VARCHAR(15)  UNIQUE
);

CREATE TABLE Skill (
    SkillID   INT PRIMARY KEY,
    SkillName VARCHAR(50) NOT NULL,
    Category  VARCHAR(30) NOT NULL
);

CREATE TABLE SkillOffer (
    OfferID         INT PRIMARY KEY,
    UserID          INT NOT NULL,
    SkillID         INT NOT NULL,
    ExperienceLevel VARCHAR(20)
        CHECK (ExperienceLevel IN ('Beginner','Intermediate','Advanced','Expert')),
    FOREIGN KEY (UserID)  REFERENCES User(UserID),
    FOREIGN KEY (SkillID) REFERENCES Skill(SkillID)
);

CREATE TABLE SkillRequest (
    RequestID      INT PRIMARY KEY,
    UserID         INT NOT NULL,
    SkillID        INT NOT NULL,
    PreferredLevel VARCHAR(20)
        CHECK (PreferredLevel IN ('Beginner','Intermediate','Advanced','Expert')),
    FOREIGN KEY (UserID)  REFERENCES User(UserID),
    FOREIGN KEY (SkillID) REFERENCES Skill(SkillID)
);

CREATE TABLE Session (
    SessionID INT PRIMARY KEY,
    OfferID   INT NOT NULL,
    RequestID INT NOT NULL,
    Date      DATE NOT NULL,
    Status    VARCHAR(15)
        CHECK (Status IN ('Scheduled','Completed','Cancelled')),
    FOREIGN KEY (OfferID)   REFERENCES SkillOffer(OfferID),
    FOREIGN KEY (RequestID) REFERENCES SkillRequest(RequestID)
);

CREATE TABLE Review (
    ReviewID  INT PRIMARY KEY,
    SessionID INT NOT NULL UNIQUE,
    Rating    INT CHECK (Rating BETWEEN 1 AND 5),
    Comment   VARCHAR(255),
    FOREIGN KEY (SessionID) REFERENCES Session(SessionID)
);

CREATE TABLE Schedule (
    ScheduleID INT PRIMARY KEY,
    SessionID  INT NOT NULL UNIQUE,
    StartTime  TIME NOT NULL,
    EndTime    TIME NOT NULL,
    FOREIGN KEY (SessionID) REFERENCES Session(SessionID)
);


-- =====================================================================
--  SECTION 2 : STRUCTURE OF EVERY TABLE
--  >>> SNAPSHOT <<<  These outputs show the ATTRIBUTES of your database.
--                    This is exactly what the "attribute snapshots"
--                    requirement is asking for. Screenshot all seven.
-- =====================================================================

SHOW TABLES;

DESC User;
DESC Skill;
DESC SkillOffer;
DESC SkillRequest;
DESC Session;
DESC Review;
DESC Schedule;


-- =====================================================================
--  SECTION 3 : SAMPLE DATA (DML)
-- =====================================================================

INSERT INTO User VALUES
(101, 'Praneel Sharma',  'praneel@vitstudent.ac.in',  '9876543210'),
(102, 'Ananya Iyer',     'ananya@vitstudent.ac.in',   '9876543211'),
(103, 'Rohan Mehta',     'rohan@vitstudent.ac.in',    '9876543212'),
(104, 'Fatima Khan',     'fatima@vitstudent.ac.in',   '9876543213'),
(105, 'Karthik Rajan',   'karthik@vitstudent.ac.in',  '9876543214'),
(106, 'Sneha Nair',      'sneha@vitstudent.ac.in',    '9876543215');

INSERT INTO Skill VALUES
(201, 'Python Programming', 'Technology'),
(202, 'French Language',    'Language'),
(203, 'Guitar',             'Music'),
(204, 'Graphic Design',     'Design'),
(205, 'Public Speaking',    'Soft Skills'),
(206, 'Photography',        'Creative Arts');

INSERT INTO SkillOffer VALUES
(301, 101, 201, 'Advanced'),
(302, 102, 202, 'Expert'),
(303, 103, 203, 'Intermediate'),
(304, 104, 204, 'Advanced'),
(305, 105, 205, 'Expert'),
(306, 106, 206, 'Intermediate'),
(307, 101, 205, 'Intermediate');

INSERT INTO SkillRequest VALUES
(401, 102, 201, 'Advanced'),
(402, 101, 202, 'Expert'),
(403, 104, 203, 'Beginner'),
(404, 103, 204, 'Intermediate'),
(405, 106, 205, 'Advanced'),
(406, 105, 206, 'Beginner'),
(407, 102, 206, 'Intermediate');

INSERT INTO Session VALUES
(501, 301, 401, '2026-08-04', 'Completed'),
(502, 302, 402, '2026-08-05', 'Completed'),
(503, 303, 403, '2026-08-07', 'Completed'),
(504, 304, 404, '2026-08-10', 'Completed'),
(505, 305, 405, '2026-08-20', 'Scheduled'),
(506, 306, 406, '2026-08-22', 'Scheduled'),
(507, 306, 407, '2026-08-12', 'Cancelled');

INSERT INTO Review VALUES
(601, 501, 5, 'Explained loops and recursion very clearly. Highly recommended.'),
(602, 502, 4, 'Good pace, though the grammar drills needed more time.'),
(603, 503, 5, 'Patient teacher, started right from how to hold the guitar.'),
(604, 504, 3, 'Useful session but a little rushed towards the end.');

INSERT INTO Schedule VALUES
(701, 501, '10:00:00', '11:30:00'),
(702, 502, '15:00:00', '16:00:00'),
(703, 503, '18:30:00', '20:00:00'),
(704, 504, '11:00:00', '12:30:00'),
(705, 505, '16:00:00', '17:30:00'),
(706, 506, '09:00:00', '10:30:00'),
(707, 507, '14:00:00', '15:00:00');


-- =====================================================================
--  SECTION 4 : TABLE CONTENTS
--  >>> SNAPSHOT <<<  Screenshot each result grid.
-- =====================================================================

SELECT * FROM User;
SELECT * FROM Skill;
SELECT * FROM SkillOffer;
SELECT * FROM SkillRequest;
SELECT * FROM Session;
SELECT * FROM Review;
SELECT * FROM Schedule;


-- =====================================================================
--  SECTION 5 : SAMPLE QUERIES
--  >>> SNAPSHOT <<<  Adds a lot of weight to the report. Optional but
--                    strongly recommended as an appendix.
-- =====================================================================

-- Q1. Who can teach Python at Advanced level or above?
SELECT u.Name, u.Email, o.ExperienceLevel
FROM   User u
JOIN   SkillOffer o ON u.UserID  = o.UserID
JOIN   Skill s      ON s.SkillID = o.SkillID
WHERE  s.SkillName = 'Python Programming'
  AND  o.ExperienceLevel IN ('Advanced','Expert');

-- Q2. Average rating earned by each teacher
SELECT u.Name, ROUND(AVG(r.Rating), 2) AS AvgRating, COUNT(*) AS TotalSessions
FROM   Review r
JOIN   Session sn   ON r.SessionID = sn.SessionID
JOIN   SkillOffer o ON sn.OfferID  = o.OfferID
JOIN   User u       ON o.UserID    = u.UserID
GROUP  BY u.UserID, u.Name
ORDER  BY AvgRating DESC;

-- Q3. Most in-demand skills
SELECT s.SkillName, s.Category, COUNT(*) AS TotalRequests
FROM   SkillRequest rq
JOIN   Skill s ON rq.SkillID = s.SkillID
GROUP  BY s.SkillID, s.SkillName, s.Category
ORDER  BY TotalRequests DESC;

-- Q4. Timetable of upcoming sessions
SELECT sn.SessionID, sn.Date, sc.StartTime, sc.EndTime, sn.Status
FROM   Session sn
JOIN   Schedule sc ON sn.SessionID = sc.SessionID
WHERE  sn.Status = 'Scheduled'
ORDER  BY sn.Date, sc.StartTime;

-- Q5. Full exchange record: who taught whom, what, and how it went
SELECT  teacher.Name AS Teacher,
        learner.Name AS Learner,
        s.SkillName,
        sn.Date,
        sn.Status,
        r.Rating
FROM       Session sn
JOIN       SkillOffer   o  ON sn.OfferID   = o.OfferID
JOIN       SkillRequest rq ON sn.RequestID = rq.RequestID
JOIN       User teacher    ON o.UserID     = teacher.UserID
JOIN       User learner    ON rq.UserID    = learner.UserID
JOIN       Skill s         ON o.SkillID    = s.SkillID
LEFT JOIN  Review r        ON sn.SessionID = r.SessionID
ORDER BY   sn.Date;

-- Q6. Users who both teach and learn (the core premise of SkillSwap)
SELECT u.Name
FROM   User u
WHERE  u.UserID IN (SELECT UserID FROM SkillOffer)
  AND  u.UserID IN (SELECT UserID FROM SkillRequest);


-- =====================================================================
--  SECTION 6 : CONSTRAINT VERIFICATION (optional, looks good in a viva)
--  Each of these SHOULD fail. Screenshot the error messages to prove
--  your constraints actually work.
-- =====================================================================

-- Duplicate email -> violates UNIQUE
-- INSERT INTO User VALUES (107, 'Test User', 'praneel@vitstudent.ac.in', '9000000000');

-- Rating out of range -> violates CHECK
-- INSERT INTO Review VALUES (605, 505, 9, 'Invalid rating');

-- Offer for a non-existent user -> violates FOREIGN KEY
-- INSERT INTO SkillOffer VALUES (308, 999, 201, 'Expert');
