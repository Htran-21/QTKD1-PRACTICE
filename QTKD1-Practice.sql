create database Training_Management;
use Training_Management;
create table course(
course_id varchar(10) primary key,
course_name varchar(100),
category varchar(100),
start_date date,
end_date date,
fee float
);
create table student(
student_id varchar (10) primary key,
student_full_name varchar (100),
student_email varchar(255) unique,
student_phone varchar (15) unique,
student_dob date,
gender enum ('Male', 'Female', 'Other')
);
create table Enrollment(
enrollment_id int auto_increment primary key, 
student_id varchar (10),
course_id  varchar (10),
enroll_date date, 
enrollment_status enum ('Confirmed', 'Cancelled', 'Pending'),
slot_count integer NOT NULL default 1 check (slot_count >= 1),
foreign key (student_id) references student(student_id),
foreign key (course_id) references course(course_id)
);
create table Payment(
payment_id int auto_increment primary key, 
enrollment_id int,
payment_method Enum ('Credit Card', 'Bank Transfer', 'Cash') ,
payment_amount float,
payment_date date,
payment_status enum('Success','Failed', 'Pending'),
foreign key (enrollment_id) references enrollment(enrollment_id)
);
-- Thêm dữ liệu cho mỗi bảng, tối thiểu mỗi bảng có 5 dữ liệu
insert into course(course_id,course_name,category,start_date,end_date,fee) values
(1, 'Cấp tốc', 'tiếng anh', '2025-01-01', '2025-12-25','2000000'),
(2, 'Căn bản', 'Toán', '2025-02-10', '2025-08-22','600000'),
(3, 'Cơ bản', 'ngữ văn', '2024-01-01', '2024-09-01','70000'),
(4, 'Luyện đề', 'anh ngữ', '2025-02-02', '2025-12-02','400000'),
(5, 'Nâng cao', 'tiếng Pháp', '2025-01-10', '2026-05-10','3000000');
select * from course;

insert into student(student_id,student_full_name,student_email,student_phone,student_dob,gender) values
(1, 'Nguyễn Văn A', 'anguyen@gmail.com', '0978345678', '2007-01-13','female'),
(2, 'Nguyễn Văn B', 'bnguyen@gmail.com', '0987323678', '2007-12-21','male'),
(3, 'Nguyễn Văn C', 'cnguyen@gmail.com', '0954735678', '2007-05-12','male'),
(4, 'Nguyễn Văn D', 'dnguyen@gmail.com', '0978318532', '2007-11-07','other'),
(5, 'Nguyễn Văn E', 'enguyen@gmail.com', '0634827351', '2007-04-09','male');
select * from student;

insert into Enrollment(student_id, course_id, enroll_date, enrollment_status, slot_count) values
(1, 1, '2025-01-05', 'Confirmed', 1),
(2, 2, '2025-01-10', 'Confirmed', 2),
(3, 3, '2025-01-12', 'Pending', 4),
(4, 4, '2025-02-20', 'Cancelled', 3),
(5, 5, '2025-03-01', 'Confirmed', 2);
select * from Enrollment;

insert into Payment(enrollment_id, payment_method, payment_amount, payment_date, payment_status) values
(1,'Credit Card', 2000000, '2025-01-06', 'Success'),
(2,'Bank Transfer', 600000, '2025-01-11', 'Pending'),
(3,'Cash', 70000, '2025-02-21', 'Success'),
(4,'Credit Card', 400000, '2025-03-02', 'Success'),
(5,'Bank Transfer', 3000000, '2025-03-06', 'Success');
select * from payment;
-- Viết câu UPDATE cho phép cập nhật trạng thái thanh toán trong bảng
update Payment
Set payment_status = case
when payment_amount > 0 and payment_method = 'Credit Card' then 'Success'
when payment_method = 'Bank Transfer' and payment_amount < 100 then 'Pending'
else payment_status 
end
where payment_date < CURRENT_DATE ();
-- Lấy 5 học viên gồm mã, tên, email, ngày sinh, giới tính, sắp xếp theo tên tăng dần. 
select student_id,student_full_name,student_email, student_dob, gender from student 
order by student_full_name asc;
-- Lấy thông tin các khóa học gồm mã, tên, danh mục, sắp xếp theo học phí giảm dần. 
select course_id,course_name,category from course order by fee desc;
-- Lấy thông tin các học viên gồm mã học viên, tên học viên, khoá học đã đăng ký và trạng thái Enrollment là "Cancelled" 
select s.student_id,s.student_full_name,c.course_name,e.enrollment_status from Student s
join Enrollment e on S.student_id = E.student_id
join Course c on E.course_id = C.course_id
where e.enrollment_status = 'Cancelled';
-- Lấy danh sách các khoá học gồm mã khoá học, mã học viên, khoá học đã đặt, và số lượng slot_count cho các khoá học có trạng thái "Confirmed", sắp xếp theo số lượng slot_count giảm dần 
select e.course_id,e.student_id,c.course_name,e.slot_count
from Enrollment e
join Course c on e.course_id = c.course_id
where e.enrollment_status = 'Confirmed'
order by e.slot_count desc;
-- Lấy danh sách các học viên gồm mã khoá học, tên học viên, khoá học đã đăng ký, và số lượng slot_count cho các học viên có số lượng slot_count trong khoảng từ 2 đến 3, sắp xếp theo tên học viên
select c.course_id,s.student_full_name,c.course_name,e.slot_count
from Enrollment e
join Student s on e.student_id = s.student_id
join Course c on e.course_id = c.course_id
where e.slot_count between 2 and 3
order by S.student_full_name asc;
-- Lấy danh sách các học viên có ít nhất 2 slot và thanh toán ở trạng thái 'Pending'.
select s.student_id, s.student_full_name
from Student s
join Enrollment e on s.student_id = e.student_id
join Payment p on e.enrollment_id = p.enrollment_id
where slot_count >= 2 and p.payment_status = 'Pending';
-- Lấy danh sách các học viên và số tiền đã thanh toán với trạng thái 'Success'.
select s.student_id, s.student_full_name, p.payment_amount from Student s
join Enrollment e on s.student_id = e.student_id
join Payment p on e.enrollment_id = p.enrollment_id
where p.payment_status = 'Success'; 
-- Lấy danh sách 5 học viên đầu tiên có số lượng slot_count lớn hơn 1, sắp xếp theo số lượng slot_count giảm dần, gồm mã học viên, tên học viên, sốlượng slot_count và trạng thái enrollment 
select s.student_id,s.student_full_name,s.student_email,s.student_phone,s.student_dob,s.gender
from Student s
join Enrollment e on s.student_id = e.student_id
where e.slot_count > 1
order by e.slot_count desc
limit 5;
-- Lấy thông tin khoá học có số lượng đăng ký nhiều nhất 
select c.course_id,c.course_name,c.category,c.start_date,c.end_date,c.fee,
COUNT(e.enrollment_id) as total_enrollments from Course c
join Enrollment e on C.course_id = E.course_id
group by c.course_id, c.course_name
order by total_enrollments desc
limit 1;
-- Lấy danh sách các học viên có ngày sinh trước năm 2000 và đã thanh toán thành công.
select s.student_id,s.student_full_name,s.student_email,s.student_phone,s.student_dob,s.gender
from Student s
join Enrollment e on S.student_id = E.student_id
join Payment p on e.enrollment_id = p.enrollment_id
where year(s.student_dob) < 2000 and p.payment_status = 'Success';