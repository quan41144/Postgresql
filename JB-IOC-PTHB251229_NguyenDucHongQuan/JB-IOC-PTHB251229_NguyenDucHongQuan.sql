create database postgresql_003;
-- PHẦN 1: Thao tác với dữ liệu các bảng
/*1. Tạo bảng (10 điểm) Tạo 4 bảng Customer, Room, Booking, Payment với cấu trúc và kiểu dữ liệu hợp lý. Đảm bảo có các khóa chính (PK) và khóa ngoại (FK) để liên kết các bảng.*/
-- Bảng Customer
create table customer(
	customer_id varchar(5) primary key,
	customer_full_name VARCHAR(100),
	customer_email VARCHAR(100) UNIQUE,
	customer_phone VARCHAR(15),
	customer_address VARCHAR(255)
);
-- Bảng Room
create table room(
	room_id VARCHAR(5) primary key,
	room_type VARCHAR(50),
	room_price DECIMAL(10, 2),
	room_status VARCHAR(20),
	room_area INT
);
-- Bảng Booking
create table booking(
	booking_id serial primary key,
	customer_id VARCHAR(5) references customer(customer_id),
	room_id VARCHAR(5) references room(room_id),
	check_in_date DATE,
	check_out_date DATE,
	total_amount DECIMAL(10, 2)
);
-- Bảng Payment
create table payment(
	payment_id serial primary key,
	booking_id INT references booking(booking_id),
	payment_method VARCHAR(50),
	payment_date DATE,
	payment_amount DECIMAL(10, 2)
);
/*2.  Chèn dữ liệu (8 điểm) Thêm dữ liệu vào 4 bảng đã tạo:*/
insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address) values
('C001', 'Nguyen Anh Tu', 'tu.nguyen@example.com', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Mai', 'mai.tran@example.com', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Hoang', 'hoang.le@example.com', '0934567890', 'Danang, Vietnam'),
('C004', 'Pham Hoang Nam', 'nam.pham@example.com', '0945678901', 'Hue, Vietnam'),
('C005', 'Vu Minh Thu', 'thu.vu@example.com', '0956789012', 'Hai Phong, Vietnam');

insert into room(room_id, room_type, room_price, room_status, room_area) values
('R001', 'Single', 100.0, 'Available', 25),
('R002', 'Double', 150.0, 'Booked', 40),
('R003', 'Suite', 250.0, 'Available', 60),
('R004', 'Single', 120.0, 'Booked', 30),
('R005', 'Double', 160.0, 'Available', 35);

insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount) values
('C001', 'R001', '2025-03-01', '2025-03-05', 400.0),
('C002', 'R002', '2025-03-02', '2025-03-06', 600.0),
('C003', 'R003', '2025-03-03', '2025-03-07', 1000.0),
('C004', 'R004', '2025-03-04', '2025-03-08', 480.0),
('C005', 'R005', '2025-03-05', '2025-03-09', 800.0);

insert into payment(booking_id, payment_method, payment_date, payment_amount) values
(1, 'Cash', '2025-03-05', 400.0),
(2, 'Credit Card', '2025-03-06', 600.0),
(3, 'Bank Transfer', '2025-03-07', 1000.0),
(4, 'Cash', '2025-03-08', 480.0),
(5, 'Credit Card', '2025-03-09', 800.0);

select * from customer;
select * from room;
select * from booking;
select * from payment;
/*3. Cập nhật dữ liệu (6 điểm) Viết câu lệnh UPDATE để cập nhật lại total_amount trong bảng Booking theo công thức: total_amount = room_price * (số ngày lưu trú).
- Điều kiện:
  - Chỉ cập nhật cho các phòng có trạng thái (room_status) là "Booked".
  - Chỉ cập nhật khi ngày nhận phòng (check_in_date) đã qua (ví dụ: check_in_date < CURRENT_DATE).
  (Lưu ý: Sử dụng cú pháp UPDATE ... FROM ... WHERE ... của PostgreSQL. Số ngày lưu trú = check_out_date - check_in_date.*/
update booking b
set b.total_amount = r.room_price * (b.check_out_date - b.check_in_date)
from room r
where b.room_id = r.room_id;

/*4. Xóa dữ liệu (6 điểm) Viết câu lệnh DELETE để xóa các thanh toán trong bảng Payment nếu:
  - Phương thức thanh toán (payment_method) là "Cash".
  - Và tổng tiền thanh toán (payment_amount) nhỏ hơn 500.*/
