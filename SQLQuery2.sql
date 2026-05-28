USE tienditaUAMDB;
GO

DROP TABLE IF EXISTS INSCRIPCION;
DROP TABLE IF EXISTS ESTUDIANTE;
DROP TABLE IF EXISTS MATERIA;
DROP TABLE IF EXISTS CARRERA;
GO

-- 02. TABLAS INDEPENDIENTES

CREATE TABLE CARRERA (
    id_carrera INT IDENTITY(1,1) PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    modalidad NVARCHAR(20) NOT NULL,
    duracion_anios TINYINT NOT NULL,

    CONSTRAINT ck_modalidad_carrera
    CHECK (modalidad IN (N'Presencial', N'Virtual', N'Semipresencial'))
);
GO

CREATE TABLE MATERIA (
    id_materia INT IDENTITY(1,1),
    nombre NVARCHAR(100) NOT NULL,
    creditos TINYINT NOT NULL,
    semestre TINYINT NOT NULL,

    CONSTRAINT pk_materia PRIMARY KEY (id_materia),

    CONSTRAINT ck_creditos_positivos
    CHECK (creditos > 0),

    CONSTRAINT ck_semestre
    CHECK (semestre BETWEEN 1 AND 10)
);
GO

-- 03. TABLA ESTUDIANTE

CREATE TABLE ESTUDIANTE (
    id_estudiante INT IDENTITY(1,1) PRIMARY KEY,
    carnet NVARCHAR(10) NOT NULL UNIQUE,
    nombre_completo NVARCHAR(150) NOT NULL,
    fecha_nacimiento DATE NULL,
    email NVARCHAR(100) NOT NULL UNIQUE,
    id_carrera INT NOT NULL,

    CONSTRAINT fk_estudiante_carrera
    FOREIGN KEY (id_carrera)
    REFERENCES CARRERA(id_carrera)
    ON DELETE NO ACTION
    ON UPDATE CASCADE
);
GO

-- 04. TABLA INSCRIPCION

CREATE TABLE INSCRIPCION (
    id_inscripcion INT IDENTITY(1,1) PRIMARY KEY,
    id_estudiante INT NOT NULL,
    id_materia INT NOT NULL,
    nota_final DECIMAL(4,2) NULL,
    periodo NVARCHAR(3) NOT NULL,
    anio SMALLINT NOT NULL,

    CONSTRAINT fk_inscripcion_estudiante
    FOREIGN KEY (id_estudiante)
    REFERENCES ESTUDIANTE(id_estudiante),

    CONSTRAINT fk_inscripcion_materia
    FOREIGN KEY (id_materia)
    REFERENCES MATERIA(id_materia),

    CONSTRAINT ck_periodo_valido
    CHECK (periodo IN (N'I', N'II', N'III')),

    CONSTRAINT ck_anio_valido
    CHECK (anio BETWEEN 2000 AND 2099),

    CONSTRAINT uq_inscripcion
    UNIQUE (id_estudiante, id_materia, anio, periodo)
);
GO

-- 05. AGREGAR COLUMNAS

ALTER TABLE ESTUDIANTE
ADD telefono NVARCHAR(20) NULL;
GO

ALTER TABLE ESTUDIANTE
ADD estado NVARCHAR(10) NOT NULL DEFAULT N'Activo';
GO

ALTER TABLE ESTUDIANTE
ADD CONSTRAINT ck_estado_valido
CHECK (estado IN (N'Activo', N'Inactivo'));
GO

ALTER TABLE MATERIA
ADD descripcion NVARCHAR(MAX) NULL;
GO

-- 06. MODIFICAR Y RENOMBRAR

ALTER TABLE ESTUDIANTE
ALTER COLUMN telefono NVARCHAR(25) NULL;
GO

EXEC sp_rename 
    N'CARRERA.duracion_anios',
    N'duracion',
    N'COLUMN';
GO

ALTER TABLE INSCRIPCION
ALTER COLUMN nota_final DECIMAL(5,2) NULL;
GO

-- 07. RESTRICCIONES E ÍNDICES

ALTER TABLE CARRERA
ADD CONSTRAINT ck_duracion_carrera
CHECK (duracion BETWEEN 3 AND 6);
GO

CREATE NONCLUSTERED INDEX IX_estudiante_email
ON ESTUDIANTE(email);
GO

ALTER TABLE MATERIA
DROP CONSTRAINT ck_semestre;
GO

ALTER TABLE MATERIA
ADD CONSTRAINT ck_semestre_valido
CHECK (semestre BETWEEN 1 AND 10);
GO

-- 08. ELIMINAR COLUMNA DESCRIPCION

ALTER TABLE MATERIA
DROP COLUMN descripcion;
GO

-- DATOS DE PRUEBA

INSERT INTO CARRERA(nombre, modalidad, duracion)
VALUES
(N'Ingeniería en Sistemas', N'Presencial', 5),
(N'Administración', N'Virtual', 4),
(N'Contabilidad', N'Semipresencial', 4);
GO

INSERT INTO MATERIA(nombre, creditos, semestre)
VALUES
(N'Base de Datos', 4, 4),
(N'Programación', 5, 3),
(N'Redes', 4, 5);
GO

INSERT INTO ESTUDIANTE(carnet, nombre_completo, fecha_nacimiento, email, id_carrera)
VALUES
(N'20250001', N'Juan Pérez', '2004-05-10', N'juan@uam.edu.ni', 1);
GO

INSERT INTO INSCRIPCION(id_estudiante, id_materia, nota_final, periodo, anio)
VALUES
(1, 1, NULL, N'I', 2026);
GO

-- CONSULTAS DE VERIFICACIÓN

SELECT * FROM CARRERA;
SELECT * FROM MATERIA;
SELECT * FROM ESTUDIANTE;
SELECT * FROM INSCRIPCION;
GO