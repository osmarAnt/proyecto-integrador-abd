# 🏆 Proyecto Integrador: Administración de Bases de Datos

**Valor Total:** 40 Puntos  
**Modalidad:** Equipos 5 integrantes (Ejecutado en modalidad individual)  
**Entorno:** SQL Server 2022 (Docker / Arch Linux) + Control de Versiones en Git (GitHub)  
**Base de Datos:** `AdventureWorks2014`    
**Link de descarga del respaldo base:** https://drive.google.com/file/d/1lwila-guUwA1A6WOgP9HbKcHP0winRps/view?usp=sharing

---

## 🎯 Objetivo General
Implementar, asegurar y optimizar un modelo de base de datos empresarial (`AdventureWorks2014`) mediante una adecuada gestión de recursos, seguridad granular por esquemas, programación transaccional en T-SQL y estrategias de respaldo y recuperación ante desastres, documentando y versionando todo el ciclo de administración en un repositorio profesional de **Git**.

---

## 📂 Estructura Obligatoria del Repositorio Git

Cada equipo deberá crear un repositorio en GitHub/GitLab con la siguiente estructura exacta de carpetas y archivos. **No se aceptarán entregas por correo ni archivos sueltos.**

```text
proyecto-integrador-abd/
│
├── README.md                          # Guía rápida de despliegue, integrantes y enlace al .ZIP
│
├── 01_restauracion/                   # Fase 1: Restauración y limpieza base (3 pts)
│   ├── AdventureWorks2014.bak         # Archivo de respaldo base (o enlace si excede 100 MB)
│   ├── adventureworks2008_schema.gif  # Archivo que contiene los schemas y distribución de tablas
│   ├── 01_restore_adventureworks.sql  # Script de restauración completa de AdventureWorks2014
│   └── 02_limpieza_objetos.sql        # Script dinámico de eliminación de SPs predeterminados
│
├── 02_seguridad_usuarios/             # Fase 2: Seguridad y control de acceso (7 pts)
│   └── 01_logins_y_roles.sql          # Creación de Logins, Users, Roles y asignación de permisos
│
├── 03_programacion_tsql/              # Fase 3 y 4: UDFs, Vistas y SPs (20 pts)
│   ├── 01_funciones_escalares.sql     # UDFs (Edad, IVA 16%, Crédito aprobado)
│   ├── 02_vistas.sql                  # Vistas consolidadas (Empleados, Personas, Clientes)
│   ├── 03_spi_employee.sql            # SPs (Insert) - Empleados
│   ├── 04_spu_employee.sql            # SPs (Update) - Empleados
│   ├── 05_spd_employee.sql            # SPs (Delete) - Empleados
│   ├── 06_sps_employee.sql            # SPs (Select) - Empleados
│   ├── 07_spi_product.sql             # SPs (Insert) - Productos
│   ├── 08_spu_product.sql             # SPs (Update) - Productos
│   ├── 09_spd_product.sql             # SPs (Delete) - Productos
│   ├── 10_sps_product.sql             # SPs (Select) - Productos
│   ├── 11_spi_customer.sql            # SPs (Insert) - Customers
│   ├── 12_spu_customer.sql            # SPs (Update) - Customers
│   ├── 13_spd_customer.sql            # SPs (Delete) - Customers
│   └── 14_sps_customer.sql            # SPs (Select) - Customers
│   
├── 04_respaldos_recuperacion/         # Fase 5: Continuidad del negocio (4 pts)
│   └── 01_rutina_respaldos.sql        # Scripts de Backup Full, Diferencial y Log (.bak / .trn)
│ 
├── 05_notebooks/                      # Ejecución interactiva en VS Code (MSSQL) con salidas visibles
│   ├── 01_test_transactions.ipynb     # Pruebas unitarias demostrando estados 200, 400 y 500 de cada SP
│   ├── 02_pruebas_consultas_vistas.ipynb # Pruebas unitarias de sps_, UDFs y vistas corporativas
│   ├── 03_recuperacion_pitr.ipynb     # Script de recuperación Point-in-Time (STOPAT)
│   └── 04_pruebas_permisos.ipynb      # Scripts de validación (GRANT/DENY) por área funcional
│
└── 06_entrega_final/                  # Fase 6: Cierre y documentación ejecutiva (6 pts)
    └── reporte-final.pdf              # Documento integrador oficial del equipo
```

