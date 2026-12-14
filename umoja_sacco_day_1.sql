create schema umoja_sacco;

set search_path to umoja_sacco;

show search_path;


drop table if exists branches;
drop table if exists staff;
drop table if exists members;
drop table if exists loan_products;
drop table if exists loans;
drop table if exists repayments;
drop table if exists savings_transactions;

create table branches(
	branch_id int primary key,
	branch_name varchar(50) not null,
	town varchar(30) not null,
	opened_date date not null,
	manager_id int not null
);

create table staff(
	staff_id int primary key,
	first_name varchar(50) not null,
	last_name varchar(50) not null,
	role varchar(100) not null,
	branch_id int references  branches(branch_id) on delete cascade,
	manager_id int,
	hire_date date not null,
	salary decimal(10, 2) not null,
	email varchar(100) not null unique
);

create table members(
	member_id int primary key,
	first_name varchar(50) not null,
	last_name varchar(50) not null,
	gender varchar(6) not null,
	date_of_birth date,
	phone varchar(15) unique not null,
	email varchar(100) unique not null check(email = lower(email)),
	branch_id int not null references branches(branch_id) on delete cascade,
	join_date date not null,
	referred_by int
);


create table loan_products(
	product_id int primary key,
	product_name varchar(50) not null,
	annual_interest decimal(5, 2),
	max_term_months int check(max_term_months >= 6)
);

create table loans(
	loan_id int primary key,
	member_id int not null references members(member_id) on delete cascade,
	product_id int not null references loan_products(product_id) on delete cascade,
	officer_id int not null references staff(staff_id) on delete cascade,
	principal decimal(10, 2) not null check(principal > 0),
	interest_rate decimal(5,2) not null check (interest_rate > 0),
	term_months int not null check(term_months >0),
	applied_date date not null,
	disbursed_date date default null,
	status varchar(30) not null	
);

create table repayments(
	repayment_id int primary key,
	loan_id int references loans(loan_id) on delete cascade,
	payment_date date not null,
	amount decimal(10,2) not null check(amount > 0),
	channel varchar(30) not null
);

create table savings_transactions(
	txn_id int primary key,
	member_id int not null references members(member_id) on delete cascade,
	txn_date date not null,
	txn_type varchar(30) not null,
	amount decimal(10,2) not null check(amount > 0)
);


select * from umoja_sacco.branches b;
select * from umoja_sacco.staff s;
select * from umoja_sacco.members m;
select * from umoja_sacco.loan_products lp;
select * from umoja_sacco.loans l;
select * from umoja_sacco.repayments r;
select * from umoja_sacco.savings_transactions st;

-- Tracking Record
select count(*) as rows_branches from branches b
union
select count(*) as rows_staff from staff s 
union
select count(*) as rows_members from members m 
union
select count(*) as rows_loan_products from loan_products lp 
union
select count(*) as rows_loans from loans l 
union
select count(*) as rows_repayments from repayments r 
union
select count(*) as rows_savings from savings_transactions st;

--List every branch, tow and date of opening desc
select
	b.branch_name,
	b.town,
	b.opened_date 
from umoja_sacco.branches b
order by b.opened_date desc;

--Loan products with rate 12% and more, highest rate first
select
	lp.product_name,
	lp.annual_interest_rate
from umoja_sacco.loan_products lp 
where lp.annual_interest_rate > 12
order by annual_interest_rate desc;

alter table loan_products 
drop column annual_interest;

--List first_name, last_name, and phone number where last_name = 'Otieno'
select 
	m.first_name,
	m.last_name,
	m.phone 
from umoja_sacco.members m 
where m.last_name = 'Otieno';

--Payment Channels used in loan repayments
select
	distinct r.channel
from umoja_sacco.repayments r;

--OR
select
	r.channel
from umoja_sacco.repayments r 
group by r.channel;

--Show the 5 biggest loans (loan_id, member_id, principal), if the 5th row is really the 5th biggest loan

select
	loan_id,
	member_id,
	principal
from umoja_sacco.loans l 
order by l.principal desc 
limit 5;

--Pending or Defaulted loans worth 300000 or more, show loan_id, member_id, principal, status...biggest first

select
	l.loan_id,
	l.member_id,
	l.principal,
	l.status 
	from umoja_sacco.loans l 
	where status in('Pending', 'Defaulted') and l.principal >= 300000
	order by l.principal desc;

--staff members working at the hq(have no branch), show their id, name, role, and manager_id

select
	s.staff_id,
	s.first_name || ' ' || s.last_name as staff_name,
	s."role",
	s.manager_id 
from umoja_sacco.staff s 
where s.branch_id is null;

