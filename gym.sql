--sys user to create gym user not important.
create user gym identified by "999";

grant create table ,create sequence,create   procedure , UNLIMITED TABLESPACE TO gym;

grant create session to gym;
grant create   trigger to gym;
grant create view to gym;
--############################################.

--table structure

create table user_types(id number primary key,name  varchar(200));

create table users(id number  primary key,name varchar(200),phone varchar(200),password varchar(200),
user_type number references user_types(id ));

create table permissions(id number primary key,name varchar(200));

create table cust_tables(id number primary key,name varchar2(200));

create table user_permissions(user_type_id number references user_types(id) not null,
permission_id number references permissions(id) not null,table_id number references cust_tables(id)not null
,primary key(user_type_id,permission_id ,table_id));

drop table user_permissions;

create table trainee(id number primary key,name varchar(200),phone varchar(200));

create table services(id number primary key,name varchar2(200),description varchar2(200),cost number);

create table trainee_services(trainee_id number references trainee(id),service_id number references services(id),cost number,pay_type number references pay_type(id) );


create table packages(id number primary key,name varchar2(200),description varchar2(200),
duration_pay_months number,num_installments number ,installment_pay number ,max_days_come number,duration_months number);

drop table packages;

desc trainee_packages;

create table pay_type(id number primary key,name varchar(200));

create table trainee_packages(id number primary key,trainee_id number references trainee(id),package_id number references packages(id)
,start_date date,is_end number check(is_end in(1,0)));

drop table trainee_packages;


select * from user_constraints u
 where u.constraint_type = 'R'
   and u.constraint_name = (select p.constraint_name from user_constraints p
                             where p.table_name = 'TRAINEE_PACKAGES' );





create table attendences(trainee_package_id number references trainee_packages(id),attende_date date);
create or replace trigger check_user_package_attendence before insert on attendences
 drop table attendences;
declare
v_count_days number;
v_trainee_packages trainee_packages%rowtype;
begin
select * into v_trainee_packages from trainee_packages where :new.trainee_package_id=id;
select * into v_pkg from packages where id=v_trainee_packages.package_id;
   if(add_months(v_trainee_packages,v_pkg.duration_months)<sysdate)then 
        raise_application_error(-20000,'this user package is not valid');
   return ;
   end if;
   
 select count(*) into v_count_days from attendences where trainee_package_id =v_trainee_packages.id;
   if(v_count_days=v_trainee_packages.max_days_come)then
    raise_application_error(-20000,'this user package is not valid');
   return ;
   end if;
end check_user_package_attendence;

drop table attendences;
drop trigger check_avalibility_trainer;
create or replace trigger check_user_package before insert on trainee_packages for each row
declare
  v_count_days number;
  v_trainee_packages trainee_packages%rowtype; 
  v_pkg packages%rowtype;
begin
   select * into v_trainee_packages from trainee_packages where 
   start_date=(select max(start_date) from trainee_packages where trainee_id=:new.trainee_id) 
   and trainee_id=:new.trainee_id;
     if(trainee_package_id.isend=1)then
     return ;
     end if;
          
    --select count(*) v_count from attendences where v_user_pack_id=user_pack_id;
   select * into v_pkg from packages where id=v_trainee_packages.package_id;
   if(add_months(v_trainee_packages,v_pkg.duration_months)<sysdate)then 
        update trainee_packages set isend=1 where  v_trainee_packages.id=id;
    return ;
    end if;
  
   select count(*) into v_count_days from attendences where trainee_package_id =v_trainee_packages.id;
   if(v_count_days=v_trainee_packages.max_days_come)then
    update trainee_packages set isend=1 where  v_trainee_packages.id=id;
   return ;
   end if;
   raise_application_error(-20000,'this user is already in package');
   
end;
DURATION_MONTHSdrop table  trainee_packages;

create table  installments( trainee_package_id number references trainee_packages(id), 
cost number,due_date date,pay_type number references pay_type(id),
is_payed number default 0 check(is_payed in(1,0)) );
create table trainer_type(id number primary key,name varchar(200));