---

## 📊 Matriz de Evaluación y Puntajes

| Módulo / Fase | Carpeta en Repositorio | Entregables y Criterios Principales | Puntaje |
| :--- | :--- | :--- | :---: |
| **1. Restauración y Limpieza** | `01_restauracion/` | Archivo `AdventureWorks2014.bak`, script de restauración y script dinámico de limpieza de SPs predeterminados. | **3 pts** |
| **2. Seguridad y Usuarios** | `02_seguridad_usuarios/` | Administrador (`db_owner`), usuarios por área funcional con permisos granulares (`GRANT`/`DENY`), contraseñas ≥ 12 caracteres y usuario `db_backupoperator`. | **7 pts** |
| **3. Programación Avanzada T-SQL** | `03_programacion_tsql/` | 3 Funciones Escalares (UDFs) + 12 Stored Procedures CRUD (`Employee`, `Product`, `Customer`) con manejo de transacciones (`TRY/CATCH`) y estados (`200/400/500`). | **14 pts** |
| **4. Vistas Corporativas** | `03_programacion_tsql/` | 3 Vistas consolidadas optimizadas (`vw_EmpleadosDepartamento`, `vw_DirectorioPersonasFinanzas`, `vw_ClientesTerritorios`) sin `SELECT *`. | **6 pts** |
| **5. Respaldos y Recuperación** | `04_respaldos_recuperacion/` | Modelo `FULL`, rutinas de respaldo (`.bak` y `.trn`) con `db_backupoperator` y demostración en vivo de recuperación `STOPAT`. | **4 pts** |
| **6. Documento Integrador** | `06_entrega_final/` | Reporte ejecutivo en PDF (`reporte-final.pdf`) con arquitectura de seguridad, documentación técnica, evidencias y defensa en vivo. | **6 pts** |
| **TOTAL** | **Repositorio Completo** | **Código versionado en Git, respaldo `.ZIP`, reporte PDF y defensa presencial.** | **40 pts** |

---

## 📋 Requerimientos Técnicos Detallados

### 1. Restauración y Limpieza de la Base de Datos (3 Puntos)
- **Archivo Base:** enlace directo en `01_restauracion/README.md`
- **Restauración (`01_restore_adventureworks.sql`):** Restaurar completamente la base de datos `AdventureWorks2014` en su instancia de SQL Server.
- **Limpieza (`02_limpieza_objetos.sql`):** Programar un script dinámico (usando cursores o `sys.procedures`) que elimine **todos** los procedimientos almacenados predeterminados una vez finalizada la restauración, dejando la base limpia para su arquitectura.

### 2. Seguridad, Esquemas y Administración de Usuarios (7 Puntos)
- **Administrador:** Crear un usuario administrador (`db_owner`) con control total sobre la base de datos.
- **Usuarios por Área Funcional:** Crear logins y usuarios específicos con permisos estrictos de lectura y escritura (`SELECT`, `INSERT`, `UPDATE`, `DELETE`) limitados únicamente a los esquemas de cada área funcional (`HumanResources`, `Production`, `Sales`), aplicando ocultamiento de metadatos (`DENY VIEW DEFINITION`) para áreas ajenas.
- **Política de Contraseñas:** Todas las cuentas deben contar con contraseñas robustas de **mínimo 12 caracteres** que incluyan mayúsculas, minúsculas y números.
- **Operador de Respaldos:** Crear un usuario exclusivo asignado al rol `db_backupoperator` sin permisos de lectura/escritura sobre las tablas de negocio.

