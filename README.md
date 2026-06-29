# 📚 Sistema de Gestión de Biblioteca - Base de Datos PostgreSQL

## 📋 Descripción del proyecto

Este proyecto consiste en el diseño e implementación de una base de datos relacional para la gestión de una biblioteca utilizando PostgreSQL. El sistema permite administrar usuarios, libros, préstamos, devoluciones, reservas, sanciones, autores y géneros literarios, garantizando la integridad y consistencia de los datos mediante restricciones, claves foráneas, índices y vistas.

El objetivo principal es simular el funcionamiento de una biblioteca académica, facilitando el control de préstamos, devoluciones y gestión del catálogo bibliográfico.

---

## 🎯 Objetivos

* Diseñar un esquema relacional normalizado.
* Implementar restricciones de integridad.
* Gestionar relaciones uno a muchos y muchos a muchos.
* Optimizar búsquedas mediante índices.
* Crear vistas para consultas frecuentes.
* Aplicar dominios personalizados para identificadores.
* Administrar préstamos, devoluciones, reservas y sanciones.

---

## 🛠️ Tecnologías utilizadas

* **PostgreSQL**
* **SQL DDL**
* **SQL DML**
* **Índices**
* **Vistas**
* **Restricciones CHECK**
* **Claves primarias y foráneas**

---

## 📂 Estructura de la base de datos

El esquema principal es:

```sql
biblioteca
```

### Entidades principales

| Tabla       | Descripción                             |
| ----------- | --------------------------------------- |
| usuario     | Información de los usuarios registrados |
| libro       | Catálogo de libros disponibles          |
| autor       | Información de autores                  |
| genero      | Clasificación de géneros literarios     |
| prestamo    | Registro de préstamos realizados        |
| devolucion  | Registro de devoluciones                |
| reserva     | Reservas realizadas por usuarios        |
| sancion     | Penalizaciones aplicadas                |
| libro_autor | Relación entre libros y autores         |

---

## 🔑 Dominios personalizados

Se implementaron dominios para controlar el formato de los identificadores:

| Dominio     | Formato |
| ----------- | ------- |
| ID_USUARIO  | U-0000  |
| ID_LIBRO    | L-0000  |
| ID_PRESTAMO | P-0000  |

Ejemplo:

```sql
U-0001
L-0001
P-0001
```

---

## 👥 Tabla Usuario

Almacena la información de los usuarios de la biblioteca.

### Campos principales

* id_usuario
* nombre
* apellido
* email
* tipo
* alta_en
* estado
* telefono
* direccion
* created_at

### Restricciones

* Email único.
* Tipo permitido:

  * ESTUDIANTE
  * PROFESOR
* Estado permitido:

  * ACTIVO
  * INACTIVO

---

## 📚 Tabla Libro

Almacena la información bibliográfica.

### Campos principales

* id_libro
* titulo
* isbn
* ejemplares
* fk_genero
* created_at

### Restricciones

* ISBN único.
* Cantidad de ejemplares mayor o igual a cero.

---

## ✍️ Tabla Autor

Permite registrar los autores de los libros.

### Campos

* id_autor
* nombre

---

## 🏷️ Tabla Género

Clasificación de los libros por categoría.

### Campos

* id_genero
* nombre
* nacionalidad

---

## 🔗 Tabla Libro_Autor

Implementa una relación muchos a muchos entre libros y autores.

```text
Libro ----< Libro_Autor >---- Autor
```

---

## 📖 Tabla Préstamo

Registra los préstamos realizados por los usuarios.

### Estados posibles

* EN_CURSO
* DEVUELTO
* PENALIZADO

### Restricciones

* La fecha de préstamo debe ser anterior a la fecha máxima de devolución.
* Un usuario no puede tener el mismo libro prestado simultáneamente.

---

## ↩️ Tabla Devolución

Registra la devolución de los préstamos.

### Campos

* id_devolucion
* fk_prestamo
* fecha_real
* observaciones

---

## 📌 Tabla Reserva

Permite reservar libros.

### Estados posibles

* PENDIENTE
* ATENDIDA
* CANCELADA

---

## ⚠️ Tabla Sanción

Gestiona penalizaciones por retrasos o incumplimientos.

### Campos

* fecha_inicio
* fecha_fin
* motivo
* activa

---

## 📊 Índices implementados

Para optimizar las búsquedas se implementaron índices sobre:

```sql
titulo
isbn
apellido
email
```

Además:

```sql
uq_usuario_libro_activo
uq_usuario_email_ci
```

---

## 👁️ Vistas creadas

### vw_libros_disponibles

Muestra:

* título
* género
* ejemplares disponibles

### vw_prestamos_activos

Muestra:

* usuario
* libro
* fecha de préstamo
* fecha máxima de devolución

---

## 🔒 Restricciones implementadas

* PRIMARY KEY
* FOREIGN KEY
* CHECK
* UNIQUE
* DOMAIN
* DEFAULT
* CASCADE
* RESTRICT

---

## 🧪 Datos de prueba

El proyecto incluye registros de ejemplo para:

* 5 usuarios
* 5 libros
* 5 autores
* 5 géneros
* 10 préstamos
* devoluciones
* reservas
* sanciones

---

## 📈 Modelo relacional simplificado

```text
USUARIO
    |
    ├── PRESTAMO ─── LIBRO
    |                   |
    |                   └── GENERO
    |
    ├── RESERVA
    |
    └── SANCION

LIBRO
    |
    └── LIBRO_AUTOR ─── AUTOR

PRESTAMO
    |
    └── DEVOLUCION
```

---

## 🚀 Cómo ejecutar el proyecto

1. Crear una base de datos en PostgreSQL.

```sql
CREATE DATABASE biblioteca_db;
```

2. Conectarse a la base de datos.

```bash
\c biblioteca_db
```

3. Ejecutar el script SQL del proyecto.

```bash
psql -U usuario -d biblioteca_db -f biblioteca.sql
```

4. Verificar las tablas creadas.

```sql
SELECT * FROM information_schema.tables
WHERE table_schema = 'biblioteca';
```

---

## 📚 Conocimientos aplicados

* Diseño de bases de datos relacionales.
* Normalización.
* PostgreSQL.
* Integridad referencial.
* Relaciones N:M.
* Restricciones avanzadas.
* Índices.
* Vistas.
* Gestión de datos académicos.

---

## 👨‍💻 Autor

**Daniela Veronica Alexander**

Proyecto académico desarrollado para practicar modelado y administración de bases de datos utilizando PostgreSQL.
