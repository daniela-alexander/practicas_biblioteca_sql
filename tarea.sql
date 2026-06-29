-- ========================= -- Reinicio del esquema -- ========================= 
DROP SCHEMA IF EXISTS biblioteca CASCADE; 
CREATE SCHEMA biblioteca; 

SET search_path TO biblioteca, public;

 -- ========================= -- Dominios para IDs tipados -- ========================= 
CREATE DOMAIN biblioteca.ID_USUARIO AS CHAR(6 ) NOT NULL 
    CHECK (VALUE ~ '^U-\d{4}$'); 
 
CREATE DOMAIN biblioteca.ID_LIBRO AS CHAR(6) NOT NULL 
    CHECK (VALUE ~ '^L-\d{4}$'); 
 
CREATE DOMAIN biblioteca.ID_PRESTAMO AS CHAR(6) NOT NULL 
    CHECK (VALUE ~ '^P-\d{4}$'); 
	
 -- ========================= -- Tabla: Usuario -- ========================= 
CREATE TABLE biblioteca.usuario ( 
    id_usuario biblioteca.ID_USUARIO PRIMARY KEY, 
    nombre     VARCHAR(30) NOT NULL, 
    apellido   VARCHAR(30) NOT NULL, 
    email      TEXT NOT NULL, 
    tipo       VARCHAR(15) NOT NULL CHECK (tipo IN ('ESTUDIANTE','PROFESOR')), 
    alta_en    DATE NOT NULL DEFAULT CURRENT_DATE, 
    estado     VARCHAR(10) NOT NULL DEFAULT 'ACTIVO' CHECK (estado IN ('ACTIVO','INACTIVO'))
); 
 -- ===================== -- index -- ======================================
CREATE UNIQUE INDEX uq_usuario_email_ci
ON biblioteca.usuario (LOWER(email));

 -- ========================= -- Tabla: Libro -- ========================= 
CREATE TABLE biblioteca.libro ( 
    id_libro     biblioteca.ID_LIBRO PRIMARY KEY, 
    titulo       VARCHAR(100) NOT NULL, 
    autor        VARCHAR(50) NOT NULL, 
    genero       VARCHAR(30) NOT NULL, 
    anio_pub     INT CHECK (anio_pub > 0), 
    isbn         CHAR(13) UNIQUE NOT NULL CHECK (isbn ~ '^[0-9]{13}$'), 
    ejemplares   INT NOT NULL CHECK (ejemplares >= 0) 
); 

 -- ========================= -- Tabla: Prestamo -- ========================= 
CREATE TABLE biblioteca.prestamo ( 
    id_prestamo   biblioteca.ID_PRESTAMO PRIMARY KEY, 
    fk_usuario    biblioteca.ID_USUARIO NOT NULL, 
    fk_libro      biblioteca.ID_LIBRO NOT NULL, 
    fecha_prest   DATE NOT NULL, 
    fecha_max_dev DATE NOT NULL, 
    estado        VARCHAR(12) NOT NULL DEFAULT 'EN_CURSO' 
                  CHECK (estado IN ('EN_CURSO','DEVUELTO','PENALIZADO')), 
    CONSTRAINT fk_prestamo_usuario FOREIGN KEY (fk_usuario) 
        REFERENCES biblioteca.usuario (id_usuario) 
        ON UPDATE CASCADE ON DELETE RESTRICT, 
    CONSTRAINT fk_prestamo_libro FOREIGN KEY (fk_libro) 
        REFERENCES biblioteca.libro (id_libro) 
        ON UPDATE CASCADE ON DELETE RESTRICT, 
    CONSTRAINT chk_prestamo_fechas CHECK (fecha_prest < fecha_max_dev) 
); 

 -- ========================= -- Tabla: Devolucion -- ========================= 
CREATE TABLE biblioteca.devolucion ( 
    id_devolucion SERIAL PRIMARY KEY, 
    fk_prestamo   biblioteca.ID_PRESTAMO NOT NULL UNIQUE, 
    fecha_real    DATE NOT NULL, 
    observaciones VARCHAR(200), 
    CONSTRAINT fk_devolucion_prestamo FOREIGN KEY (fk_prestamo) 
        REFERENCES biblioteca.prestamo (id_prestamo) 
        ON UPDATE CASCADE ON DELETE CASCADE 
); 