drop table installments;


create table trainer(id number primary key,name varchar(200),phone varchar(200),trainer_type number references trainer_type(id));


create table trainee_session(trainee_id number references trainee(id)
,trainer_id number references trainer(id) ,
cost number,session_date_start date,session_date_end date,pay_type number references pay_type(id));


 CREATE TABLE GYM.BLACK_LIST
(
  TRAINEE_ID   NUMBER primary key references trainee(id),
  DESCRIPTION  VARCHAR2(200 BYTE),
  END_DATE     DATE
  );



create or replace trigger check_avalibility_trainer before insert 
on trainee_session
for each row
declare
    PRAGMA AUTONOMOUS_TRANSACTION;
  count_sessions number;
begin
select count(*) into count_sessions from trainee_session where :new.session_date_start between session_date_start and session_date_end or
:new.session_date_end between session_date_start and session_date_end;
if(count_sessions!=0)then
raise_application_error(-20000,'this time not avaliable');
end if;

if(:new.session_date_end<:new.session_date_start)then
    raise_application_error(-20000,'the end < start');
end if;
null;
end ;
/

create view trainees_payments as with q1 as(
    select tra.id trainee_id,TRA.NAME username,'session' request_name,'session' request_type,TRA_SE.COST,TRA_SE.PAY_TYPE from trainee tra,trainee_session tra_se where TRA.ID=TRA_SE.TRAINEE_ID
union all
select tra.id trainee_id, TRA.NAME username,pkg.name request_name,'package' request_type,inst.COST,inst.pay_type from trainee  tra,trainee_packages
 tra_pkg,packages pkg,installments inst where TRA.ID =TRA_PKG.TRAINEE_ID
and TRA_PKG.PACKAGE_ID=pkg.id and inst.TRAINEE_PACKAGE_ID=TRA_PKG.ID 
union all
select tra.id trainee_id, TRA.NAME username,ser.name request_name,'service' request_type,TRA_SER.COST,tra_ser.pay_type from trainee tra,trainee_services tra_ser
,services ser where TRA.ID=TRA_SER.TRAINEE_ID and ser.id=tra_ser.service_id
)
select Q1.*,P_T.NAME pay_type_name from q1,PAY_TYPE P_T WHERE Q1.PAY_TYPE=P_T.ID; 

drop view trainees_payments;


desc tra_pkg;

select * from trainees_payments where trainee_id=12;

--# CALL ONLY IN BLOCK NOT IN SQL;
create or replace function is_black_list(trainee_id in number )
return boolean
is
v_count number:=trainee_id;
begin
delete from black_list where END_DATE>sysdate;
select count(*) into v_count from black_list bl_l where BL_L.TRAINEE_ID=trainee_id;
if(v_count!=0)then
return false;
end if;
return true;
end is_black_list;
desc black_list;


drop procedure add_packages;
drop procedure add_installments;
create or replace procedure add_installments(trainee_pkg_id number,start_date date)
is 
 v_pkg packages%rowtype;
 v_trainee_pkg trainee_packages%rowtype;
 v_cur_date date:=start_date;
begin
    select * into v_trainee_pkg from trainee_packages where id=trainee_pkg_id;
    select * into v_pkg  from packages pkg where PKG.ID =v_trainee_pkg.package_id;
    --dbms_output.put_line('jhhyyy');
for i in 1..v_pkg.num_installments 
loop
    insert into installments values(trainee_pkg_id,v_pkg.INSTALLMENT_PAY,v_cur_date,null,null);
    --insert into installments values(1,v_pkg.INSTALLMENT_PAY,v_cur_date,null,null);
    dbms_output.put_line('jhhyyy');
    v_cur_date:=add_months(v_cur_date,v_pkg.DURATION_PAY_MONTHS);
end loop;
end add_installments;


create view last_trainee_packages as select t_pkg.* from trainee_packages t_pkg ,(select trainee_id ,max(start_date) start_date from trainee_packages group by trainee_id)last_pkg where 
T_PKG.TRAINEE_ID=LAST_PKG.Trainee_id and T_PKG.START_DATE=last_pkg.start_date;





