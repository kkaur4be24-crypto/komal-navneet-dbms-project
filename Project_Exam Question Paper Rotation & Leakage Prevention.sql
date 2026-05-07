CREATE DATABASE IF NOT EXISTS Users;
USE Users;

-- USERS TABLE
CREATE TABLE Users (
    User_ID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Role VARCHAR(50) CHECK(Role IN ('Admin','Setter','Moderator')),
    Email VARCHAR(100) UNIQUE,
    Password VARCHAR(100)
);

-- SUBJECT TABLE
CREATE TABLE Subject (
    Subject_ID INT PRIMARY KEY AUTO_INCREMENT,
    Subject_Name VARCHAR(100) NOT NULL,
    Department VARCHAR(100),
    Semester INT
);

-- QUESTION TABLE
CREATE TABLE Question (
    Question_ID INT PRIMARY KEY AUTO_INCREMENT,
    Subject_ID INT,
    Created_By INT,
    Question_Text TEXT,
    Difficulty_Level VARCHAR(20) CHECK(Difficulty_Level IN ('Easy','Medium','Hard')),
    Created_Date DATE,
    FOREIGN KEY (Subject_ID) REFERENCES Subject(Subject_ID),
    FOREIGN KEY (Created_By) REFERENCES Users(User_ID)
);

-- EXAM TABLE
CREATE TABLE Exam (
    Exam_ID INT PRIMARY KEY AUTO_INCREMENT,
    Subject_ID INT,
    Semester INT,
    Exam_Date DATE,
    Status VARCHAR(50) DEFAULT 'Draft',
    FOREIGN KEY (Subject_ID) REFERENCES Subject(Subject_ID)
);

-- EXAM DETAILS
CREATE TABLE Exam_Details (
    Exam_ID INT,
    Question_ID INT,
    Marks INT,
    Section VARCHAR(20),
    PRIMARY KEY (Exam_ID, Question_ID),
    FOREIGN KEY (Exam_ID) REFERENCES Exam(Exam_ID),
    FOREIGN KEY (Question_ID) REFERENCES Question(Question_ID)
);

-- APPROVAL TABLE
CREATE TABLE Approval (
    Approval_ID INT PRIMARY KEY AUTO_INCREMENT,
    Exam_ID INT,
    Approved_By INT,
    Approval_Date DATE,
    Status VARCHAR(50),
    FOREIGN KEY (Exam_ID) REFERENCES Exam(Exam_ID),
    FOREIGN KEY (Approved_By) REFERENCES Users(User_ID)
);

-- AUDIT LOG
CREATE TABLE Audit_Log (
    Log_ID INT PRIMARY KEY AUTO_INCREMENT,
    User_ID INT,
    Action VARCHAR(100),
    Action_Time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Details TEXT,
    FOREIGN KEY (User_ID) REFERENCES Users(User_ID)
);

---------------------------------------------------
-- INSERT DATA
---------------------------------------------------

INSERT INTO Users(Name,Role,Email,Password) VALUES
('Jasmine','Admin','jasmine@gmail.com','123'),
('Dilber','Setter','dilber@gmail.com','123'),
('Ravi','Moderator','ravi@gmail.com','123'),
('Simran','Setter','simran@gmail.com','123'),
('Aman','Moderator','aman@gmail.com','123');

INSERT INTO Subject(Subject_Name,Department,Semester) VALUES
('DBMS','Computer Science',4),
('Operating System','Computer Science',4),
('Data Structures','Computer Science',3),
('Machine Learning','Computer Science',6),
('Computer Networks','Computer Science',5);

INSERT INTO Question(Subject_ID,Created_By,Question_Text,Difficulty_Level,Created_Date) VALUES
(1,2,'Explain Normalization.', 'Easy','2026-01-10'),
(1,2,'What is Functional Dependency?', 'Medium','2026-01-11'),
(1,4,'Explain ACID Properties.', 'Hard','2026-01-12'),
(2,2,'Explain Deadlock.', 'Medium','2026-01-15'),
(3,4,'Explain Stack using Array.', 'Easy','2026-01-16'),
(4,2,'Define Supervised Learning.', 'Easy','2026-01-17'),
(5,4,'Explain TCP/IP Model.', 'Medium','2026-01-18');

INSERT INTO Exam(Subject_ID,Semester,Exam_Date,Status) VALUES
(1,4,'2026-05-20','Draft'),
(2,4,'2026-05-21','Draft'),
(3,3,'2026-05-22','Approved'),
(4,6,'2026-05-23','Finalized');

