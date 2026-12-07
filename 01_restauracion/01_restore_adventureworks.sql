/*
Proyecto integrador ABD — Implementación
Archivo: 01_restore_adventureworks.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Inspección de encabezados y lista de archivos lógicos del respaldo base (HEADERONLY, FILELISTONLY), restauración completa de AdventureWorks2014 mediante MOVE hacia las rutas de datos del contenedor Docker, verificación de integridad (DBCC CHECKDB) y configuración del modelo de recuperación FULL.

Precondiciones: 
- Contenedor SQL Server 2022 activo (puerto 1434) y conexión con permisos sysadmin (sa).
- Archivo AdventureWorks2014.bak alojado en /var/opt/mssql/backups/ con permisos de lectura para el usuario mssql.
Parámetros y resultados esperados: 
- RESTORE HEADERONLY y FILELISTONLY devuelven metadatos y nombres lógicos (AdventureWorks2014_Data, AdventureWorks2014_Log).
- Base de datos AdventureWorks2014 en estado ONLINE y recovery_model_desc = FULL.
Evidencia de ejecución: Mensajes de porcentaje completado (10% - 100%), DBCC CHECKDB sin errores de asignación o consistencia y consulta a sys.databases confirmando estado ONLINE.
*/

USE master;
GO

-- 1. Inspección de encabezados y nombres lógicos del respaldo
RESTORE HEADERONLY 
FROM DISK = '/var/opt/mssql/backups/AdventureWorks2014.bak';
GO

RESTORE FILELISTONLY 
FROM DISK = '/var/opt/mssql/backups/AdventureWorks2014.bak';
GO

-- 2. Restauración completa con reubicación física (MOVE)
IF DB_ID('AdventureWorks2014') IS NOT NULL
BEGIN
    ALTER DATABASE AdventureWorks2014 SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
END
GO

RESTORE DATABASE AdventureWorks2014
FROM DISK = '/var/opt/mssql/backups/AdventureWorks2014.bak'
WITH 
    MOVE 'AdventureWorks2014_Data' TO '/var/opt/mssql/data/AdventureWorks2014.mdf',
    MOVE 'AdventureWorks2014_Log'  TO '/var/opt/mssql/data/AdventureWorks2014_log.ldf',
    REPLACE,
    STATS = 10;
GO

-- 3. Configurar modelo de recuperación FULL (obligatorio para respaldos .trn y STOPAT)
ALTER DATABASE AdventureWorks2014 SET RECOVERY FULL;
GO

-- 4. Verificación de integridad estructural y estado
DBCC CHECKDB ('AdventureWorks2014') WITH NO_INFOMSGS;
GO

SELECT name, state_desc, recovery_model_desc 
FROM sys.databases 
WHERE name = 'AdventureWorks2014';
GO