delete from payment
where payment_method = 'Cash' and payment_amount < 500;
-- PHẦN 2: Truy vấn dữ liệu
/*5. (3 điểm) Lấy thông tin khách hàng gồm mã khách hàng, họ tên, email, số điện thoại và địa chỉ 
được sắp xếp theo họ tên khách hàng tăng dần.*/
select customer_id, customer_full_name, customer_email, customer_phone, customer_address
from customer
order by customer_full_name asc;

/*6. (3 điểm) Lấy thông tin các phòng khách sạn gồm mã phòng, loại phòng, giá phòng và diện tích phòng, 
sắp xếp theo giá phòng giảm dần.*/
select room_id, room_type, room_price, room_area
from room
order by room_price desc;

/*7. (3 điểm) Lấy thông tin khách hàng và phòng khách sạn đã đặt, gồm mã khách hàng, họ tên khách hàng,
mã phòng, ngày nhận phòng và ngày trả phòng.*/
select c.customer_id, c.customer_full_name, b.room_id, b.check_in_date, b.check_out_date
from customer c join booking b on c.customer_id = b.customer_id;

/*8. (3 điểm) Lấy danh sách khách hàng và tổng tiền đã thanh toán khi đặt phòng, gồm mã khách hàng, 
họ tên khách hàng, phương thức thanh toán và số tiền thanh toán, sắp xếp theo số tiền thanh toán giảm dần.*/
select c.customer_id, c.customer_full_name, pm.payment_method, pm.payment_amount
from customer c
join booking b on c.customer_id = b.customer_id
join payment pm on b.booking_id = pm.booking_id
order by pm.payment_amount desc;

/*9. (3 điểm) Lấy thông tin khách hàng từ vị trí thứ 2 đến thứ 4 trong bảng Customer 
được sắp xếp theo tên khách hàng.*/
select * from customer
order by customer_full_name asc limit 3 offset 1;

/*10. (5 điểm) Lấy danh sách khách hàng đã đặt ít nhất 2 phòng và có tổng số tiền thanh toán trên 1000, 
gồm mã khách hàng, họ tên khách hàng và số lượng phòng đã đặt.*/
select c.customer_id, c.customer_full_name, count(b.booking_id) as total_booking
from customer c join booking b on c.customer_id = b.customer_id
group by c.customer_id, c.customer_full_name
having count(b.booking_id) >= 2;

/*11. (5 điểm) Lấy danh sách các phòng có tổng số tiền thanh toán dưới 1000 và có ít nhất 3 khách hàng đặt,
gồm mã phòng, loại phòng, giá phòng và tổng số tiền thanh toán.*/
select r.room_id, r.room_type, r.room_price, sum(pm.payment_amount) as total_pay_amount
from room r
join booking b on r.room_id = b.room_id
join payment pm on b.booking_id = pm.booking_id
group by r.room_id
having count(b.booking_id) >= 3 and sum(pm.payment_amount) < 1000;

/*12. (5 điểm) Lấy danh sách các khách hàng có tổng số tiền thanh toán lớn hơn 1000, gồm mã khách hàng, 
họ tên khách hàng, mã phòng, tổng số tiền thanh toán.*/
select c.customer_id, c.customer_full_name, b.room_id, sum(pm.payment_amount) as total_pay_amount
from customer c
join booking b on c.customer_id = b.customer_id
join payment pm on b.booking_id = pm.booking_id
group by c.customer_id, b.room_id
having sum(pm.payment_amount) > 1000;

/*13. (6 điểm) Lấy danh sách các khách hàng Mmã KH, Họ tên, Email, SĐT) có họ tên chứa chữ "Minh" 
hoặc địa chỉ (address) ở "Hanoi". Sắp xếp kết quả theo họ tên tăng dần.*/
select customer_id, customer_full_name, customer_email, customer_phone
from customer
where customer_full_name ilike '%Minh%' or customer_address ilike '%Hanoi%';

/*14. (4 điểm)  Lấy danh sách tất cả các phòng (Mã phòng, Loại phòng, Giá), sắp xếp theo giá phòng giảm dần. 
Hiển thị 5 phòng tiếp theo sau 5 phòng đầu tiên (tức là lấy kết quả của trang thứ 2, biết mỗi trang có 5 phòng).*/
select room_id, room_type, room_price
from room
order by room_price desc limit 5 offset 5;

-- PHẦN 3: Tạo View
/*15. (5 điểm) Hãy tạo một view để lấy thông tin các phòng và khách hàng đã đặt, với điều kiện 
ngày nhận phòng nhỏ hơn ngày 2025-03-10. Cần hiển thị các thông tin sau: 
Mã phòng, Loại phòng, Mã khách hàng, họ tên khách hàng*/
create or replace view vw_customer_info as
select r.room_id, r.room_type, c.customer_id, c.customer_full_name
from booking b
left join room r on b.room_id = r.room_id
left join customer c on b.customer_id = c.customer_id
group by r.room_id, c.customer_id;

