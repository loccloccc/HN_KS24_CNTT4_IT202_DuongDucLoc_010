create database final;

use final;

-- drop database final;
-- tao bang
create table Customers(
	customer_id varchar(10) primary key ,
    full_name varchar(255) not null,
    phone_number varchar(255) not null unique,
    email varchar(255) not null,
    join_date date 
);

create table Insurance_Packages(
	package_id varchar(10) primary key ,
    package_name varchar(255) not null ,
    max_limit decimal(15,2) check(max_limit > 0) not null,
    base_premium decimal(15,2) not null
);

create table Policies(
	policy_id varchar(10) primary key,
    customer_id varchar(10),
    package_id varchar(10) ,
    start_date date not null,
    end_date date not null ,
    status enum('active' , 'expired' , 'caccelled') ,
    foreign key(customer_id) references Customers(customer_id),
    foreign key(package_id) references Insurance_Packages(package_id)
);

create table Claims(
    claim_id varchar(10) primary key, 
    policy_id varchar(10),
    claim_date date not null,
    claim_amount decimal(15,2) check(claim_amount > 0) not null,
    status enum('pending','approved','rejected'),
    foreign key(policy_id) references Policies(policy_id)
);

create table Claim_Processing_Log(
	log_id varchar(10) primary key,
    claim_id varchar(10),
    action_detail varchar(255) not null,
    recorded_at datetime not null,
    processor varchar(255) not null ,
    foreign key(claim_id) references Claims(claim_id)
);

-- themm du lieu
insert into Customers values 
("C001","Nguyen Hoang Long","0901112223","long.nh@gmail.com",'2024-01-15'),
("C002","Tran Thi Kim Anh","0988877766","anh.tk@yahoo.com",'2024-03-10'),
("C003","Le Hoang Nam","0903334445","nam.lh@outlook.com",'2025-05-20'),
("C004","Pham Minh Duc","0355556667","duc.pm@gmail.com",'2025-08-12'),
("C005","Hoang Thu Thao","0779998881","thao.ht@gmail.com",'2026-01-01');

insert into Insurance_Packages values
("PKG01","Bảo hiểm Sức khỏe Gold",500000000,5000000),
("PKG02","Bảo hiểm Ô tô Liberty",1000000000,15000000),
("PKG03","Bảo hiểm Nhân thọ An Bình",2000000000,25000000),
("PKG04","Bảo hiểm Du lịch Quốc tế",100000000,1000000),
("PKG05","Bảo hiểm Tai nạn 24/7",200000000,2500000);

insert into Policies values
("POL101","C001","PKG01",'2024-01-15','2025-01-15','expired'),
("POL102","C002","PKG02",'2024-03-10','2026-03-10','active'),
("POL103","C003","PKG03",'2025-05-20','2035-05-20','active'),
("POL104","C004","PKG04",'2025-08-12','2025-09-12','expired'),
("POL105","C005","PKG01",'2026-01-01','2027-01-01','active');


insert into Claims values
("CLM901","POL102",'2024-06-15',12000000,'approved'),
("CLM902","POL103",'2025-10-20',50000000,'pending'),
("CLM903","POL101",'2024-11-05',5500000,'approved'),
("CLM904","POL105",'2026-01-15',2000000,'rejected'),
("CLM905","POL102",'2025-02-10',120000000,'approved');


insert into Claim_Processing_Log values
("L001","CLM901","Đã nhận hồ sơ hiện trường",'2024-06-15 09:00',"Admin_01"),
("L002","CLM901","Chấp nhận bồi thường xe tai nạn",'2024-06-20 14:30',"Admin_01"),
("L003","CLM902","Đang thẩm định hồ sơ bệnh án",'2025-10-21 10:00',"Admin_02"),
("L004","CLM904","Từ chối do lỗi cố ý của khách hàng",'2026-01-16 16:00',"Admin_03"),
("L005","CLM905","Đã thanh toán qua chuyển khoản",'2025-02-15 08:30',"Accountant_01");


