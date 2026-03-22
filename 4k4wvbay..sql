
CREATE TABLE Faculties3
(
   Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
   Name NVARCHAR(100) NOT NULL UNIQUE CHECK(Name <> '')
);


CREATE TABLE Departments3
(
   Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
   Financing MONEY NOT NULL  DEFAULT 0 CHECK(Financing > 0),
   Name NVARCHAR(100) NOT NULL UNIQUE CHECK(Name <> ''),
   FacultyId INT NOT NULL

   FOREIGN KEY (FacultyId) REFERENCES Faculties3(Id)
);



CREATE TABLE Groups3 
(
   Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
   Name NVARCHAR(10) NOT NULL UNIQUE CHECK(Name <> ''),
   Year INT NOT NULL CHECK(Year BETWEEN 1 AND 5),
   DepartmentId INT NOT NULL

   FOREIGN KEY(DepartmentId) REFERENCES Departments3(Id)
);

 
CREATE TABLE Subjects3 
(
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Name NVARCHAR(100) UNIQUE CHECK(Name <> ''),
);


CREATE TABLE Teachers3
(
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Name NVARCHAR(MAX) NOT NULL CHECK(Name <> ''),
    Salary MONEY NOT NULL  CHECK(Salary >= 0),
    Surname NVARCHAR(MAX) NOT NULL CHECK(Surname <> '')
);



CREATE TABLE Lectures3 
(
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DayOfWeek INT NOT NULL CHECK(DayOfWeek BETWEEN 1 AND 7),
    LectureRoom NVARCHAR(MAX) NOT NULL CHECK(LectureRoom <> ''),
    SubjectId INT NOT NULL,
    TeacherId INT NOT NULL,

    FOREIGN KEY(SubjectId) REFERENCES Subjects3(Id),
    FOREIGN KEY(TeacherId) REFERENCES Teachers3(Id)
);


CREATE TABLE GroupsLectures3
(
     Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
     GroupId INT NOT NULL,
     LectureId INT NOT NULL,

     FOREIGN KEY(GroupId) REFERENCES Groups3(Id),
     FOREIGN KEY(LectureId) REFERENCES Lectures3(Id)
);


INSERT INTO Faculties3(Name)
VALUES
('Computer Science'),
('Mathematics');


INSERT INTO Departments3(Name, Financing, FacultyId)
VALUES
('Software Development', 60000, 1),
('Applied Mathematics', 80000, 2);


INSERT INTO Subjects3(Name)
VALUES
('C++'),
('Databases'),
('Python'),
('Algorithms');



INSERT INTO Teachers3(Name, Surname, Salary)
VALUES
('Dave', 'McQueen', 5000),
('Jack', 'Underhill', 5500),
('Alisa', 'Smith', 4000);


INSERT INTO Groups3(Name, Year, DepartmentId)
VALUES
('P104', 1, 1),
('P108', 2, 1),
('M203', 3, 2);


INSERT INTO Lectures3(DayOfWeek, LectureRoom, SubjectId, TeacherId)
VALUES
(1, 'D201', 1, 1),
(2, 'D202', 2, 1),
(3, 'D201', 3, 2),
(4, 'D203', 2, 2),
(5, 'D201', 4, 3);


INSERT INTO GroupsLectures3(GroupId, LectureId)
VALUES
(1,1),
(1,2),
(2,3),
(2,4),
(3,5);




--1
SELECT COUNT(DISTINCT T.Id) AS [Кол-во преподавателей кафедры  «Software Development»]
FROM Teachers3 T
JOIN Lectures3 L ON L.TeacherId = T.Id
JOIN GroupsLectures3 GL ON GL.LectureId = L.Id
JOIN Groups3 G ON G.Id = GL.GroupId
JOIN Departments3 D ON D.Id = G.DepartmentId
WHERE D.Name = 'Software Development';

--2
SELECT COUNT(DISTINCT L.Id) AS [Кол-во лекций, которые читает «Dave McQueen»]
FROM Lectures3 L
JOIN Teachers3 T ON T.Id = L.TeacherId
WHERE T.Name = 'Dave' AND T.Surname = 'McQueen';

--3
SELECT COUNT(*) AS [Кол-во занятий, кот. проводятся в аудитории «D201»]
FROM Lectures3
WHERE LectureRoom = 'D201';

--4
SELECT LectureRoom, COUNT(*) AS [Кол-во лекций]
FROM Lectures3
Group BY LectureRoom;

--5
SELECT COUNT(DISTINCT G.Id) AS [Кол-во студентов у преподавателя Jack Underhill]
FROM Teachers3 T
JOIN Lectures3 L ON L.TeacherId = T.Id
JOIN GroupsLectures3 GL ON GL.LectureId = L.Id
JOIN Groups3 G ON G.Id = GL.GroupId
WHERE T.Name = 'Jack' AND T.Surname = 'Underhill';

SELECT * FROM Lectures3
SELECT * FROM GroupsLectures3

--6
SELECT AVG(T.Salary) AS [Ср.ставка преподавателей факультета «Computer Science»]
FROM Teachers3 T
JOIN Lectures3 L ON L.TeacherId = T.Id 
JOIN GroupsLectures3 GL ON GL.LectureId = L.Id
JOIN Groups3 G ON G.Id = GL.GroupId
JOIN Departments3 D ON D.Id = G.DepartmentId
JOIN Faculties3 F ON F.Id = D.FacultyId
WHERE F.Name = 'Computer Science';

--7
SELECT AVG(Financing) AS [Ср.фонд финансирования кафедр]
FROM Departments3

--8
SELECT 
    T.Name + ' ' + T.Surname AS [полное имя преподавателя],
    COUNT(DISTINCT L.SubjectId) AS [кол-во предметов]
FROM Teachers3 T
LEFT JOIN Lectures3 L ON L.TeacherId = T.Id
GROUP BY T.Name, T.Surname;

--9
SELECT DayOfWeek, COUNT(*) AS [кол-во лекций по дням]
FROM Lectures3
GROUP BY DayOfWeek;

--10
SELECT 
    L.LectureRoom,
    COUNT(DISTINCT D.Id) AS [Кол-во кафедр]
FROM Lectures3 L
JOIN GroupsLectures3 GL ON GL.LectureId = L.Id
JOIN Groups3 G ON G.Id = GL.GroupId
JOIN Departments3 D ON D.Id = G.DepartmentId
GROUP BY L.LectureRoom;

--11
SELECT F.Name, COUNT(L.SubjectId) AS [Кол-во предметов]
FROM Faculties3 F
JOIN Departments3 D ON D.FacultyId = F.Id
JOIN Groups3 G ON G.DepartmentId = D.Id
JOIN GroupsLectures3 GL ON GL.GroupId = G.Id
JOIN Lectures3 L ON L.Id = GL.LectureId
GROUP BY F.Name;

--12
SELECT 
    T.Name + ' ' + T.Surname AS [Преподаватель],
    L.LectureRoom,
    COUNT(*) AS [кол-во лекций]
FROM Lectures3 L
JOIN Teachers3 T ON T.Id = L.TeacherId
GROUP BY T.Name, T.Surname, L.LectureRoom;