select * from vw_customer_info;

/*16. (5 điểm) Hãy tạo một view để lấy thông tin khách hàng và phòng đã đặt, với 
điều kiện diện tích phòng lớn hơn 30 m². Cần hiển thị các thông tin sau: 
Mã khách hàng, Họ tên khách hàng, Mã phòng, Diện tích phòng*/
create or replace view vw_room_area as
select c.customer_id, c.customer_full_name, r.room_id, r.room_area
from booking b
left join room r on b.room_id = r.room_id
left join customer c on b.customer_id = c.customer_id
where r.room_area > 30
group by r.room_id, c.customer_id;

select * from vw_room_area;

-- PHẦN 4: Tạo Trigger
/*17. (5 điểm) Hãy tạo một trigger check_insert_booking để kiểm tra dữ liệu mối khi chèn vào bảng Booking. 
Kiểm tra nếu ngày đặt phòng mà sau ngày trả phòng thì thông báo lỗi với 
nội dung “Ngày đặt phòng không thể sau ngày trả phòng được !” và hủy thao tác chèn dữ liệu vào bảng.*/
create or replace function f_check_insert_booking()
returns trigger as $$
begin
	if tg_op = 'INSERT' then
		if new.check_in_date > new.check_out_date then
			raise exception 'Ngày đặt phòng không thể sau ngày trả phòng được !';
		end if;
		return new;
	end if;
end;
$$ language plpgsql;

create or replace trigger check_insert_booking
before insert on booking
for each row
execute function f_check_insert_booking();
-- try trigger
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount) values
('C001', 'R002', '2025-05-01', '2025-04-29', 100);

/*18. (5 điểm) Hãy tạo một trigger có tên là update_room_status_on_booking để tự động 
cập nhật trạng thái phòng thành "Booked" khi một phòng được đặt 
(khi có bản ghi được INSERT vào bảng Booking).*/
create or replace function f_update_room_status_on_booking()
returns trigger as $$
declare
	v_room_status varchar;
begin
	select room_status into v_room_status
	from room
	where new.room_id = room_id;
	if tg_op = 'INSERT' then
		if v_room_status = 'Booked' then
			raise exception 'Phòng đã được đặt!';
			return null;
		else
			update room set room_status = 'Booked'
			where room_id = new.room_id;
			return new;
		end if;
	end if;
end;
$$ language plpgsql;

create or replace trigger update_room_status_on_booking
after insert on booking
for each row
execute function f_update_room_status_on_booking();
-- try trigger
select * from room;
select * from booking;
insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount) values
('C001', 'R005', '2026-01-01', '2026-01-03', 600);

-- PHẦN 5: Tạo Store Procedure
/*19. (5 điểm) Viết store procedure có tên add_customer để thêm mới một khách hàng với 
đầy đủ các thông tin cần thiết.*/
select * from customer;
create or replace procedure add_customer(
	p_customer_id varchar,
	p_customer_full_name varchar,
	p_customer_email varchar,
	p_customer_phone varchar,
	p_customer_address varchar
)
language plpgsql
as $$
begin
	insert into customer(customer_id, customer_full_name, customer_email, customer_phone, customer_address) values
	(p_customer_id, p_customer_full_name, p_customer_email, p_customer_phone, p_customer_address);
end;
$$;
select * from customer;
call add_customer('C006', 'Nguyen Duc Hong Quan', 'quan41144@gmail.com', '0962416952', 'HaDong, Hanoi');

/*20. (5 điểm) Hãy tạo một Stored Procedure  có tên là add_payment để thực hiện 
việc thêm một thanh toán mới cho một lần đặt phòng.*/
select * from booking;
select * from payment;
select * from room;
create or replace procedure add_payment(
	p_payment_id int,
	p_booking_id int,
	p_payment_method varchar,
	p_payment_date date,
	p_payment_amount numeric
)
language plpgsql
as $$
declare
	v_room_id varchar;
begin
	insert into payment(payment_id, booking_id, payment_method, payment_date, payment_amount) values
	(p_payment_id, p_booking_id, p_payment_method, p_payment_date, p_payment_amount);
	-- update trạng thái phòng thành Available
	select room_id into v_room_id from booking where booking_id = p_booking_id;
	update room set room_status = 'Available' where room_id = v_room_id;
end;
$$;

call add_payment(7, 15, 'Cash', '2026-01-03', 600);