INSERT INTO Exam_Details VALUES
(1,1,10,'A'),
(1,2,10,'A'),
(1,3,20,'B'),
(2,4,20,'A'),
(3,5,15,'A'),
(4,6,20,'A');

INSERT INTO Approval(Exam_ID,Approved_By,Approval_Date,Status) VALUES
(3,3,'2026-04-20','Approved'),
(4,5,'2026-04-25','Approved');

INSERT INTO Audit_Log(User_ID,Action,Details) VALUES
(1,'INSERT','Added new subject'),
(2,'INSERT','Added new question'),
(3,'APPROVE','Approved exam'),
(4,'UPDATE','Updated question'),
(5,'LOGIN','User logged in');

---------------------------------------------------
-- QUERIES
---------------------------------------------------

SELECT * FROM Users;
SELECT * FROM Subject;
SELECT * FROM Question;

SELECT q.Question_ID, q.Question_Text, s.Subject_Name
FROM Question q
JOIN Subject s ON q.Subject_ID = s.Subject_ID;

SELECT e.Exam_ID, s.Subject_Name, e.Exam_Date, e.Status
FROM Exam e
JOIN Subject s ON e.Subject_ID = s.Subject_ID;

SELECT COUNT(*) AS Total_Questions FROM Question;

SELECT SUM(Marks) AS Total_Marks
FROM Exam_Details
WHERE Exam_ID = 1;

SELECT Subject_ID, COUNT(*) AS Total
FROM Question
GROUP BY Subject_ID;

SELECT Subject_ID, COUNT(*) AS Total
FROM Question
GROUP BY Subject_ID
HAVING COUNT(*) > 1;

SELECT Question_Text
FROM Question
WHERE Created_By IN
(
   SELECT User_ID
   FROM Users
   WHERE Role='Setter'
);

---------------------------------------------------
-- UPDATES / DELETE
---------------------------------------------------

UPDATE Exam SET Status='Approved' WHERE Exam_ID=1;
UPDATE Exam_Details SET Marks = Marks + 5 WHERE Exam_ID=1;
DELETE FROM Audit_Log WHERE Log_ID=1;

---------------------------------------------------
-- VIEW
---------------------------------------------------

CREATE VIEW Exam_Report AS
SELECT e.Exam_ID, s.Subject_Name, e.Exam_Date, e.Status
FROM Exam e
JOIN Subject s ON e.Subject_ID = s.Subject_ID;

SELECT * FROM Exam_Report;

---------------------------------------------------
-- STORED PROCEDURE
---------------------------------------------------

DELIMITER //

CREATE PROCEDURE ApproveExam(IN exid INT)
BEGIN
   UPDATE Exam
   SET Status='Approved'
   WHERE Exam_ID=exid;
END //

DELIMITER ;

CALL ApproveExam(2);

---------------------------------------------------
-- FUNCTION
---------------------------------------------------

DELIMITER //

CREATE FUNCTION TotalQuestions(exid INT)
RETURNS INT
DETERMINISTIC
BEGIN
   DECLARE total INT;
   SELECT COUNT(*) INTO total
   FROM Exam_Details
   WHERE Exam_ID=exid;
   RETURN total;
END //

DELIMITER ;

SELECT TotalQuestions(1);

---------------------------------------------------
-- TRIGGER
---------------------------------------------------

DELIMITER //

CREATE TRIGGER LogQuestionInsert
AFTER INSERT ON Question
FOR EACH ROW
BEGIN
   INSERT INTO Audit_Log(User_ID,Action,Details)
   VALUES(NEW.Created_By,'INSERT','New Question Added');
END //

DELIMITER ;

---------------------------------------------------
-- CURSOR PROCEDURE
---------------------------------------------------

DELIMITER //

CREATE PROCEDURE ShowQuestions()
BEGIN
   DECLARE done INT DEFAULT FALSE;
   DECLARE qtext TEXT;

   DECLARE cur CURSOR FOR
   SELECT Question_Text FROM Question;

   DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

   OPEN cur;

   read_loop: LOOP
      FETCH cur INTO qtext;
      IF done THEN
         LEAVE read_loop;
      END IF;
      SELECT qtext;
   END LOOP;

   CLOSE cur;
END //

DELIMITER ;

CALL ShowQuestions();

---------------------------------------------------
-- TRANSACTION
---------------------------------------------------

START TRANSACTION;

UPDATE Exam
SET Status='Finalized'
WHERE Exam_ID=1;

COMMIT;