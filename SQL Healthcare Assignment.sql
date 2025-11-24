-- 1. Retrieve the list of all male patients who were born after 1990, including their patient ID, first name, last name, and date of birth.

select "PatientID", "FirstName", "LastName", "Gender", "DateOfBirth"
from patients
where "DateOfBirth" > '1989-12-31'
      and "Gender" ='M';

-- 2. Produce a report showing the ten most recent appointments in the system, ordered from the newest to the oldest.

select *
from appointments 
order by "AppointmentDate" desc 
limit 10;

-- 3. Generate a report that shows all appointments along with the full names of the patients and doctors involved.

select a."AppointmentID",
       a."AppointmentDate",
       p."PatientID",
       concat(p."FirstName", ' ', p."LastName") as PatientName,
       d."DoctorID",
       concat(d."FirstName", ' ', d."LastName") as DoctorName,
       a."Status"
 from appointments a
 join patients p on a."PatientID" = p."PatientID"
 join doctors d on a."DoctorID" = d."DoctorID";

-- 4. Prepare a list that shows all patients together with any treatments they have received, ensuring that patients without treatments also appear in the results.

select p."PatientID",
       concat(p."FirstName", ' ', p."LastName") as PatientName,
       a."AppointmentID",
       a."AppointmentDate",
       t."TreatmentID",
       t."TreatmentType"
from patients p 
left join appointments a on p."PatientID" = a."PatientID"
left join treatments t on a."AppointmentID" = t."AppointmentID";

-- 5. Identify any treatments recorded in the system that do not have a matching appointment.

select *
from treatments
where "AppointmentID" = null;

-- 6. Create a summary that shows how many appointments each doctor has handled, ordered from the highest to the lowest count.

select a."DoctorID",
       concat(d."FirstName", ' ', d."LastName") as doctor_name,
       count("AppointmentID") as total_appointments
from appointments a
join doctors d on a."DoctorID" = d."DoctorID" 
group by a."DoctorID", doctor_name
order by total_appointments desc;

-- 7. Produce a list of doctors who have handled more than twenty appointments, showing their doctor ID, specialization, and total appointment count.

select d."DoctorID",
       concat(d."FirstName", ' ', d."LastName") as doctor_name,
       d."Specialization",
       count(a."AppointmentID") as total_appointments
from doctors d
join appointments a on d."DoctorID" = a."DoctorID"
group by d."DoctorID", doctor_name, d."Specialization"
having count(a."AppointmentID") > 20;

-- 8. Retrieve the details of all patients who have had appointments with doctors whose specialization is “Cardiology.”

select p.*,
       a."AppointmentID",
       d."DoctorID",
       concat(d."FirstName", ' ', d."LastName") as doctor_name
from patients p
join appointments a on p."PatientID" = a."PatientID"
join doctors d on a."DoctorID" = d."DoctorID"
where d."Specialization" = 'Cardiology';

-- 9. Produce a list of patients who have at least one bill that remains unpaid.

select p."PatientID",
       concat(p."FirstName", ' ', p."LastName") as patient_name,
       b."BillID",
       b."OutstandingAmount" 
from patients p
join admissions ad on p."PatientID" = ad."PatientID"
join bills b on ad."AdmissionID" = b."AdmissionID"
where b."OutstandingAmount" > 0;

-- 10. Retrieve all bills whose total amount is higher than the average total amount for all bills in the system.

select b."BillID",
       b."TotalAmount"
from bills b 
where b."TotalAmount" > (select AVG(b."TotalAmount") as average_amount
                              from bills b 
);

-- 11. For each patient in the database, identify their most recent appointment and list it along with the patient’s ID.

select p."PatientID",
       a."AppointmentID",
       min(a."AppointmentDate") as latest_appointment
from patients p
join appointments a on p."PatientID" = a."PatientID"
group by p."PatientID", a."AppointmentID";

-- 12. For every appointment in the system, assign a sequence number that ranks each patient’s from most recent to oldest.

select p."PatientID",
       concat(p."FirstName", ' ', p."LastName") as patient_name,
       a."AppointmentID",
       row_number() over(partition by a."PatientID"
                   order by a."AppointmentID" desc) as appointment_number
from patients p
join appointments a on p."PatientID" = a."PatientID";

-- 13. Generate a report showing the number of appointments per day for October 2021, including a running total across the month.

with daily_rank as (select a."AppointmentDate",
                count(*) as daily_appointments
                from appointments a
                where a."AppointmentDate" >= '2021-10-01'
                      and a."AppointmentDate" <= '2021-10-31'
                group by a."AppointmentDate"
)
select "AppointmentDate",
       daily_appointments,
       sum(daily_appointments) over(order by "AppointmentDate" asc) as running_total
from daily_rank
order by "AppointmentDate";