-- ========================== -- Tabla: Género -- ====================================== --
CREATE TABLE biblioteca.genero(
	id_genero SERIAL PRIMARY KEY,
	nombre VARCHAR(100) NOT NULL,
	nacionalidad VARCHAR (50)
);

-- ========================= -- Tabla intermedia -- ==================================== --
CREATE TABLE biblioteca.libro_autor(
	fk_libro biblioteca.ID_LIBRO NOT NULL,
	fk_autor INT NOT NULL,
	PRIMARY KEY (fk_libro, fk_autor),
	FOREIGN KEY (fk_libro)
		REFERENCES biblioteca.libro(id_libro),
	FOREIGN KEY (fk_autor)
		REFERENCES biblioteca.autor(id_autor)
);

-- ========================= -- Tabla: Autor -- =========================================
CREATE TABLE biblioteca.autor(
	id_autor SERIAL PRIMARY KEY,
	nombre VARCHAR(50) NOT NULL UNIQUE
);

-- ======================== -- Tabla: Reserva -- ========================================
CREATE TABLE biblioteca.reserva (
	id_reserva SERIAL PRIMARY KEY,
	fk_usuario biblioteca.ID_USUARIO NOT NULL,
	fk_libro biblioteca.ID_LIBRO NOT NULL,
	fecha_reserva DATE NOT NULL,
	estado VARCHAR(15)
		CHECK (estado IN ('PENDIENTE','ATENDIDA','CANCELADA')),
	FOREIGN KEY (fk_usuario) REFERENCES biblioteca.usuario(id_usuario),
	FOREIGN KEY (fk_libro) REFERENCES biblioteca.libro(id_libro)
);

-- ====================== Tabla: Sanciones -- ===========================================
CREATE TABLE biblioteca.sancion (
	id_sancion SERIAL PRIMARY KEY,
	fk_usuario biblioteca.ID_USUARIO NOT NULL,
	fecha_inicio DATE NOT NULL,
	fecha_fin DATE NOT NULL,
	motivo VARCHAR(200),
	activa BOOLEAN DEFAULT TRUE,
	FOREIGN KEY (fk_usuario) REFERENCES biblioteca.usuario(id_usuario)
);
	
 -- ========================= -- Restricciones adicionales -- ========================= 
 -- Evitar que un mismo usuario tenga más de un préstamo activo del mismo libro 
CREATE UNIQUE INDEX uq_usuario_libro_activo 
    ON biblioteca.prestamo (fk_usuario, fk_libro) 
    WHERE estado = 'EN_CURSO';
	
-- ========================== ÍNDICES DE BÚSQUEDAS =======================================
CREATE INDEX idx_libro_titulo
ON biblioteca.libro(titulo);

CREATE INDEX idx_libro_isbn
ON biblioteca.libro(isbn);

CREATE INDEX idx_usuario_apellido
ON biblioteca.usuario(apellido);

CREATE INDEX idx_usuario_email
ON biblioteca.usuario(email);

-- ========================= VISTAS -- =====================================
CREATE VIEW biblioteca.vw_libros_disponibles AS
SELECT
    l.titulo,
    g.nombre AS genero,
    l.ejemplares
FROM biblioteca.libro l
JOIN biblioteca.genero g
ON l.fk_genero = g.id_genero;

-- ========================= PRÉSTAMOS ACTIVOS -- ===========================
CREATE VIEW biblioteca.vw_prestamos_activos AS
SELECT
    u.nombre || ' ' || u.apellido AS usuario,
    l.titulo,
    p.fecha_prest,
    p.fecha_max_dev
FROM biblioteca.prestamo p
JOIN biblioteca.usuario u
ON p.fk_usuario = u.id_usuario
JOIN biblioteca.libro l
ON p.fk_libro = l.id_libro
WHERE p.estado = 'EN_CURSO';