--   - Viết câu lệnh tăng phí bảo hiểm cơ bản thêm 15% cho các gói bảo hiểm có hạn mức chi trả trên 500.000.000 VNĐ.
update Insurance_Packages set base_premium = (base_premium + (base_premium * 1.5)) where max_limit > 500000000;

--   - Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày 20/6/2025.
delete from Claim_Processing_Log where recorded_at < '2025-06-20';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN 
--   - Câu 1: Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc trong năm 2026.
select *from Policies where status = 'active' and  end_date <= '2026-12-31';

--   - Câu 2: Lấy thông tin khách hàng (Họ tên, Email) có tên chứa chữ 'Hoàng' và tham gia bảo hiểm từ năm 2025 trở lại đây.
select full_name , email from Customers where full_name like '%Hoàng%' and join_date >= '2025-01-01';

--   - Câu 3: Hiển thị top 3 yêu cầu bồi thường (Claims) có số tiền được yêu cầu cao nhất, bỏ qua yêu cầu cao nhất (lấy từ vị trí số 2 đến số 4).
select *from Claims 
order by claim_amount desc
limit 3 offset 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
--   - Câu 1: Sử dụng JOIN để hiển thị: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng và Số tiền bồi thường (nếu có).
-- bang policies + customer + Insurance_Packages
select c.full_name , ip.package_name , p.start_date , cl.claim_amount 
from Policies p 
join Customers c on c.customer_id = p.customer_id 
join Insurance_Packages ip on ip.package_id = p.Package_ID
join Claims cl on cl.policy_id = p.policy_id;

--   - Câu 2: Thống kê tổng số tiền bồi thường đã chi trả ('Approved') cho từng khách hàng. Chỉ hiện những người có tổng chi trả > 50.000.000 VNĐ.
select c.full_name , cl.claim_amount  , cl.status
from Policies p 
join Customers c on c.customer_id = p.customer_id 
join Claims cl on cl.policy_id = p.policy_id
where cl.status = 'approved' and cl.claim_amount > 50000000;

--   - Câu 3: Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
select ip.package_name , count(p.customer_id) from Policies p
join Customers c on c.customer_id = p.customer_id
join Insurance_Packages ip on ip.package_id = p.package_id
group by ip.package_name
limit 1;

-- PHẦN 4: INDEX VÀ VIEW 
--   - Câu 1: Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
create index idx_policy_status_date on Policies(status,start_date);

--   - Câu 2: Tạo một View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, và Tổng phí bảo hiểm định kỳ họ phải trả.
create view vw_customer_summary as
select cu.full_name as Ho_Ten , count(p.policy_id) as So_Luong , sum(c.claim_amount) as Tong_Chi_Phi 
from Claims c
join Policies p on p.policy_id = c.policy_id
join Customers cu on cu.customer_id = p.customer_id
group by cu.full_name
limit 1;

select *from vw_customer_summary;

-- PHẦN 5: TRIGGER
--   - Câu 1: Viết Trigger trg_after_claim_approved. Khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved', tự động thêm một dòng vào Claim_Processing_Log với nội dung 'Payment processed to customer'.
delimiter ..
create trigger trg_after_claim_approved
after insert on Claims
for each row
begin
	if 'Approved' = (select c.status from Claims c) then 
		insert into Claim_Processing_Log values ("L006",c.claim_id,'Payment processed to customer',now(),"Admin_01");
	end if;
end ..
delimiter ; 
--   - Câu 2: Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.

-- PHẦN 6: STORED PROCEDURE
--   - Câu 1: Viết Procedure sp_check_claim_limit nhận vào Mã yêu cầu bồi thường. Trả về tham số OUT message:
delimiter ..
create procedure sp_check_claim_limit(in p_claim_id varchar(10) , out p_message varchar(255))
begin
	declare reslust decimal(15,2);
    select (c.claim_amount - ip.base_premium) into reslust from Claims c
    join Policies p on p.policy_id = c.policy_id
    join Insurance_Packages ip on ip.package_id = p.package_id
    group by c.claim_amount , ip.base_premium;
    if reslust > 0 then select "Exceeded" ;
    else select "Valid";
    end if;
end ..
delimiter ;

call sp_check_claim_limit(1,@resluts);
select @resluts;