### 3. Programación Avanzada T-SQL: Funciones y SPs (14 Puntos)
- **Funciones Escalares (UDFs):**
  1. `dbo.fn_CalcularEdad`: Calcula la edad exacta en años a partir de `BirthDate`.
  2. `dbo.fn_CalcularPrecioConIVA`: Aplica el 16% de IVA al precio de lista (`ListPrice`).
  3. `dbo.fn_EvaluarCredito`: Retorna `'Aprobado'` o `'No aprobado'` evaluando si el límite de crédito es mayor o igual a `$7,500`.
- **Procedimientos Almacenados CRUD (`spi_`, `spu_`, `spd_`, `sps_`):**
  Desarrollar el ciclo completo (Insertar, Actualizar, Eliminar y Consultar) para las entidades:
  - `Employee` (Esquema `HumanResources`)
  - `Product` (Esquema `Production`)
  - `Customer` (Esquema `Sales`)
- **Estándares Obligatorios en todos los SPs:**
  - **Consultas (`sps_`):** Deben permitir obtener **uno o todos los registros** dentro del mismo procedimiento mediante parámetros opcionales (`ISNULL`).
  - **Protocolo de Respuesta (`OUTPUT`):** Retornar `@Estado` (`200` Éxito, `400` Validación/Duplicado/Faltante, `500` Error interno) y `@Mensaje` descriptivo.
  - **Retorno de Identificador:** Generar y retornar el `ID` del nuevo registro insertado mediante variable `OUTPUT`.
  - **Control Transaccional:** Uso estricto de bloques `TRY...CATCH`, `BEGIN TRANSACTION`, `COMMIT` y `ROLLBACK` con `ERROR_MESSAGE()`.
  - **Integración en Consultas:** Las consultas deben invocar las funciones escalares creadas para devolver:
    - *Empleados:* `Id`, `FirstName`, `MiddleName`, `JobTitle`, `BirthDate`, `MaritalStatus`, `Gender` + **Edad calculada**.
    - *Productos:* `Id`, `Name`, `ProductNumber` + **Precio con IVA (16%)**.
    - *Clientes:* `Id`, `FirstName`, `MiddleName`, `AccountNumber`, `CreditLimit` + **Estatus de crédito**.

### 4. Vistas Corporativas Consolidadas (6 Puntos)
Crear 3 vistas optimizadas (evitando `SELECT *` y usando nombres calificados `Esquema.Tabla`):
1. `vw_EmpleadosDepartamento`: Información básica de los empleados junto con su departamento y turno correspondiente.
2. `vw_DirectorioPersonasFinanzas`: Personas con su correo electrónico, número de teléfono, tipo de teléfono e información de tarjeta de crédito asociada.
3. `vw_ClientesTerritorios`: Clientes (`Customers`) vinculados con sus respectivos territorios y regiones asignadas.

### 5. Estrategia de Respaldos y Recuperación ante Desastres (4 Puntos)
- **Modelo de Recuperación:** Configurar `AdventureWorks2014` en modo `FULL` y ejecutar mediante el usuario `db_backupoperator` una rutina automatizada o programada que genere un **Respaldo Completo (`.bak`)** y una secuencia de **Respaldos Transaccionales (`.trn`)** con marca de tiempo.
- **Simulacro en Vivo:** Durante la presentación final, ejecutar una modificación o borrado accidental mediante sus Stored Procedures y demostrar en vivo la restauración secuencial (`NORECOVERY` -> `RECOVERY` / `STOPAT`) recuperando la integridad de los datos.

---

## 📄 6. Documento Integrador (`06_entrega_final/reporte-final.pdf`) (6 Puntos)