-- ========================= 1) USUARIOS (5) -- ========================= 
INSERT INTO biblioteca.usuario (id_usuario, nombre, apellido, email, tipo, alta_en, estado) VALUES 
('U-0001','Ana','López','ana@uni.com','ESTUDIANTE','2025-01-10','ACTIVO'), 
('U-0002','Bruno','Martín','bruno.martin@uni.com','ESTUDIANTE','2025-02-05','ACTIVO'), 
('U-0003','Carmen','Ruiz','carmen.ruiz@uni.com','PROFESOR','2024-11-20','ACTIVO'), 
('U-0004','Diego','Santos','diego.santos@uni.com','ESTUDIANTE','2025-03-01','INACTIVO'), 
('U-0005','Elena','García','elena.garcia@uni.com','PROFESOR','2025-04-12','ACTIVO'); 

-- ========================= -- 2) LIBROS (5) -- ========================= 
INSERT INTO biblioteca.libro (id_libro, titulo, autor, genero, anio_pub, isbn, ejemplares) VALUES 
('L-0001','Bases de Datos con PostgreSQL','J. Stone','Tecnología',2021,'9781234567890',3), 
('L-0002','Introducción a la IA','M. Vega','Tecnología',2023,'9780987654321',2), 
('L-0003','Álgebra Lineal Moderna','K. Álvaro','Matemáticas',2019,'9781111111111',4), 
('L-0004','Historia del Arte','L. Bermejo','Arte',2015,'9782222222222',1), 
('L-0005','Escritura Académica','P. Núñez','Metodología',2020,'9783333333333',2); 

-- ========================= -- 3) PRÉSTAMOS (10) -- -- ========================= 
INSERT INTO biblioteca.prestamo (id_prestamo, fk_usuario, fk_libro, fecha_prest, fecha_max_dev, estado) VALUES -- EN_CURSO 
('P-0001','U-0001','L-0001','2025-09-01','2025-09-15','EN_CURSO'), 
('P-0002','U-0002','L-0002','2025-08-20','2025-09-05','EN_CURSO'), 
('P-0003','U-0003','L-0003','2025-08-25','2025-09-10','EN_CURSO'), 
('P-0004','U-0005','L-0001','2025-09-02','2025-09-16','EN_CURSO'), 
('P-0005','U-0005','L-0005','2025-08-28','2025-09-12','EN_CURSO'), -- DEVUELTO 
('P-0006','U-0001','L-0002','2025-07-01','2025-07-15','DEVUELTO'), 
('P-0007','U-0002','L-0003','2025-06-10','2025-06-24','DEVUELTO'), 
('P-0008','U-0003','L-0004','2025-05-05','2025-05-19','DEVUELTO'), -- PENALIZADO (entregado tarde o pendiente sanción) 
('P-0009','U-0001','L-0005','2025-06-20','2025-07-04','PENALIZADO'), -- DEVUELTO (otro historial distinto) 
('P-0010','U-0002','L-0001','2025-04-10','2025-04-24','DEVUELTO'); 

-- ========================= -- 4) DEVOLUCIONES (para préstamos DEVUELTO y un caso penalizado) -- ========================= 
INSERT INTO biblioteca.devolucion (fk_prestamo, fecha_real, observaciones) VALUES 
('P-0006','2025-07-10','Devuelto en buen estado'), 
('P-0007','2025-06-22','Leve desgaste en cubierta'), 
('P-0008','2025-05-30','Retraso justificado'), 
('P-0010','2025-04-20','Ok'); -- Si quieres registrar que el penalizado se devolvió tarde: -- (en el esquema actual no se fuerza a que PENALIZADO tenga devolución, -- pero puedes documentarlo así) 

INSERT INTO biblioteca.devolucion (fk_prestamo, fecha_real, observaciones) VALUES 
('P-0009','2025-07-20','Devolución tardía: aplicar sanción');

-- ======================== INSERTAR GÉNEROS -- ===================================== 
INSERT INTO genero(nombre) VALUES ('Tecnología'),
INSERT INTO genero(nombre) VALUES ('Matemáticas'),
INSERT INTO genero(nombre) VALUES ('Arte'),
INSERT INTO genero(nombre) VALUES ('Metodología'),
INSERT INTO genero(nombre) VALUES ('Literatura');

