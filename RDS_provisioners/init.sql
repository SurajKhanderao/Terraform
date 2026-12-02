CREATE DATABASE devops_db;

USE devops_db;

CREATE TABLE employees (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(100),
    salary INT
);

INSERT INTO employees (name, role, salary)
VALUES
('Suraj', 'DevOps Engineer', 800000),
('Rahul', 'Cloud Engineer', 700000),
('Amit', 'Software Engineer', 600000);

SELECT * FROM employees;