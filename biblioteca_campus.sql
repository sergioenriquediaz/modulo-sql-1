-- =====================================================================
-- Taller - Ejercicio 2: Biblioteca Campus
-- Motor: MySQL 8
-- El script se puede ejecutar completo de arriba hacia abajo y
-- volver a ejecutar (empieza con DROP DATABASE IF EXISTS).
-- =====================================================================


-- =====================================================================
-- PARTE 1. DDL
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1.1 Crear la base de datos biblioteca_campus y seleccionarla
-- ---------------------------------------------------------------------
DROP DATABASE IF EXISTS biblioteca_campus;
CREATE DATABASE biblioteca_campus
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE biblioteca_campus;

-- ---------------------------------------------------------------------
-- 1.2 Tablas autor y libro (libro se crea después de autor por la FK)
-- ---------------------------------------------------------------------
CREATE TABLE autor (
    id            INT          NOT NULL,
    nombre        VARCHAR(100) NOT NULL,
    nacionalidad  VARCHAR(50)  NOT NULL,
    PRIMARY KEY (id)
);

CREATE TABLE libro (
    id        INT          NOT NULL,
    titulo    VARCHAR(150) NOT NULL,
    genero    VARCHAR(50)  NOT NULL,
    anio      INT          NOT NULL,
    id_autor  INT          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_libro_autor
        FOREIGN KEY (id_autor) REFERENCES autor (id)
);

-- ---------------------------------------------------------------------
-- 1.3 Tabla socio SIN llave primaria; luego se agrega con ALTER TABLE
-- ---------------------------------------------------------------------
CREATE TABLE socio (
    id        INT          NOT NULL,
    nombre    VARCHAR(100) NOT NULL,
    programa  VARCHAR(100) NOT NULL,
    telefono  VARCHAR(10)
);

ALTER TABLE socio ADD PRIMARY KEY (id);

-- ---------------------------------------------------------------------
-- 1.4 Ampliar telefono a VARCHAR(15) para admitir el indicativo +57
-- ---------------------------------------------------------------------
ALTER TABLE socio MODIFY telefono VARCHAR(15);

-- ---------------------------------------------------------------------
-- 1.5 Agregar a libro la columna ejemplares (INT, por defecto 1)
-- ---------------------------------------------------------------------
ALTER TABLE libro ADD COLUMN ejemplares INT NOT NULL DEFAULT 1;

-- ---------------------------------------------------------------------
-- 1.6 Tabla prestamo: id autoincremental, fecha_devolucion admite NULL
--     y dos FOREIGN KEY (hacia libro y hacia socio)
-- ---------------------------------------------------------------------
CREATE TABLE prestamo (
    id                INT  NOT NULL AUTO_INCREMENT,
    id_libro          INT  NOT NULL,
    id_socio          INT  NOT NULL,
    fecha_prestamo    DATE NOT NULL,
    fecha_devolucion  DATE NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_prestamo_libro
        FOREIGN KEY (id_libro) REFERENCES libro (id),
    CONSTRAINT fk_prestamo_socio
        FOREIGN KEY (id_socio) REFERENCES socio (id)
);

-- Verificación de la estructura
SHOW TABLES;
DESCRIBE autor;
DESCRIBE libro;
DESCRIBE socio;
DESCRIBE prestamo;


-- =====================================================================
-- PARTE 2. DML
-- =====================================================================

-- ---------------------------------------------------------------------
-- 2.1 Inserción de datos (orden: autor -> libro -> socio -> prestamo)
-- ---------------------------------------------------------------------

-- 5 autores
INSERT INTO autor (id, nombre, nacionalidad) VALUES
    (1, 'Gabriel García Márquez', 'Colombiana'),
    (2, 'Julio Cortázar',         'Argentina'),
    (3, 'Isabel Allende',         'Chilena'),
    (4, 'Laura Restrepo',         'Colombiana'),
    (5, 'Abraham Silberschatz',   'Estadounidense');

-- 9 libros
INSERT INTO libro (id, titulo, genero, anio, id_autor, ejemplares) VALUES
    (101, 'Cien años de soledad',                'Novela',     1967, 1, 3),
    (102, 'El amor en los tiempos del cólera',   'Novela',     1985, 1, 2),
    (103, 'La mala hora',                        'Novela',     1962, 1, 1),
    (104, 'Rayuela',                             'Novela',     1963, 2, 2),
    (105, 'La casa de los espíritus',            'Novela',     1982, 3, 3),
    (106, 'Eva Luna',                            'Novela',     1987, 3, 1),
    (107, 'Delirio',                             'Novela',     2004, 4, 2),
    (108, 'Fundamentos de bases de datos',       'Tecnología', 2006, 5, 4),
    (109, 'Fundamentos de sistemas operativos',  'Tecnología', 2005, 5, 2);

-- 6 socios (estudiantes)
INSERT INTO socio (id, nombre, programa, telefono) VALUES
    (1, 'Laura Gómez',      'Ingeniería de Sistemas', '3001234567'),
    (2, 'Carlos Pérez',     'Derecho',                '3109876543'),
    (3, 'María Rodríguez',  'Psicología',             '3204567890'),
    (4, 'Jorge Martínez',   'Ingeniería Industrial',  '3156665544'),
    (5, 'Valentina Torres', 'Comunicación Social',    '3012223344'),
    (6, 'Andrés Ramírez',   'Administración',         '3167778899');

