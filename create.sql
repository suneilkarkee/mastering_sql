CREATE TABLE employee (
    -- 1. Primary Key + Auto Increment
    emp_id SERIAL PRIMARY KEY,             

    -- 2. Name and Email
    name VARCHAR(50) NOT NULL,             
    email VARCHAR(100) UNIQUE,            

    -- 3. Salary and Bonus with CHECK and DEFAULT
    salary DECIMAL(10,2) CHECK (salary > 0),  
    bonus DECIMAL(10,2) DEFAULT 0,            

    -- 4. Hire Date with Defaultfgf
    -- test comment
    hire_date DATE DEFAULT CURRENT_DATE,      

    -- 5. Active Status with Default
    is_active BOOLEAN DEFAULT TRUE,          

    -- 6. Department Foreign Key
    dept_id INT REFERENCES departments(id) ON DELETE SET NULL,  

    -- 7. Generated Column for Total Compensation
    total_compensation NUMERIC GENERATED ALWAYS AS (salary + bonus) STORED
);
print('Employee table created successfully with constraints and generated column.');