INSERT INTO user_types (id, name) VALUES (1, 'receptionist');
INSERT INTO user_types (id, name) VALUES (2, 'accounter');
--INSERT INTO user_types (id, name) VALUES (3, 'UserType_3');



INSERT INTO users (id, name, phone, password, user_type) VALUES (1, 'User_1', '+201099018746', 'pass123', 2);
INSERT INTO users (id, name, phone, password, user_type) VALUES (2, 'User_2', '+201052781424', 'pass123', 1);
INSERT INTO users (id, name, phone, password, user_type) VALUES (3, 'User_3', '+201091144025', 'pass123', 2);
INSERT INTO users (id, name, phone, password, user_type) VALUES (4, 'User_4', '+201063167537', 'pass123', 1);
INSERT INTO users (id, name, phone, password, user_type) VALUES (5, 'User_5', '+201090462798', 'pass123', 3);




INSERT INTO permissions (id, name) VALUES (184, 'insert');
INSERT INTO permissions (id, name) VALUES (183, 'update');
INSERT INTO permissions (id, name) VALUES (195, 'query');
INSERT INTO permissions (id, name) VALUES (182, 'delete');


INSERT INTO cust_tables (id, name) VALUES (1, 'trainees');
INSERT INTO cust_tables (id, name) VALUES (2, 'packages');
INSERT INTO cust_tables (id, name) VALUES (3, 'services');
INSERT INTO cust_tables (id, name) VALUES (3, 'services');
INSERT INTO cust_tables (id, name) VALUES (3, 'services');


select * from user_tables;

select * from cust_tables;


declare
v_index number:=1;
begin
 for i in (select * from user_tables)loop
    INSERT INTO cust_tables (id, name) VALUES (v_index, i.table_name);
    v_index:=v_index+1;
 end loop;

end;
truncate table  cust_tables;


commit;


INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 3);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 3);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 3);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 3);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 3);--query






INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 12);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 12);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 12);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 12);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 12);--query





INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 9);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 9);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 9);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 9);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 9);--query

commit;


/*
insert into trainee_session values
(:TRAINEE_SESSION_BLK.TRAINEE_ID,:TRAINEE_SESSION_BLK.TRAINER_ID,:TRAINEE_SESSION_BLK.cost,
to_date(:TRAINEE_SESSION_BLK.SESSION_DATE_START||' '||:TRAINEE_SESSION_BLK.START_HOUR,'DD-MM-YYYY hh24:mi:ss'),
to_date(:TRAINEE_SESSION_BLK.SESSION_DATE_END||' '||:TRAINEE_SESSION_BLK.END_HOUR,'DD-MM-YYYY hh24:mi:ss'),
:TRAINEE_SESSION_BLK.PAY_TYPE);
commit;
*/








INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 10);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 10);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 10);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 10);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 10);--query













INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 14);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 14);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 14);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 14);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 14);--query







INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 13);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 13);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 13);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 13);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 13);--query







INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,184 , 3);--ins
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,183, 3);--upd
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,195 , 3);--query
INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (1,182 , 3);--del

INSERT INTO user_permissions (user_type_id, permission_id, table_id) VALUES (2,195 , 3);--query





select * from user_permissions order by user_type_id,table_id, permission_id;









select id ,name from permissions;

select * from trainee;

select * from user_types;
select * from cust_tables;

truncate table permissions;
drop table user_permissions;
commit;

INSERT INTO trainee (id, name, phone) VALUES (1, 'Trainee_1', '+201085708253');
INSERT INTO trainee (id, name, phone) VALUES (2, 'Trainee_2', '+201031662388');
INSERT INTO trainee (id, name, phone) VALUES (3, 'Trainee_3', '+201072885462');
INSERT INTO trainee (id, name, phone) VALUES (4, 'Trainee_4', '+201010319122');
INSERT INTO trainee (id, name, phone) VALUES (5, 'Trainee_5', '+201093773164');