--How many males and females are in the sacco
select 
	m.gender, 
	count(*) as total_per_gender
from umoja_sacco.members m
group by m.gender;

--Members per branch, many members first

select
	m.branch_id,
	count(*) as total_members
from umoja_sacco.members m
group by m.branch_id
order by total_members desc;

--For each loan show: number of loans and total principal

select 
	l.status as loan_status,
	count(*) as number_of_loans,
	SUM(l.principal) as total_principal
from umoja_sacco.loans l 
group by l.status
order by number_of_loans, total_principal desc;

--For each product_id show the number of loans and the average formatted to 2 decimal places

select 
	lp.product_id,
	count(l.product_id) as number_of_loans,
	round(avg(l.principal), 2) as avg_principal
from umoja_sacco.loans l
right join umoja_sacco.loan_products lp 
on l.product_id = lp.product_id
group by lp.product_id
having count(l.product_id ) > 1
order by avg_principal;

--payment channel: number of payments, total paid from highest to lowest

select
	r.channel,
	count(*) as total_channel_payments,
	sum(r.amount) as amount_paid
from umoja_sacco.repayments r
group by r.channel
order by amount_paid  desc;

--Loan officers that have handled more thanm 45 loans

select 
	l.officer_id,
	count(*) as loans_handled
from umoja_sacco.loans l
group by l.officer_id
having count(*) > 45
order by loans_handled;

-- Members with 3 or more loans

select 
	l.member_id,
	count(loan_id) as numeber_of_loans_taken
from umoja_sacco.loans l
group by l.member_id
having count(loan_id) >= 3;

--total withdrawals, total deposits, and number of transactions
select
	st.txn_type as transaction,
	sum(st.amount) as total_amount,
	count(*) as number_of_transactions
from umoja_sacco.savings_transactions st
group by st.txn_type;

--List every loan with the member's full name and the product name. Show loan_id, member name,
--product name, principal and status, in loan_id order.

select 
	l.loan_id,
	m.first_name  || ' ' || m.last_name as member_name,
	lp.product_name,
	l.principal,
	l.status 
from loans l
join umoja_sacco.members m 
	on l.member_id = m.member_id 
join umoja_sacco.loan_products lp 
	on l.product_id = lp.product_id
order by l.loan_id;

--every branch with its number of members, including those without members biggest first
select 
	b.branch_id,
	b.branch_name,
	count(m.member_id ) as total_members
from umoja_sacco.branches b 
left join umoja_sacco.members m 
	on b.branch_id = m.branch_id
group by b.branch_id
order by total_members desc;

--Every loan product and the number of times used including that has never been used

select 
	lp.product_id,
	count(l.loan_id) as number_of_times
from umoja_sacco.loan_products lp 
left join umoja_sacco.loans l 
	on lp.product_id = l.product_id 
group by lp.product_id
order by number_of_times desc;

--members who have never taken a loan: member id, name, number

select 
	m.member_id,
	m.first_name || ' ' || m.last_name as name
from umoja_sacco.members m 
left join umoja_sacco.loans l 
	on m.member_id = l.member_id 
where l.principal is null or l.principal = 0
order by l.member_id;

-- loan officer name, with their branch name, number of loans handled, most handled first

select 
	s.first_name || ' ' || s.last_name as staff_name,
	b.branch_name,
	count(l.loan_id) as number_of_loans_handled
from umoja_sacco.staff s 
left join umoja_sacco.branches b
	on s.branch_id = b.branch_id
join umoja_sacco.loans l 
	on s.staff_id = l.officer_id
group by s.first_name, s.last_name, b.branch_name
order by number_of_loans_handled desc;

--Every loan product and the number of times used including that has never been used using a right
select 
	lp.product_id,
	lp.product_name,
	count(l.product_id) as number_of_times_used
from umoja_sacco.loans l 
right join umoja_sacco.loan_products lp 
on l.product_id = lp.product_id
group by lp.product_id
order by number_of_times_used desc;

--Use a FULL OUTER JOIN between branches and members to show only the rows that have no
--partner on one side or the other.

select
	*
from umoja_sacco.members m  
full join umoja_sacco.branches b
on b.branch_id = m.member_id;

--list every staff member, their role, their manager, manager's role. include the CEO who has no manager

select 
	s.staff_id,
	m.manager_id,
	m."role" as manager_role,
	s."role" as staff_role
from umoja_sacco.staff s
left join umoja_sacco.staff m 
	on m.manager_id  = s.manager_id 
		and s.staff_id  = m.staff_id 
--group by s.staff_id, m.manager_id, manager_role 
order by s.staff_id;

--members who have referred most people: referer's id, name, number of people referred, most referred

