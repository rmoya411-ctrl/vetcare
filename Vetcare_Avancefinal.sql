-- PROYECTO: VETCARE - CLÍNICA VETERINARIA "HUELLITAS"
-- AVANCE 3: OBJETOS PL/SQL COMPLETOS
-- ESTUDIANTE: RANDY MOYA OBANDO

-- 1. CREACIÓN DE TABLAS

CREATE TABLE Dueno (
    IdDueno NUMBER PRIMARY KEY,
    Nombre VARCHAR2(100),
    Apellido VARCHAR2(100),
    Telefono VARCHAR2(20),
    Correo VARCHAR2(100),
    Direccion VARCHAR2(200)
);

CREATE TABLE Mascota (
    IdMascota NUMBER PRIMARY KEY,
    IdDueno NUMBER,
    Nombre VARCHAR2(100),
    Especie VARCHAR2(50),
    Raza VARCHAR2(50),
    FechaNacimiento DATE,
    Peso NUMBER(5,2),
    CONSTRAINT fk_mascota_dueno FOREIGN KEY (IdDueno) REFERENCES Dueno(IdDueno)
);

CREATE TABLE Veterinario (
    IdVeterinario NUMBER PRIMARY KEY,
    Nombre VARCHAR2(100),
    Apellido VARCHAR2(100),
    Especialidad VARCHAR2(100),
    Telefono VARCHAR2(20),
    Correo VARCHAR2(100)
);

CREATE TABLE Cita (
    IdCita NUMBER PRIMARY KEY,
    IdMascota NUMBER,
    IdVeterinario NUMBER,
    FechaHora TIMESTAMP,
    Motivo VARCHAR2(200),
    Estado VARCHAR2(50),
    CONSTRAINT fk_cita_mascota FOREIGN KEY (IdMascota) REFERENCES Mascota(IdMascota),
    CONSTRAINT fk_cita_veterinario FOREIGN KEY (IdVeterinario) REFERENCES Veterinario(IdVeterinario)
);

CREATE TABLE Tratamiento (
    IdTratamiento NUMBER PRIMARY KEY,
    IdCita NUMBER,
    Descripcion VARCHAR2(200),
    FechaInicio DATE,
    FechaFin DATE,
    Observaciones VARCHAR2(300),
    CONSTRAINT fk_tratamiento_cita FOREIGN KEY (IdCita) REFERENCES Cita(IdCita)
);

CREATE TABLE Medicamento (
    IdMedicamento NUMBER PRIMARY KEY,
    Nombre VARCHAR2(100),
    Descripcion VARCHAR2(200),
    Stock NUMBER,
    Precio NUMBER(10,2),
    FechaVencimiento DATE
);

CREATE TABLE TratamientoMedicamento (
    IdTratamiento NUMBER,
    IdMedicamento NUMBER,
    Dosis VARCHAR2(50),
    Frecuencia VARCHAR2(50),
    CONSTRAINT pk_trat_med PRIMARY KEY (IdTratamiento, IdMedicamento),
    CONSTRAINT fk_tm_tratamiento FOREIGN KEY (IdTratamiento) REFERENCES Tratamiento(IdTratamiento),
    CONSTRAINT fk_tm_medicamento FOREIGN KEY (IdMedicamento) REFERENCES Medicamento(IdMedicamento)
);

-- 2. DATOS DE PRUEBA

INSERT INTO Dueno VALUES (1, 'Juan', 'Perez', '8888-1111', 'juan@email.com', 'San Jose');
INSERT INTO Dueno VALUES (2, 'Maria', 'Lopez', '8888-2222', 'maria@email.com', 'Alajuela');

INSERT INTO Mascota VALUES (1, 1, 'Firulais', 'Perro', 'Labrador', TO_DATE('2018-05-10', 'YYYY-MM-DD'), 25.5);
INSERT INTO Mascota VALUES (2, 2, 'Michi', 'Gato', 'Siames', TO_DATE('2020-08-15', 'YYYY-MM-DD'), 4.2);

INSERT INTO Veterinario VALUES (1, 'Carlos', 'Mora', 'Cirugia', '8888-3333', 'carlos@vet.com');
INSERT INTO Veterinario VALUES (2, 'Ana', 'Rojas', 'Dermatologia', '8888-4444', 'ana@vet.com');

INSERT INTO Medicamento VALUES (1, 'Amoxicilina', 'Antibiotico', 50, 5000, TO_DATE('2027-12-31', 'YYYY-MM-DD'));
INSERT INTO Medicamento VALUES (2, 'Antipulgas', 'Tratamiento externo', 5, 8000, TO_DATE('2026-10-31', 'YYYY-MM-DD'));

INSERT INTO Cita VALUES (1, 1, 1, SYSTIMESTAMP, 'Revision general', 'Completada');
INSERT INTO Cita VALUES (2, 2, 2, SYSTIMESTAMP, 'Problema de piel', 'Programada');

COMMIT;

-- 3. FUNCIÓN: CALCULAR EDAD DE LA MASCOTA