INSERT INTO services (id, name, description, cost) VALUES (1, 'Service_1', 'Lorem ipsum description', 568.45);
INSERT INTO services (id, name, description, cost) VALUES (2, 'Service_2', 'Lorem ipsum description', 203.99);
INSERT INTO services (id, name, description, cost) VALUES (3, 'Service_3', 'Lorem ipsum description', 938.70);
INSERT INTO services (id, name, description, cost) VALUES (4, 'Service_4', 'Lorem ipsum description', 734.20);
INSERT INTO services (id, name, description, cost) VALUES (5, 'Service_5', 'Lorem ipsum description', 451.11);


commit;



INSERT INTO pay_type (id, name) VALUES (1, 'PayType_1');
INSERT INTO pay_type (id, name) VALUES (2, 'PayType_2');
INSERT INTO pay_type (id, name) VALUES (3, 'PayType_3');


INSERT INTO trainee_services (trainee_id, service_id, cost, pay_type) VALUES (1, 3, 938.70, 2);
INSERT INTO trainee_services (trainee_id, service_id, cost, pay_type) VALUES (2, 4, 734.20, 3);
INSERT INTO trainee_services (trainee_id, service_id, cost, pay_type) VALUES (4, 2, 203.99, 1);


INSERT INTO packages (id, name, description, duration_pay_months, num_installments, installment_pay,max_days_come,duration_months)
 VALUES (1, 'Package_1', 'Lorem ipsum description', 6, 2, 401.67,30,6);
INSERT INTO packages (id, name, description, duration_pay_months, num_installments, installment_pay,max_days_come,duration_months) VALUES 
(2, 'Package_2', 'Lorem ipsum description', 3, 1, 807.23,60,7);
INSERT INTO packages (id, name, description, duration_pay_months, num_installments, installment_pay,max_days_come,duration_months) 
VALUES (3, 'Package_3', 'Lorem ipsum description', 12, 4, 198.76,60,8);

commit;



INSERT INTO trainee_packages (trainee_id, package_id, cost, due_date, pay_type, is_payed) VALUES (1, 2, 807.23, DATE '2023-11-03', 2, 1);
INSERT INTO trainee_packages (trainee_id, package_id, cost, due_date, pay_type, is_payed) VALUES (3, 3, 198.76, DATE '2024-08-15', 1, 0);



INSERT INTO trainer_type (id, name) VALUES (1, 'TrainerType_1');
INSERT INTO trainer_type (id, name) VALUES (2, 'TrainerType_2');




INSERT INTO trainer (id, name, phone, trainer_type) VALUES (1, 'Trainer_1', '+201093228897', 1);
INSERT INTO trainer (id, name, phone, trainer_type) VALUES (2, 'Trainer_2', '+201086666234', 2);
INSERT INTO trainer (id, name, phone, trainer_type) VALUES (3, 'Trainer_3', '+201020857719', 1);

commit;

select * from trainer;

INSERT INTO trainee_session (trainee_id, trainer_id, cost, session_date_start, session_date_end, pay_type) 
VALUES (2, 3, 315.67, DATE '2023-04-12', DATE '2023-04-20', 1);

INSERT INTO trainee_session (trainee_id, trainer_id, cost, session_date_start, session_date_end, pay_type) 
VALUES (4, 1, 746.20, DATE '2024-01-15', DATE '2024-01-22', 3);


INSERT INTO GYM.BLACK_LIST (trainee_id, description, end_date) VALUES (3, 'Violation of rules', DATE '2023-05-27');


/*
PROCEDURE set_permissions(table_id number,user_type_id NUMBER,block_name varchar2)IS
cursor cur is
select p.id permission_id,case when  q1.permission_id is null then 0 else 1 end isallow from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=1 and u.id=1)q1, permissions p where q1.permission_id (+) =p.id;

BEGIN
 for i in cur loop
      if(i.isallow=1)then
              SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_TRUE);
              message('the id '||i.permission_id ||' allow');
              message('the id '||i.permission_id ||' allow');
      ELSE
            SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_FALSE);
            message('the id '||i.permission_id ||'not allow');
            message('the id '||i.permission_id ||'not allow');
            END IF;
     end loop;
END;
*/