-- ======================= INSERTAR AUTORES -- =======================================
INSERT INTO biblioteca.autor(nombre,nacionalidad) VALUES ('J. Stone','Estados Unidos'),
INSERT INTO biblioteca.autor(nombre,nacionalidad) VALUES ('M. Vega','España'),
INSERT INTO biblioteca.autor(nombre,nacionalidad) VALUES ('K. Álvaro','Argentina'),
INSERT INTO biblioteca.autor(nombre,nacionalidad) VALUES ('L. Bermejo','España'),
INSERT INTO biblioteca.autor(nombre,nacionalidad) VALUES ('P. Núñez','México'),

-- ======================= RELACIÓN CON LOS LIBROS -- ================================
INSERT INTO biblioteca.libro_autor VALUES ('L-0001',1),
INSERT INTO biblioteca.libro_autor VALUES ('L-0002',2),
INSERT INTO biblioteca.libro_autor VALUES ('L-0003',3),
INSERT INTO biblioteca.libro_autor VALUES ('L-0004',4),
INSERT INTO biblioteca.libro_autor VALUES ('L-0005',5),

-- ======================= AÑADIR CLAVE FORÁNEA LIBRO -- =============================
ALTER TABLE biblioteca.libro ADD COLUMN fk_genero INT;
ALTER TABLE biblioteca.libro ADD CONSTRAINT fk_libro_genero FOREIGN KEY (fk_genero) REFERENCES biblioteca.genero(id_genero);

-- ======================= REGISTROS -- ==================================
ALTER TABLE biblioteca.usuario ADD COLUMN created_at TIMESTAMP DEFAULT NOW();
ALTER TABLE biblioteca.libro ADD COLUMN created_at TIMESTAMP DEFAULT NOW();
ALTER TABLE biblioteca.prestamo ADD COLUMN created_at TIMESTAMP DEFAULT NOW();
ALTER TABLE biblioteca.devolucion ADD COLUMN created_at TIMESTAMP DEFAULT NOW();

-- ======================= INFO DE CONTACTO / DATOS ===========================
ALTER TABLE biblioteca.usuario ADD COLUMN telefono VARCHAR(15);
ALTER TABLE biblioteca.usuario ADD COLUMN direccion VARCHAR(200)

-- ======================= MODIFICACIÓN TAMAÑO TÍTULO =========================
ALTER TABLE biblioteca.libro ALTER COLUMN titulo TYPE VARCHAR(200);

-- ======================= RESTRICCIONES ======================================
ALTER TABLE biblioteca.usuario ADD CONSTRAINT chk_usuario_telefono CHECK (telefono ~ '^[0-9]{9}$'); 
ALTER TABLE biblioteca.reserva ADD CONSTRAINT chk_fecha_reserva CHECK (fecha_reserva <= CURRENT_DATE);
ALTER TABLE biblioteca.sancion ADD CONSTRAINT chk_fechas_sancion CHECK (fecha_fin > fecha_inicio);

-- ======================= ACTUALIZAR LIBROS EXISTENTES -- ==================== 
UPDATE biblioteca.libro set fk_genero = 1 WHERE id_libro = 'L-0001';
UPDATE biblioteca.libro set fk_genero = 1 WHERE id_libro = 'L-0002';
UPDATE biblioteca.libro set fk_genero = 2 WHERE id_libro = 'L-0003';
UPDATE biblioteca.libro set fk_genero = 3 WHERE id_libro = 'L-0004';
UPDATE biblioteca.libro set fk_genero = 4 WHERE id_libro = 'L-0005';

-- ======================= ELIMINAR COLUMNA GENERO DE LIBRO -- ================
ALTER TABLE biblioteca.libro 
DROP COLUMN genero; 

-- ======================= ELIMINAR COLUMNA AUTOR DE LIBRO -- ================
ALTER TABLE biblioteca.libro
DROP COLUMN autor; 

-- ======================= ELIMINAR AÑO LIBRO =================================
ALTER TABLE biblioteca.libro
DROP COLUMN anio_pub; 
