CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Chèn dữ liệu mẫu
INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

-- Phan A

DELIMITER //
create procedure ViewStudentBasic()
BEGIN
SELECT s.StudentID, s.FullName, d.DeptName from Student s join Department d;
END //
DELIMITER ;

call ViewStudentBasic();

create index idxFullName on Student(FullName);

DELIMITER //
create Procedure GetStudentsIT()
BEGIN
SELECT s.*, d.DeptName from Student s join Department d where d.DeptName = 'Information Technology';
END //
DELIMITER ;

call GetStudentsIT();

-- Phan B
create or replace view ViewStudentCountByDept AS select d.DeptName, count(s.StudentID) AS TotalStudents
from Student s join Department d group by d.DeptName;

select * from ViewStudentCountByDept;

DELIMITER //
create Procedure GetTopScoreStudent(IN varCourseID VARCHAR(6))
BEGIN
select s.FullName, e.score from Enrollment	e join Student s where s.StudentID = e.StudentID AND varCourseID = e.CourseID order by e.score desc limit 1;
END //
DELIMITER ;

call GetTopScoreStudent('C00001');

-- Phan C

CREATE OR REPLACE VIEW ViewITEnrollmentDB AS
SELECT 
    E.StudentID, 
    E.CourseID, 
    E.Score
FROM 
    Enrollment E
JOIN 
    Student S ON E.StudentID = S.StudentID
JOIN 
    Department D ON S.DeptID = D.DeptID
WHERE 
    D.DeptName = 'IT'
    AND E.CourseID = 'C00001' 
WITH CHECK OPTION;

DELIMITER //
CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;
    
END //
DELIMITER ; 

SELECT * FROM ViewITEnrollmentDB WHERE StudentID = 'S00001'; 

SET @target_student = 'S00001'; 
SET @new_score = 12.5;

CALL UpdateScoreITDB(@target_student, @new_score);

SELECT CONCAT('Điểm mới (INOUT sau khi xử lý): ', @new_score) AS Result;

SELECT 
    * 
FROM 
    ViewITEnrollmentDB 
WHERE 
    StudentID = @target_student;