-- 12 préstamos (el id lo asigna AUTO_INCREMENT: 1 a 12)
-- fecha_devolucion = NULL significa que el libro no se ha devuelto
INSERT INTO prestamo (id_libro, id_socio, fecha_prestamo, fecha_devolucion) VALUES
    (101, 1, '2026-11-02', '2026-11-12'),  -- 1
    (108, 3, '2026-11-03', '2026-11-10'),  -- 2
    (102, 2, '2026-11-04', NULL),          -- 3
    (105, 5, '2026-11-05', '2026-11-15'),  -- 4
    (104, 2, '2026-11-06', NULL),          -- 5  Carlos - Rayuela
    (109, 4, '2026-11-07', '2026-11-14'),  -- 6
    (103, 1, '2026-11-09', '2026-11-20'),  -- 7
    (107, 3, '2026-11-12', NULL),          -- 8
    (108, 4, '2026-11-18', NULL),          -- 9
    (106, 5, '2026-11-19', '2026-11-28'),  -- 10
    (101, 1, '2026-11-25', NULL),          -- 11
    (109, 6, '2026-11-20', '2026-11-27');  -- 12 Andrés

-- Verificación de los datos insertados
SELECT * FROM autor;
SELECT * FROM libro;
SELECT * FROM socio;
SELECT * FROM prestamo;

-- ---------------------------------------------------------------------
-- 2.2 Carlos devolvió "Rayuela" el 2026-11-16 (préstamo 5)
-- ---------------------------------------------------------------------
UPDATE prestamo
SET    fecha_devolucion = '2026-11-16'
WHERE  id = 5;

SELECT * FROM prestamo WHERE id = 5;

-- ---------------------------------------------------------------------
-- 2.3 Jorge (socio 4) registró su teléfono +573186665544
--     (cabe porque en 1.4 se amplió el campo a VARCHAR(15))
-- ---------------------------------------------------------------------
UPDATE socio
SET    telefono = '+573186665544'
WHERE  id = 4;

SELECT * FROM socio WHERE id = 4;

-- ---------------------------------------------------------------------
-- 2.4 Un ejemplar más de cada libro de Tecnología, en UNA sola sentencia
--     Afecta 2 filas: 108 (4 -> 5) y 109 (2 -> 3)
-- ---------------------------------------------------------------------
UPDATE libro
SET    ejemplares = ejemplares + 1
WHERE  genero = 'Tecnología';

SELECT id, titulo, genero, ejemplares FROM libro WHERE genero = 'Tecnología';

-- ---------------------------------------------------------------------
-- 2.5 Andrés (socio 6) se retira: primero sus préstamos, luego el socio
--
-- ¿Por qué importa el orden?
-- La tabla prestamo tiene una FOREIGN KEY (fk_prestamo_socio) que apunta
-- a socio(id). Por integridad referencial, MySQL no permite borrar un
-- socio que todavía tiene préstamos asociados, porque esos préstamos
-- quedarían apuntando a un socio inexistente (registros huérfanos).
-- Si se intenta borrar primero el socio, MySQL rechaza la operación con
-- el error 1451 ("Cannot delete or update a parent row: a foreign key
-- constraint fails"). Por eso se eliminan primero los registros hijos
-- (préstamos) y después el registro padre (socio).
-- ---------------------------------------------------------------------
DELETE FROM prestamo WHERE id_socio = 6;
DELETE FROM socio    WHERE id = 6;

SELECT * FROM socio;
SELECT * FROM prestamo;


-- =====================================================================
-- PARTE 3. DQL
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q1. Libros publicados antes de 1980, del más antiguo al más reciente
--     Resultado esperado: 3 filas (1962, 1963, 1967)
-- ---------------------------------------------------------------------
SELECT id, titulo, genero, anio
FROM   libro
WHERE  anio < 1980
ORDER  BY anio ASC;

-- ---------------------------------------------------------------------
-- Q2. Novelas publicadas en 1980 o después
--     Resultado esperado: 4 filas
-- ---------------------------------------------------------------------
SELECT id, titulo, genero, anio
FROM   libro
WHERE  genero = 'Novela'
  AND  anio >= 1980;

-- ---------------------------------------------------------------------
-- Q3. Libros que NO son novelas O que tienen 3 ejemplares o más
--     Resultado esperado: 4 filas
-- ---------------------------------------------------------------------
SELECT id, titulo, genero, ejemplares
FROM   libro
WHERE  NOT genero = 'Novela'
   OR  ejemplares >= 3;

-- ---------------------------------------------------------------------
-- Q4. Préstamos pendientes por devolver
--     Resultado esperado: 4 filas (préstamos 3, 8, 9 y 11)
-- ---------------------------------------------------------------------
SELECT id, id_libro, id_socio, fecha_prestamo, fecha_devolucion
FROM   prestamo
WHERE  fecha_devolucion IS NULL;