El documento integrador oficial en `06_entrega_final/reporte-final.pdf` incluye:
1. **Portada Institucional:** Logotipos de la **Universidad Veracruzana** y de la **Facultad de Estadística e Informática (FEI)**, experiencia educativa, título, datos del integrante, docente y fecha de entrega.
2. **Introducción y Justificación:** Contexto operativo, riesgos mitigados y objetivos general y específicos.
3. **Arquitectura de Seguridad y Control de Acceso:** Matriz detallada de Logins, Users, Roles personalizados, esquemas autorizados, restricciones (`DENY VIEW DEFINITION`) y privilegios del operador de respaldos (`db_backupoperator`).
4. **Implementación de Programación T-SQL y Vistas:** Documentación técnica de las 3 UDFs, 3 vistas corporativas, migración de `CreditLimit`, dependencias de `Employee` y los 12 procedimientos almacenados CRUD (`200`, `400`, `500`).
5. **Estrategia de Continuidad del Negocio:** Política de respaldos (`FULL`, `DIFFERENTIAL`, `LOG`) y protocolo de recuperación puntual (`STOPAT`).
6. **Evidencias de Ejecución y Conclusiones:** Capturas reales del entorno Docker, auditoría de objetos, validación de permisos (`Error 229` y ceguera lógica), comparación `PITR` y conclusiones.

---

## 👥 Datos del Equipo y Entrega Final

| Nombre completo | Matrícula | Rol operativo |
| --- | --- | --- |
| Osmar Antonio Hernandez Herrera | zS24013403 | DBA Líder / Arquitectura, Seguridad T-SQL y Continuidad del Negocio (Modalidad Individual) |

- **Docente:** Max William Millan Martinez
- **Fecha de entrega:** 11 de diciembre de 2026
- **Entorno de despliegue:** SQL Server 2022 (`mcr.microsoft.com/mssql/server:2022-latest`) sobre Docker Engine en Arch Linux, puerto TCP `1434`.
  - Ruta de datos: `/var/opt/mssql/data/`
  - Ruta de respaldos: `/var/opt/mssql/backups/` (mapeada a `~/sql_backups_aw` en el anfitrión)
- **Enlace público de descarga del ZIP final:** `https://drive.google.com/drive/folders/1rn2j27uMT8vK2_UaPbUc96o5Sx3S9psd?usp=drive_link`

### Orden de ejecución para despliegue desde cero

1. `01_restauracion/01_restore_adventureworks.sql` — Restauración de `AdventureWorks2014`, configuración en `RECOVERY FULL` y verificación `DBCC CHECKDB`.
2. `01_restauracion/02_limpieza_objetos.sql` — Eliminación dinámica de procedimientos almacenados heredados.
3. `02_seguridad_usuarios/01_logins_y_roles.sql` — Creación de logins, usuarios, roles departamentales y asignación de `GRANT`/`DENY`.
4. `03_programacion_tsql/01_funciones_escalares.sql` — Migración idempotente de `CreditLimit` y creación de las 3 UDFs.
5. `03_programacion_tsql/02_vistas.sql` — Creación de las 3 vistas corporativas consolidadas.
6. `03_programacion_tsql/03_spi_employee.sql` hasta `14_sps_customer.sql` — Despliegue de los 12 procedimientos almacenados CRUD transaccionales.
7. `04_respaldos_recuperacion/01_rutina_respaldos.sql` — Ejecución y verificación de cadena de respaldos (`FULL`, `DIFFERENTIAL`, `LOG`).
8. `05_notebooks/*.ipynb` — Ejecución y verificación de los 4 cuadernos de pruebas con evidencia real.

### Lista de entrega verificada

- [x] Integrante, matrícula, rol y guía del entorno actualizados.
- [x] Respaldo base y diagrama disponibles, con fuente y acceso comprobados.
- [x] Restauración y limpieza revisadas en la instancia de laboratorio.
- [x] Roles y permisos verificados con conexiones/contextos independientes de cada usuario.
- [x] Tres UDFs, tres vistas y doce SPs implementados.
- [x] Pruebas por SP: parámetros, resultado esperado, resultado observado y estados aplicables 200/400/500; consultas de uno/todos y ausencia de registros.
- [x] Evidencia de rollback y ausencia de transacciones abiertas tras errores (`@@TRANCOUNT = 0`).
- [x] Cadena Full/diferencial/log y recuperación `STOPAT` demostradas en base aislada (`AdventureWorks2014_PITR`).
- [x] Notebooks ejecutados con evidencias legibles y sin secretos expuestos.
- [x] PDF final en `06_entrega_final/reporte-final.pdf` y enlace público del ZIP registrados.