with q1 as 
()
select p.id ,case when  q1.permission_id is null then 0 else 1end isallow from q1 ,permissions p where q1.permission_id(+)=p.id;

commit;

select * from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=1 and u.id=1)q1, permissions p where q1.permission_id (+) =p.id;



select p.id permission_id,p.name,case when  q1.permission_id is null then 0 else 1 end isallow from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=1 and u.id=1)q1, permissions p where q1.permission_id (+) =p.id;





/*


PROCEDURE set_permissions(table_id number,user_type_id NUMBER,block_name varchar2)IS
cursor cur is
select p.id permission_id,case when  q1.permission_id is null then 0 else 1 end isallow from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=table_id and u.id=user_type_id)q1, permissions p where q1.permission_id (+) =p.id;

BEGIN
 for i in cur loop
      if(i.isallow=1)then
              SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_TRUE);
              message('the id '||i.permission_id ||' allow');
              message('the id '||i.permission_id ||' allow');
      ELSE
            SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_FALSE);
            message('the id '||i.permission_id ||'not allow');
            message('the id '||i.permission_id ||'not allow');
            END IF;
     end loop;
END;



PROCEDURE set_permissions(table_id number,user_type_id NUMBER,block_name varchar2)IS
cursor cur is
select p.id permission_id,case when  q1.permission_id is null then 0 else 1 end isallow from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=table_id and u.id=user_type_id)q1, permissions p where q1.permission_id (+) =p.id;

BEGIN
 for i in cur loop
      if(i.isallow=1)then
              SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_TRUE);
              message('the id '||i.permission_id ||' allow');
              message('the id '||i.permission_id ||' allow');
      ELSE
            SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_FALSE);
            message('the id '||i.permission_id ||'not allow');
            message('the id '||i.permission_id ||'not allow');
            END IF;
     end loop;
END;










PACKAGE BODY where_clauser_pkg IS
  
  function where_condition(cols tab_str,opers tab_str,val_comp tab_str)return varchar2
  is
  concat_str varchar2(900);
  begin
      for i in cols.first..cols.last 
      loop
          if(name_in(val_comp(i)) is null)then null;
          elsif(concat_str is null)then
           
              concat_str:=concat_str||cols(i)||opers(i)||':'||val_comp(i);
          else
              concat_str:=concat_str||' AND         '||cols(i)||opers(i)||':'||val_comp(i);
          end if;
      end loop;
      return concat_str;
   end where_condition;
END;



*/


with q1 as(
SELECT
  (to_date('01-05-2015','DD-MM-YYYY')+level) AS day
FROM
  dual
CONNECT BY LEVEL <= 100000
)
select max(day) from q1;


/*


PROCEDURE set_permissions(v_table_id number,v_user_type_id NUMBER,block_name varchar2)IS
cursor cur is
select p.id permission_id,case when  q1.permission_id is null then 0 else 1 end isallow from (select    P.id permission_id   from user_types u,permissions p,cust_tables t,user_permissions u_p
where U.ID=U_P.USER_type_ID and P.ID=U_P.PERMISSION_ID and t.ID=U_P.table_ID and t.id=v_table_id and u.id=v_user_type_id)q1, permissions p where q1.permission_id (+) =p.id;

BEGIN
        --message('the id '||' qww'||table_id||'  bgggg   '||user_type_id);
          --message('the id '||' qwe');
 for i in cur loop
      if(i.isallow=1)then
              SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_TRUE);
              --message('the id '||i.permission_id ||' allow');
              --message('the id '||i.permission_id ||' allow');
      ELSE
            SET_BLOCK_PROPERTY(block_name,i.permission_id,PROPERTY_FALSE);
            --message('the id '||i.permission_id ||'not allow');
            --message('the id '||i.permission_id ||'not allow');
            END IF;
     end loop;
END;


*/

select * from users;


SELECT * FROM USER_TYPES;