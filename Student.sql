-- my project titled     Student Course Management System.
-- Create Database
CREATE DATABASE student;

-- Switch to the database
USE student;

-- Create Tables                         I created four main tables:
-- Student Table
CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    dob DATE,
    gender CHAR(1)
);
-- Instructor Table
CREATE TABLE Instructor (
    instructor_id INT PRIMARY KEY,
    name VARCHAR(100),
    department VARCHAR(100)
);
-- Course Table
CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    credits INT,
    instructor_id INT,
    FOREIGN KEY (instructor_id) REFERENCES Instructor(instructor_id)
);
-- Enrollment Table
CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    grade CHAR(1),
    enrollment_date DATE,
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

-- Insert Sample Data

-- I inserted 10 students, 3 instructors, 5 courses, and 15 enrollments into the database.
-- Students
INSERT INTO Student (student_id, name, dob, gender) VALUES
(1, 'Aarav Mehta', '2003-04-10', 'M'),
(2, 'Isha Sharma', '2004-08-21', 'F'),
(3, 'Rahul Gupta', '2002-11-15', 'M'),
(4, 'Sneha Patel', '2003-03-05', 'F'),
(5, 'Kabir Singh', '2001-09-30', 'M'),
(6, 'Priya Desai', '2002-01-22', 'F'),
(7, 'Rohan Verma', '2003-07-12', 'M'),
(8, 'Simran Kaur', '2004-02-27', 'F'),
(9, 'Yash Joshi', '2002-06-18', 'M'),
(10, 'Ananya Roy', '2003-12-03', 'F');

SELECT * FROM Student;

-- Instructors
INSERT INTO Instructor VALUES
(101, 'Dr. Nisha Rao', 'Computer Science'),
(102, 'Prof. Arvind Kumar', 'Mathematics'),
(103, 'Dr. Meera Iyer', 'Physics');

SELECT * FROM Instructor;

-- Courses
INSERT INTO Course VALUES
(201, 'Database Systems', 4, 101),
(202, 'Linear Algebra', 3, 102),
(203, 'Quantum Mechanics', 4, 103),
(204, 'Operating Systems', 4, 101),
(205, 'Calculus', 3, 102);

SELECT * FROM Course;

-- Enrollments
INSERT INTO Enrollment VALUES
(1, 1, 201, 'A', '2024-01-15'),
(2, 2, 201, 'B', '2024-01-15'),
(3, 3, 202, 'A', '2024-01-18'),
(4, 4, 203, 'C', '2024-01-20'),
(5, 5, 204, 'B', '2024-01-22'),
(6, 6, 205, 'A', '2024-01-23'),
(7, 7, 202, 'B', '2024-01-24'),
(8, 8, 203, 'A', '2024-01-25'),
(9, 9, 204, 'C', '2024-01-26'),
(10, 10, 205, 'A', '2024-01-27'),
(11, 1, 202, 'B', '2024-02-01'),
(12, 3, 204, 'A', '2024-02-02'),
(13, 2, 205, 'C', '2024-02-03'),
(14, 6, 201, 'A', '2024-02-04'),
(15, 4, 204, 'B', '2024-02-05');

SELECT * FROM Enrollment;

-- SQL Analytics Queries                 I wrote different types of SQL queries
-- Basic Queries                 

-- 1. Total number of students
SELECT COUNT(student_id) AS total_students FROM Student;

-- 2. Total enrollments
SELECT COUNT(*) AS total_enrollments FROM Enrollment;

-- 3. Highest credit course
SELECT * FROM Course ORDER BY credits DESC LIMIT 1;

SELECT * FROM Enrollment;
SELECT * FROM Course;

-- 4. Most enrolled course
SELECT c.course_name, COUNT(*) AS enrollments
FROM Enrollment e
JOIN Course c ON e.course_id = c.course_id
GROUP BY c.course_id
ORDER BY enrollments DESC;

-- 5. Top 3 courses by enrollment
SELECT c.course_name, COUNT(*) AS enrollments
FROM Enrollment e
JOIN Course c ON e.course_id = c.course_id
GROUP BY c.course_id
ORDER BY enrollments DESC LIMIT 3;

-- Intermediate Queries
SELECT * FROM Student;

-- 6. Enrollment distribution by year of birth
SELECT YEAR(dob) AS birth_year, COUNT(*) AS count
FROM Student
GROUP BY birth_year;

-- 7. Department-wise student count
SELECT i.department, COUNT(DISTINCT e.student_id) AS student_count
FROM Enrollment e
JOIN Course c ON e.course_id = c.course_id
JOIN Instructor i ON c.instructor_id = i.instructor_id
GROUP BY i.department;

-- 8. Daily average students per course
SELECT enrollment_date, AVG(student_count) AS avg_students
FROM (
  SELECT enrollment_date, course_id, COUNT(student_id) AS student_count
  FROM Enrollment
  GROUP BY enrollment_date, course_id
) AS sub
GROUP BY enrollment_date;

-- 9. Top 3 students by GPA
SELECT s.name, 
       AVG(CASE 
           WHEN e.grade = 'A' THEN 4
           WHEN e.grade = 'B' THEN 3
           WHEN e.grade = 'C' THEN 2
           WHEN e.grade = 'D' THEN 1
           ELSE 0 END) AS GPA
FROM Enrollment e
JOIN Student s ON e.student_id = s.student_id
GROUP BY s.student_id
ORDER BY GPA DESC LIMIT 3;

-- Advanced Queries

-- 10. % contribution of each course to total enrollments
SELECT c.course_name,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM Enrollment), 2) AS percentage
FROM Enrollment e
JOIN Course c ON e.course_id = c.course_id
GROUP BY c.course_id;

-- 11. Cumulative enrollments over time
SELECT enrollment_date, COUNT(*) AS daily_enrollments,
       SUM(COUNT(*)) OVER (ORDER BY enrollment_date) AS cumulative_enrollments
FROM Enrollment
GROUP BY enrollment_date;

-- 12. Top 3 students by grade per course
SELECT course_name, student, grade
FROM (
    SELECT c.course_name, s.name AS student, e.grade,
           RANK() OVER (PARTITION BY c.course_name ORDER BY 
               CASE e.grade
                   WHEN 'A' THEN 4
                   WHEN 'B' THEN 3
                   WHEN 'C' THEN 2
                   WHEN 'D' THEN 1
                   ELSE 0 END DESC) AS rnk
    FROM Enrollment e
    JOIN Student s ON e.student_id = s.student_id
    JOIN Course c ON e.course_id = c.course_id
) AS ranked
WHERE rnk <= 3;


-- "Through this project, I learned:
-- How to design a normalized relational database
-- How to use SQL functions like JOIN, GROUP BY, CASE, and WINDOW FUNCTIONS
-- How to analyze academic data and turn it into useful insights"

-- Sir, the purpose of this project is to demonstrate how a real-life academic system can be built 
-- using only SQL, and how such data can be analyzed to help institutions make data-driven decisions."












-- Round use for number of decimal after point
-- From (Table to get Base data)
-- Where (Filters the Base data)
-- Group By (Aggregate the Base Data)
-- Having (Filters the Aggregate Data)
-- Select (Returns the Final Data)
-- Order By: (Sorts the Final Data)
-- Limit: (Limits the Data to a Row Count)