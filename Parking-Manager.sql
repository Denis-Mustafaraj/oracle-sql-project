CREATE TABLE Klienti (
    Klient_ID NUMBER PRIMARY KEY,
    Emri VARCHAR2(50) NOT NULL,
    Mbiemri VARCHAR2(50) NOT NULL,
    Nr_Kontakti VARCHAR2(15),
    Email VARCHAR2(100),
    Adresa VARCHAR2(200),
    Karte_Anetaresie_ID NUMBER REFERENCES Karta_Anetaresie(Karte_Anetaresie_ID)
);


CREATE TABLE Karta_Anetaresie (
    Karte_Anetaresie_ID NUMBER PRIMARY KEY,
    Klient_ID NUMBER REFERENCES Klienti(Klient_ID),
    Data_Fillimit DATE NOT NULL,
    Data_Mbarimit DATE NOT NULL,
    Historik CLOB
);


CREATE TABLE Grupet_Zbritje (
    Grup_Zbritje_ID NUMBER PRIMARY KEY,
    Klient_ID NUMBER REFERENCES Klienti(Klient_ID),
    Pershkrim VARCHAR2(100),
    Zbritje_Perc NUMBER(5, 2) NOT NULL
);


CREATE TABLE Pika_Parkimi (
    Pike_Parkimi_ID NUMBER PRIMARY KEY,
    Vendodhje VARCHAR2(200) NOT NULL,
    Punonjes_ID NUMBER REFERENCES Punonjes(Punonjes_Id)
);


CREATE TABLE Mjetet (
    Mjet_ID NUMBER PRIMARY KEY,
    Targa VARCHAR2(20) UNIQUE NOT NULL,
    Modeli VARCHAR2(50),
    Klient_ID NUMBER REFERENCES Klienti(Klient_ID)
);


CREATE TABLE Cmimet_Parkimi (
    Cmim_ID NUMBER PRIMARY KEY,
    Pike_Parkimi_ID NUMBER REFERENCES Pika_Parkimi(Pike_Parkimi_ID),
    Ora_Fillimit VARCHAR2(5) NOT NULL, -- Formati: 'HH:MM'
    Ora_Mbarimit VARCHAR2(5) NOT NULL,
    Cmim NUMBER(10, 2) NOT NULL,
    CONSTRAINT chk_ora_format CHECK (
        REGEXP_LIKE(Ora_Fillimit, '^[0-2][0-3]:[0-5][0-9]$') AND 
        REGEXP_LIKE(Ora_Mbarimit, '^[0-2][0-3]:[0-5][0-9]$')
    ),
    CONSTRAINT chk_ora_valid CHECK (Ora_Fillimit < Ora_Mbarimit)
);



CREATE TABLE Abonimet (
    Abonim_ID NUMBER PRIMARY KEY,
    Klient_ID NUMBER REFERENCES Klienti(Klient_ID),
    Pike_Parkimi_ID NUMBER REFERENCES Pika_Parkimi(Pike_Parkimi_ID),
    Tipi VARCHAR2(20) CHECK (Tipi IN ('Mujore', 'Numri_Heresh')),
    Data_Fillimit DATE NOT NULL,
    Data_Mbarimit DATE NOT NULL,
    Numri_Heresh NUMBER
);

-- Krijimi i tabelës Aktiviteti_Parkimit
CREATE TABLE Aktiviteti_Parkimit (
    Aktivitet_ID NUMBER PRIMARY KEY,
    Pike_Parkimi_ID NUMBER REFERENCES Pika_Parkimi(Pike_Parkimi_ID),
    Mjet_ID NUMBER REFERENCES Mjetet(Mjet_ID),
    Data_Hyrjes DATE NOT NULL,
    Data_Daljes DATE,
    Pagese NUMBER(10, 2),
    Klient_ID NUMBER REFERENCES Klienti(Klient_ID),
    Punonjes_ID NUMBER
);

-- Krijimi i tabelës Punonjes
CREATE TABLE Punonjes (
    Punonjes_ID NUMBER PRIMARY KEY,
    Emri VARCHAR2(50) NOT NULL,
    Mbiemri VARCHAR2(50) NOT NULL,
    Nr_Kontakti VARCHAR2(15)
);

-- Krijimi i tabelës Mbyllje_Activity
CREATE TABLE Mbyllje_Activity (
    Mbyllje_ID NUMBER PRIMARY KEY,
    Pike_Parkimi_ID NUMBER REFERENCES Pika_Parkimi(Pike_Parkimi_ID),
    Punonjes_ID NUMBER REFERENCES Punonjes(Punonjes_ID),
    Data DATE NOT NULL,
    Shuma_Arkave NUMBER(10, 2)
);

-- Krijimi i tabelës Faturat
CREATE TABLE Faturat (
    Fature_ID NUMBER PRIMARY KEY,
    Data DATE NOT NULL,
    Shuma NUMBER(10, 2) NOT NULL,
    Status VARCHAR2(20) CHECK (Status IN ('Pozitive', 'Negative')),
    Aktivitet_ID NUMBER REFERENCES Aktiviteti_Parkimit(Aktivitet_ID)
);



CREATE OR REPLACE PROCEDURE Anulo_Fature(
    p_Fature_ID IN NUMBER
) IS
    v_aktivitet_id NUMBER;
    v_shuma NUMBER(10, 2);
BEGIN
    SELECT Aktivitet_ID, Shuma
    INTO v_aktivitet_id, v_shuma
    FROM Faturat
    WHERE Fature_ID = p_Fature_ID;
    
    INSERT INTO Faturat (Data, Shuma, Status, Aktivitet_ID)
    VALUES (SYSDATE, -v_shuma, 'Negative', v_aktivitet_id);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Fatura nuk ekziston.');
END;




CREATE OR REPLACE TRIGGER Kontrollo_Mjet
BEFORE INSERT OR UPDATE ON Aktiviteti_Parkimit
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM Aktiviteti_Parkimit
    WHERE Mjet_ID = :NEW.Mjet_ID
    AND Data_Daljes IS NULL;
    
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Ky mjet eshte aktualisht i parkuar.');
    END IF;
END;







