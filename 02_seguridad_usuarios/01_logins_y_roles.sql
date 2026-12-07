/*
Proyecto integrador ABD — Implementación
Archivo: 01_logins_y_roles.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Implementación de la arquitectura de seguridad a nivel de instancia y base de datos. Crea Logins con política de contraseñas robustas (>= 12 caracteres), Users, roles personalizados por área funcional (HumanResources, Production, Sales), permisos granulares (GRANT/DENY), ocultamiento de metadatos (DENY VIEW DEFINITION) y operador exclusivo de respaldos (db_backupoperator).

Precondiciones: 
- Base de datos AdventureWorks2014 restaurada y limpia.
- Ejecución con privilegios securityadmin / sysadmin (sa).
- Sustituir los marcadores de contraseña locales (>= 12 caracteres, mayúsculas, minúsculas, números y símbolos) antes de ejecutar.
Parámetros y resultados esperados: 
- 5 Logins y 5 Users creados correctamente.
- Roles personalizados asignados con acceso exclusivo a su esquema y ceguera lógica sobre esquemas ajenos.
- User_BackupOp asignado a db_backupoperator con denegación explícita de lectura/escritura en tablas de negocio.
Evidencia de ejecución: Resultados de sys.database_principals y sys.database_permissions mostrando los permisos GRANT y DENY aplicados, más capturas del explorador de objetos conectado con cada usuario de área.
*/

USE master;
GO

-- =====================================================================
-- 1. CREACIÓN DE LOGINS A NIVEL DE INSTANCIA (Contraseñas >= 12 caracteres)
-- =====================================================================
CREATE LOGIN Login_AdminAW      WITH PASSWORD = 'AdminAW_2026#Secure', CHECK_POLICY = ON;
CREATE LOGIN Login_RRHH         WITH PASSWORD = 'RrhhUser_2026#Pass',   CHECK_POLICY = ON;
CREATE LOGIN Login_Production   WITH PASSWORD = 'ProdUser_2026#Pass',   CHECK_POLICY = ON;
CREATE LOGIN Login_Sales        WITH PASSWORD = 'SalesUsr_2026#Pass',   CHECK_POLICY = ON;
CREATE LOGIN Login_BackupOp     WITH PASSWORD = 'BackupOp_2026#Safe',   CHECK_POLICY = ON;
GO

USE AdventureWorks2014;
GO

-- =====================================================================
-- 2. CREACIÓN DE USERS EN ADVENTUREWORKS2014
-- =====================================================================
CREATE USER User_AdminAW    FOR LOGIN Login_AdminAW;
CREATE USER User_RRHH       FOR LOGIN Login_RRHH;
CREATE USER User_Production FOR LOGIN Login_Production;
CREATE USER User_Sales      FOR LOGIN Login_Sales;
CREATE USER User_BackupOp   FOR LOGIN Login_BackupOp;
GO

-- =====================================================================
-- 3. ROLES DE BASE DE DATOS Y ROLES PERSONALIZADOS POR ÁREA
-- =====================================================================
ALTER ROLE db_owner          ADD MEMBER User_AdminAW;
ALTER ROLE db_backupoperator ADD MEMBER User_BackupOp;
GO

CREATE ROLE Rol_RecursosHumanos;
CREATE ROLE Rol_Produccion;
CREATE ROLE Rol_Ventas;
GO

ALTER ROLE Rol_RecursosHumanos ADD MEMBER User_RRHH;
ALTER ROLE Rol_Produccion      ADD MEMBER User_Production;
ALTER ROLE Rol_Ventas          ADD MEMBER User_Sales;
GO

-- =====================================================================
-- 4. PERMISOS GRANULARES (GRANT) Y OCULTAMIENTO DE METADATOS (DENY)
-- =====================================================================

-- A) Recursos Humanos (HumanResources + Person)
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::HumanResources TO Rol_RecursosHumanos;
GRANT SELECT, INSERT, UPDATE         ON SCHEMA::Person         TO Rol_RecursosHumanos;
GRANT EXECUTE                        ON SCHEMA::dbo            TO Rol_RecursosHumanos;

DENY VIEW DEFINITION ON SCHEMA::Production TO Rol_RecursosHumanos;
DENY VIEW DEFINITION ON SCHEMA::Sales      TO Rol_RecursosHumanos;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO Rol_RecursosHumanos;
GO

-- B) Producción (Production)
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Production TO Rol_Produccion;
GRANT EXECUTE                        ON SCHEMA::dbo        TO Rol_Produccion;

DENY VIEW DEFINITION ON SCHEMA::HumanResources TO Rol_Produccion;
DENY VIEW DEFINITION ON SCHEMA::Sales          TO Rol_Produccion;
DENY VIEW DEFINITION ON SCHEMA::Purchasing     TO Rol_Produccion;
GO

-- C) Ventas (Sales + Person)
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Sales  TO Rol_Ventas;
GRANT SELECT, INSERT, UPDATE         ON SCHEMA::Person TO Rol_Ventas;
GRANT EXECUTE                        ON SCHEMA::dbo    TO Rol_Ventas;

DENY VIEW DEFINITION ON SCHEMA::HumanResources TO Rol_Ventas;
DENY VIEW DEFINITION ON SCHEMA::Production     TO Rol_Ventas;
DENY VIEW DEFINITION ON SCHEMA::Purchasing     TO Rol_Ventas;
GO

-- D) Operador de Respaldos (Sin acceso a datos ni metadatos de negocio)
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::HumanResources TO User_BackupOp;
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Production     TO User_BackupOp;
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Sales          TO User_BackupOp;
DENY SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Person         TO User_BackupOp;
DENY VIEW DEFINITION                ON SCHEMA::HumanResources TO User_BackupOp;
DENY VIEW DEFINITION                ON SCHEMA::Production     TO User_BackupOp;
DENY VIEW DEFINITION                ON SCHEMA::Sales          TO User_BackupOp;
GO