-- 14. Using a temporary query structure, calculate the average, minimum, and maximum total bill amount, and then return these values in a single result set.

with stats as (select avg("TotalAmount") as avg_bill_amount,
                      min("TotalAmount") as lowest_bill_amount,
                      max("TotalAmount") as highest_bill_amount
               from bills
)
select *
from stats;

-- 15. Build a query that identifies all patients who currently have an outstanding balance, based on information from admissions and billing records.

select p."PatientID",
       concat(p."FirstName", ' ', p."LastName") as patient_name,
       a."AdmissionID",
       b."OutstandingAmount"
from patients p
left join admissions a on p."PatientID" = a."PatientID"
left join bills b on a."AdmissionID" = b."AdmissionID"; 

-- 16. Create a query that generates all dates from January 1 to January 15, 2021, and show how many appointments occurred on each of those dates.

select "AppointmentDate",
       count(*) as total_appointments
from appointments a 
where "AppointmentDate" >= '2021-01-01'
      and "AppointmentDate" <= '2021-01-15'
group by "AppointmentDate";

-- 17. Add a new patient record to the Patients table, providing appropriate information for all required fields.

insert into patients("PatientID", "FirstName", "LastName", "Gender", "DateOfBirth", "Email", "PhoneNumber")
values('P1001', 'Rebecca', 'Jones', 'F', '1980-03-21', 'rebeccajones@example.com', '555-232322');

-- 18. Modify the appointments table so that any appointment with a NULL status is updated to show “Scheduled.”

update appointments 
set "Status" = 'Scheduled'
where trim("Status") = ''
      or "Status" isnull;

select * from appointments;
-- 19. Remove all prescription records that belong to appointments marked as “Cancelled.”

delete from prescriptions pr
using appointments a
where pr."AppointmentID" = a."AppointmentID"
      and "Status" = 'Cancelled';

-- 20. Create a stored procedure that adds a new record to the Doctors table.
           -- The procedure should accept the doctor’s ID, first name, last name, specialization, email, and phone number as input parameters.
           -- After creating the procedure, call it using a set of sample doctor details to insert a new doctor into the database.

create or replace procedure add_doctor(p_DoctorID varchar(50),
                                       p_FirstName varchar(50),
                                       p_LastName varchar(50),
                                       p_Specialization varchar(50),
                                       p_Email varchar(50),
                                       p_PhoneNumber varchar(50)
)
language plpgsql
as $$
begin
	insert into doctors("DoctorID", "FirstName", "LastName", "Specialization", "Email", "PhoneNumber")
	values(p_DoctorID, p_FirstName, p_LastName, p_Specialization, p_Email, p_PhoneNumber);
	
	raise notice 'Doctor added successfully';
end;
$$;

-- Add new doctor to database using the procedure
call add_doctor('D1001', 'Mary', 'Martinez', 'Neurology', 'marymartinez@example.com', '555-345677');

-- 21. Create a stored procedure that records a new appointment and automatically performs validation before inserting.
           -- The procedure should accept an appointment ID, patient ID, doctor ID, appointment date, status, and nurse ID.
           -- Inside the procedure, implement the following logic:
                -- * Verify that the patient exists in the Patients table.
                -- * Verify that the doctor exists in the Doctors table.
                -- * If either does not exist, prevent the insertion and return an error message.
                -- * If both exist, insert the appointment into the Appointments table.
           -- After creating the procedure, call it with sample data to demonstrate both a successful and a failed insertion attempt.

create or replace procedure add_appointment(p_AppointmentID varchar(50),
                                            p_PatientID varchar(50),
                                            p_DoctorID varchar(50),
                                            p_AppointmentDate date,
                                            p_Status varchar(50),
                                            p_NurseID varchar(50)
)
language plpgsql
as $$
declare
	patient_exists boolean;
	doctor_exists boolean;
begin
	select exists(
		select 1 from patients 
		where "PatientID" = p_PatientID
	) into patient_exists;

	select exists(
			select 1 from doctors 
			where "DoctorID" = p_DoctorID
		) into doctor_exists;
	
	if not patient_exists then
		raise exception 'Insertion failed. Patient does not exist.';
	end if;
	
	if not doctor_exists then
		raise exception 'Insertion failed. Doctor does not exist.';
	end if;
	
	insert into appointments("AppointmentID", "PatientID", "DoctorID", "AppointmentDate", "Status", "NurseID")
	values(p_AppointmentID, p_PatientID, p_DoctorID, p_AppointmentDate, p_Status, p_NurseID);
	
	raise notice 'Appointment entered successfully!';
end;
$$;

-- Patient and doctor don't exist
call add_appointment('A1001', 'P3000', 'D3000', '2021-12-01', 'Scheduled', 'N3000');
-- Patient and doctor exist
call add_appointment('A1001', 'P0001', 'D0001', '2021-12-01', 'Scheduled', 'N0109');