select 
	m.member_id,
	m.first_name || ' ' || m.last_name as member_name,
	count(r.referred_by) as total_referred
from umoja_sacco.members m
join umoja_sacco.members r
	on  m.member_id  = r.referred_by 
group by m.member_id, member_name
order by total_referred desc;

--Total amount repaid through each branch. 
--Follow the chain repayments -> loans -> members -> branches
select 
	b.branch_name,
	sum(r.amount) as amount_repaid
from umoja_sacco.repayments r
join umoja_sacco.loans l 
	on r.loan_id = l.loan_id
join umoja_sacco.members m 
	on l.member_id = m.member_id
join umoja_sacco.branches b 
	on m.branch_id = b.branch_id
group by b.branch_name
order by amount_repaid desc;

-- A grid of each branch paired by loan product
select
	b.branch_id ,
	b.branch_name,
	lp.product_id,
	lp.product_name, 
	lp.annual_interest_rate,
	lp.max_term_months 
from umoja_sacco.branches b 
cross join umoja_sacco.loan_products lp;

--Staff are paid in grades, so many share the same salary. Find every pair of staff with the same role
--and the same salary, showing each pair only once. How many pairs are there in total, and per role?
select 
	s.salary,
	count(*) as number_in_salary_bracket
from umoja_sacco.staff s 
group by s.salary
order by number_in_salary_bracket;

-- Build one contact list of everyone at the SACCO: staff and members, with full name, email and a
--column saying "Staff" or "Member". How many rows

select 
	m.first_name || ' ' || m.last_name  as full_name,
	m.email,
	'Member' as member_type
from umoja_sacco.members m 
union
select
	s.first_name || ' ' || s.last_name  as full_name,
	s.email,
	'Staff' as member_type
from umoja_sacco.staff s;

-- Members who have taken a loan and saved money
select 
	l.member_id
from umoja_sacco.loans l
where l.member_id  in (select member_id from savings_transactions st)
union
select 
	st.member_id 
from umoja_sacco.savings_transactions st
where  st.member_id in (select member_id from loans);

--OR

select 
	l.member_id
from umoja_sacco.loans l
intersect
select 
	st.member_id 
from umoja_sacco.savings_transactions st;

--members who have saved but have never borrowed

select 
	st.member_id
from umoja_sacco.savings_transactions st 
except 
select 
	l.member_id
from umoja_sacco.loans l;

--Run SELECT branch_id FROM members UNION SELECT branch_id FROM staff and then the same with
--UNION ALL. How many rows does each give, and why are they so different?

SELECT branch_id FROM members 
UNION 
SELECT branch_id FROM staff; --returns 9 rows

select branch_id from members m
union all
select branch_id from staff s; -- return 642 rows

