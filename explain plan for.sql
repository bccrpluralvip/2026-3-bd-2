explain plan for
select e.last_name, e.first_name, d.department_name
from my_employees e, my_departments d
where e.department_id = d.department_id;
-- create two indexes on the department_id columns of both tables to improve query performance:
CREATE INDEX idx_employees_department_id ON my_employees(department_id);
CREATE INDEX idx_departments_department_id ON my_departments(department_id);
-- the explain plan still shows a full table scan on both tables, which indicates that the optimizer is not using the indexes. This could be due to various reasons such as the size of the tables, the distribution of data, or the selectivity of the join condition.
-- how can i update statistics on the tables to help the optimizer make better decisions about using the indexes?To update statistics on the tables in Oracle SQL, you can use the `DBMS_STATS` package. Here’s how you can update statistics for the "my_employees" and "my_departments" tables:
```sql
BEGIN
   DBMS_STATS.GATHER_TABLE_STATS('usersanpedro25', 'MY_EMPLOYEES');
   DBMS_STATS.GATHER_TABLE_STATS('usersanpedro25', 'MY_DEPARTMENTS');
END;
-- not working yet. what can i do to make the optimizer use the indexes?If updating statistics did not lead to the optimizer using the indexes, there are several other strategies you can consider to encourage the optimizer to utilize the indexes:1. **Check Index Selectivity**: Ensure that the indexes you created are selective enough. If the `department_id` column has a low cardinality (few distinct values), the optimizer may decide that a full table scan is more efficient than using the index. You can check the distinct values in the `department_id` column using a query like:
```sql
SELECT distinct department_id, COUNT(*) FROM my_employees GROUP BY department_id;
-- 2. **Use Hints**: You can provide hints to the optimizer to encourage it to use the indexes. For example, you can use the `INDEX` hint in your query:
-- ```sql
explan plan for
SELECT /*+ INDEX(e idx_employees_department_id) INDEX(d idx_departments_department_id) */ e.last_name, e.first_name, d.department_name
FROM my_employees e, my_departments d
WHERE e.department_id = d.department_id;

-- the hint is not working. what else can i do to make the optimizer use the indexes? can i try to build a bitmap index on the department_id columns of both tables?Yes, you can consider creating bitmap indexes on the `department_id` columns of both tables, especially if the columns have low cardinality (few distinct values). Bitmap indexes can be more efficient for such scenarios, as they can significantly reduce the amount of data that needs to be scanned. Here’s how you can create bitmap indexes on the `department_id` columns of both tables:
create bitmap index idx_employees_department_id on my_employees(department_id);
create bitmap index idx_departments_department_id on my_departments(department_id);
-- question:  will a primary key constraint on the department_id column of the my_departments table affect the performance of the bitmap index?A primary key constraint on the `department_id` column of the `my_departments` table will not negatively affect the performance of the bitmap index. In fact, having a primary key constraint can be beneficial because it ensures that the values in the `department_id` column are unique and not null, which can improve the efficiency of the bitmap index. However, keep in mind that bitmap indexes are generally more suitable for columns with low cardinality and are often used in data warehousing scenarios. If the
-- help me delete the previous indexes and create the bitmap indexes instead:
To delete the previous indexes and create bitmap indexes instead, you can use the following SQL statements:
```sql
-- Drop the previous indexes
DROP INDEX idx_employees_department_id;
DROP INDEX idx_departments_department_id;   
```
--The SQL statement provided is a query that retrieves the last name, first name, and department name of employees from the "employees" and "departments" tables. The query uses a join condition to match employees with their respective departments based on the department_id.

-- use the same statement but with a join condition instead of the WHERE clause:
explain plan for
select e.last_name, e.first_name, d.department_name
from my_employees e, my_departments d
join my_departments d on e.department_id = d.department_id;

-- show execution plan for the query with the join condition:
--To show the execution plan for the query with the join condition, you can use the following SQL statement:
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

insert into my_employees select * from my_employees;
commit;
select count(*) from my_employees;