CREATE OR REPLACE FUNCTION fn_edad_mascota (p_id_mascota NUMBER)
RETURN NUMBER IS
    v_edad NUMBER;
BEGIN
    SELECT TRUNC(MONTHS_BETWEEN(SYSDATE, FechaNacimiento) / 12)
    INTO v_edad
    FROM Mascota WHERE IdMascota = p_id_mascota;
    RETURN v_edad;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN NULL;
END;
/

-- 4. FUNCIÓN: CONTAR TRATAMIENTOS DE UNA MASCOTA

CREATE OR REPLACE FUNCTION fn_total_tratamientos (p_id_mascota NUMBER)
RETURN NUMBER IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM Tratamiento t
    JOIN Cita c ON t.IdCita = c.IdCita
    WHERE c.IdMascota = p_id_mascota;
    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 0;
END;
/

-- 5. VISTA: CITAS COMPLETAS

CREATE OR REPLACE VIEW vw_citas_completas AS
SELECT c.IdCita, m.Nombre AS Mascota, v.Nombre AS Veterinario, 
       c.FechaHora, c.Motivo, c.Estado
FROM Cita c
JOIN Mascota m ON c.IdMascota = m.IdMascota
JOIN Veterinario v ON c.IdVeterinario = v.IdVeterinario;
/

-- 6. VISTA: MEDICAMENTOS CON STOCK BAJO

CREATE OR REPLACE VIEW vw_medicamentos_stock_bajo AS
SELECT IdMedicamento, Nombre, Stock, Precio, FechaVencimiento
FROM Medicamento
WHERE Stock < 10;
/

-- 7. PAQUETE: PKG_VETERINARIA

CREATE OR REPLACE PACKAGE pkg_veterinaria AS
    PROCEDURE registrar_cita (
        p_id NUMBER, 
        p_mascota NUMBER, 
        p_vet NUMBER, 
        p_fecha TIMESTAMP, 
        p_motivo VARCHAR2
    );
    
    PROCEDURE listar_duenos (
        p_cursor OUT SYS_REFCURSOR
    );
    
    PROCEDURE listar_citas (
        p_cursor OUT SYS_REFCURSOR
    );
    
    FUNCTION total_tratamientos (
        p_id_mascota NUMBER
    ) RETURN NUMBER;
END pkg_veterinaria;
/

CREATE OR REPLACE PACKAGE BODY pkg_veterinaria AS

    PROCEDURE registrar_cita (
        p_id NUMBER, 
        p_mascota NUMBER, 
        p_vet NUMBER, 
        p_fecha TIMESTAMP, 
        p_motivo VARCHAR2
    ) IS
    BEGIN
        INSERT INTO Cita (IdCita, IdMascota, IdVeterinario, FechaHora, Motivo, Estado) 
        VALUES (p_id, p_mascota, p_vet, p_fecha, p_motivo, 'Programada');
        COMMIT;
    END;

    PROCEDURE listar_duenos (
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT IdDueno, Nombre, Apellido, Telefono, Correo, Direccion FROM Dueno;
    END;

    PROCEDURE listar_citas (
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
        SELECT IdCita, IdMascota, IdVeterinario, FechaHora, Motivo, Estado FROM Cita;
    END;

    FUNCTION total_tratamientos (
        p_id_mascota NUMBER
    ) RETURN NUMBER IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_total
        FROM Tratamiento t
        JOIN Cita c ON t.IdCita = c.IdCita
        WHERE c.IdMascota = p_id_mascota;
        RETURN v_total;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN 0;
    END;

END pkg_veterinaria;
/

-- 8. TRIGGER: DESCONTAR STOCK

CREATE OR REPLACE TRIGGER trg_descontar_stock
AFTER INSERT ON TratamientoMedicamento
FOR EACH ROW
BEGIN
    UPDATE Medicamento
    SET Stock = Stock - 1
    WHERE IdMedicamento = :NEW.IdMedicamento;
END;
/

-- 9. CURSOR EXPLÍCITO: RECORRER MASCOTAS Y MOSTRAR SUS TRATAMIENTOS

SET SERVEROUTPUT ON;

DECLARE
    CURSOR c_mascotas IS
        SELECT m.IdMascota, m.Nombre AS NombreMascota, d.Nombre AS NombreDueno
        FROM Mascota m
        JOIN Dueno d ON m.IdDueno = d.IdDueno;
    
    v_id NUMBER;
    v_mascota VARCHAR2(100);
    v_dueno VARCHAR2(100);
    v_total_trat NUMBER;
BEGIN
    OPEN c_mascotas;
    
    LOOP
        FETCH c_mascotas INTO v_id, v_mascota, v_dueno;
        EXIT WHEN c_mascotas%NOTFOUND;
        
        v_total_trat := fn_total_tratamientos(v_id);
        
        DBMS_OUTPUT.PUT_LINE('Mascota: ' || v_mascota || 
                             ' | Dueño: ' || v_dueno || 
                             ' | Tratamientos: ' || v_total_trat);
    END LOOP;
    
    CLOSE c_mascotas;
END;
/