--For each member show: a display name made of the first name and the last name in capitals ("John
--OWINO"), their initials ("JO"), and the number of letters in their full name without the space.

select 
	initcap(m.first_name) || ' ' || upper(m.last_name) as full_name,
	upper(left(m.first_name, 1)) || upper(left(m.last_name, 1)) as initials,
	length(trim(m.first_name)) + length(trim(m.last_name)) as len_name
from umoja_sacco.members m;

--Mobile numbers start with a 4-digit prefix, such as 0712. Which prefixes are most common among
--members? Show the top 5

select 
	left(m.phone, 4) as phone_prefix,
	count(left(m.phone, 4)) as times_used
from members m
group by phone_prefix 
order by times_used desc 
limit 5;

--Show the 5 oldest members with their date of birth and their age today (30 September 2026). Then
--count how many members are under 30.

select 
	m.first_name || ' ' || m.last_name as full_name,
	m.date_of_birth as dob,
	extract(year from to_date('2026-09-30', 'YYYY-mm-dd')) - extract(year from m.date_of_birth) as age
from umoja_sacco.members m
group by full_name, dob
order by dob;

select 
	count(*) as total_members_under_thirty
from umoja_sacco.members m 
where extract(year from to_date('2026-09-30', 'YYYY-mm-dd')) - extract(year from m.date_of_birth) <= 30;

--How many new members joined each year?
select 
	extract(year from m.join_date) as join_year,
	count(*) as total_members
from umoja_sacco.members m
group by join_year
order by join_year desc;

--For 2025 only, show each month (as YYYY-MM), the number of loans paid out and the total amount
--paid out.****************

select 
	to_char(l.disbursed_date, 'YYYY-MM' ) as month_date,
	count(*) as loans_paid_out,
	sum(l.principal ) as amount_paid_out
from umoja_sacco.loans l
where extract(year from l.disbursed_date) = 2025 and disbursed_date is not null
group by month_date
order by month_date;

--How many days does it take from applying for a loan to receiving the money? Show the average (1
--decimal), shortest and longest wait for each product.

select
	l.product_id,
	max(l.disbursed_date - l.applied_date ) as max_wait_duration,
	min(l.disbursed_date - l.applied_date) as min_wait_duration,
	round(avg(l.disbursed_date - l.applied_date), 1) as avg_wait_duration
from umoja_sacco.loans l
group by l.product_id;

--On which day of the week are the most repayments made?

select 
	to_char(r.payment_date, 'Day') as week_day,
	sum(r.amount) as amount_repaid,
	count(*) as number_of_repayments
from umoja_sacco.repayments r
group by week_day
order by number_of_repayments desc;


--Which staff have worked at the SACCO for at least 8 years (by 30 September 2026)? Show name,
--hire date and completed years, longest-serving first.

select 
	s.first_name || ' ' || s.last_name as name,
	s."role",
	s.hire_date,
	extract(year from to_date('2026-09-30', 'YYYY-MM-DD')) - extract(year from hire_date) as completed_years
from umoja_sacco.staff s
where (extract(year from to_date('2026-09-30', 'YYYY-MM-DD')) - extract(year from hire_date)) >= 8
order by completed_years desc, name;

--For each branch, show the number of members, the number of loans and the total principal paid
--out (leave Pending loans out of the total). Include Thika. Biggest total first. Careful: check your
--member counts against question C2

select 
	b.branch_name,
	count(distinct m.member_id) as total_members,
	count(l.loan_id ) as number_of_loans,
	sum(case when l.status <> 'Pending' then l.principal else 0 end ) as total_principal_paid_out
from umoja_sacco.branches b 
left join umoja_sacco.members m
	on b.branch_id = m.branch_id
left join umoja_sacco. loans l
	on m.member_id = l.member_id
group by b.branch_name
order by  total_principal_paid_out desc;

--For each loan product show: number of loans, number of different borrowers, average principal
--(whole shillings), number of defaulted loans and the default rate as a percentage (1 decimal).
--Include the unused product. Highest default rate first.

select 
	lp.product_id,
	lp.product_name,
	count(l.loan_id) as number_of_loans,
	count(distinct l.member_id) as total_members,
	round(avg(l.principal), 0) as average_principal,
	sum(case when l.status = 'Defaulted' then 1 else 0 end) as defaulted,
	round(100 * sum(case when l.status = 'Defaulted' then 1 else 0 end) / nullif(count(l.loan_id), 0), 1) as perc_default_rate	
from umoja_sacco.loan_products lp
left join umoja_sacco.loans l 
	on l.product_id  = lp.product_id
group by lp.product_id, lp.product_name
order by perc_default_rate desc nulls last;

--List members who joined in 2026 but have not saved anything yet, with their join date and branch
--name, earliest first.

select 
	m.member_id,
	m.first_name || ' ' || m.last_name  as full_name,
	b.branch_name
from umoja_sacco.members m 
join umoja_sacco.branches b 
	on m.branch_id = b.branch_id 
left join umoja_sacco.savings_transactions st 
	on m.member_id = st.member_id
where extract( year from m.join_date) = 2026
group by m.member_id, full_name, b.branch_name 
having sum(st.amount) is null
order by m.join_date;

--For Active loans, show the 5 with the largest outstanding balance: loan_id, member name, total due
--(rounded to whole shillings), amount repaid so far, and balance

select 
	l.loan_id,
	m.first_name || ' ' || m.last_name as member_name,
	round(l.principal + ((l.interest_rate * l.principal * l.term_months) / (100 * 12)), 0) as total_due,
	sum(r.amount) as amount_repaid,
	round(l.principal + ((l.interest_rate * l.principal * l.term_months) / (100 * 12)), 0) - sum(r.amount) as balance
from umoja_sacco.loans l 
join umoja_sacco.members m 
	on l.member_id = m.member_id
join umoja_sacco.repayments r 
	on l.loan_id = r.loan_id
group by l.loan_id, member_name
order by balance desc
limit 5;

--For each branch, show the branch manager's name, their salary and how many staff report directly
--to them. Largest team first.

select 
	b.branch_id,
	b.branch_name,
	s2.first_name || ' ' || s2.last_name as manager_name,
	s2.salary,
	count(s.staff_id) as number_of_staff
from umoja_sacco.branches b
left join umoja_sacco.staff s
	on b.branch_id = s.branch_id
join umoja_sacco.staff s2 
	on s.manager_id = s2.staff_id
where s2."role" = 'Branch Manager'
group by b.branch_id, b.branch_name, manager_name, s2.salary, s2.role
order by b.branch_id;