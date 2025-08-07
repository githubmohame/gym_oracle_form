--seq_triggers

CREATE OR REPLACE TRIGGER custtables_trg
BEFORE INSERT ON cust_tables
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT custtables_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;
----------------------



CREATE OR REPLACE TRIGGER packages_trg
BEFORE INSERT ON packages
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT packages_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;

---------------------------


CREATE OR REPLACE TRIGGER paytype_trg
BEFORE INSERT ON pay_type
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT paytype_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;
--------------------------
CREATE OR REPLACE TRIGGER permissions_trg
BEFORE INSERT ON permissions
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT permessions_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;

-------------------
CREATE OR REPLACE TRIGGER trainee_trg
BEFORE INSERT ON trainee
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT trainee_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;

--------------------------

CREATE OR REPLACE TRIGGER trainee_packages_trg
BEFORE INSERT ON trainee_packages
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT trainee_packages_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;
----------------------------

CREATE OR REPLACE TRIGGER trainer_trg
BEFORE INSERT ON trainer
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT trainer_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;
----------------------
CREATE OR REPLACE TRIGGER trainer_type_trg
BEFORE INSERT ON trainer_type
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT trainertype_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;

---------------------


CREATE OR REPLACE TRIGGER users_trg
BEFORE INSERT ON users
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT users_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;

------------------------
CREATE OR REPLACE TRIGGER user_types_trg
BEFORE INSERT ON user_types
FOR EACH ROW
BEGIN

   IF :NEW.id IS NULL THEN
      
      SELECT usertype_seq.NEXTVAL
      INTO :NEW.id
      FROM dual;
   END IF;
END;


