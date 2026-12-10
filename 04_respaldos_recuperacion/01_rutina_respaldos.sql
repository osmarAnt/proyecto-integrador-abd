/*
Proyecto integrador ABD — Implementación
Archivo: 01_rutina_respaldos.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Rutina integral de respaldos y recuperación ante desastres (DRP) para AdventureWorks2014 bajo modelo de recuperación FULL. Incluye generación de respaldo completo (FULL), respaldo diferencial (DIFFERENTIAL), respaldo de registro de transacciones (LOG), validación de integridad mediante RESTORE VERIFYONLY y procedimiento de recuperación puntual (Point-in-Time Recovery / STOPAT).

Precondiciones: 
- Base de datos AdventureWorks2014 en estado ONLINE y recovery_model_desc = FULL.
- Carpeta /var/opt/mssql/backups/ mapeada y con permisos de escritura para mssql.
- Ejecución con permisos db_backupoperator o sysadmin (sa).
Parámetros y resultados esperados: 
- Generación de archivos AW2014_Full.bak, AW2014_Diff.bak y AW2014_Log.trn en /var/opt/mssql/backups/.
- RESTORE VERIFYONLY confirmando que cada conjunto de respaldo es válido y legible.
- Recuperación ante fallo lógico (UPDATE/DELETE accidental) restaurando la base al segundo exacto previo al incidente mediante STOPAT.
Evidencia de ejecución: Salidas de confirmación de respaldo, listado de archivos en /var/opt/mssql/backups/ (~/sql_backups_aw) y restauración verificada tras simulacro de borrado.
*/

USE master;
GO

-- =====================================================================
-- FASE A: RESPALDO COMPLETO (BASE DE LA CADENA DE RECUPERACIÓN)
-- =====================================================================
BACKUP DATABASE AdventureWorks2014
TO DISK = '/var/opt/mssql/backups/AW2014_Full.bak'
WITH 
    FORMAT,
    INIT,
    COMPRESSION,
    NAME = 'AdventureWorks2014 - Respaldo Completo Base',
    STATS = 10;
GO

RESTORE VERIFYONLY 
FROM DISK = '/var/opt/mssql/backups/AW2014_Full.bak';
GO

-- =====================================================================
-- FASE B: RESPALDO DIFERENCIAL (CAMBIOS ACUMULADOS DESDE EL ÚLTIMO FULL)
-- =====================================================================
BACKUP DATABASE AdventureWorks2014
TO DISK = '/var/opt/mssql/backups/AW2014_Diff.bak'
WITH 
    DIFFERENTIAL,
    INIT,
    COMPRESSION,
    NAME = 'AdventureWorks2014 - Respaldo Diferencial',
    STATS = 10;
GO

RESTORE VERIFYONLY 
FROM DISK = '/var/opt/mssql/backups/AW2014_Diff.bak';
GO

-- =====================================================================
-- FASE C: RESPALDO DEL LOG DE TRANSACCIONES (T-LOG)
-- =====================================================================
BACKUP LOG AdventureWorks2014
TO DISK = '/var/opt/mssql/backups/AW2014_Log.trn'
WITH 
    INIT,
    COMPRESSION,
    NAME = 'AdventureWorks2014 - Respaldo Log Transacciones',
    STATS = 10;
GO

RESTORE VERIFYONLY 
FROM DISK = '/var/opt/mssql/backups/AW2014_Log.trn';
GO

-- =====================================================================
-- FASE D: PLANTILLA DE SIMULACRO Y RECUPERACIÓN PUNTUAL (STOPAT)
-- (Ejecutar paso a paso durante la prueba de desastre / defensa en vivo)
-- =====================================================================
/*
-- 1. Registrar marca de tiempo exacta ANTES del incidente lógico:
SELECT GETDATE() AS MarcaTiempoAntesDelDesastre;
-- Ejemplo capturado: '2026-12-10 13:15:00.000'

-- 2. Provocar incidente controlado (ej. actualización masiva sin WHERE):
-- UPDATE Sales.Customer SET CreditLimit = 0;

-- 3. Respaldar el Tail-Log (cola del registro de transacciones activo):
BACKUP LOG AdventureWorks2014
TO DISK = '/var/opt/mssql/backups/AW2014_TailLog.trn'
WITH NORECOVERY, INIT, COMPRESSION;

-- 4. Restaurar cadena secuencial con NORECOVERY hasta el punto exacto (STOPAT):
RESTORE DATABASE AdventureWorks2014
FROM DISK = '/var/opt/mssql/backups/AW2014_Full.bak'
WITH NORECOVERY, REPLACE;

RESTORE DATABASE AdventureWorks2014
FROM DISK = '/var/opt/mssql/backups/AW2014_Diff.bak'
WITH NORECOVERY;

RESTORE LOG AdventureWorks2014
FROM DISK = '/var/opt/mssql/backups/AW2014_Log.trn'
WITH NORECOVERY;

RESTORE LOG AdventureWorks2014
FROM DISK = '/var/opt/mssql/backups/AW2014_TailLog.trn'
WITH RECOVERY, STOPAT = '2026-12-10 13:15:00.000';

-- 5. Verificar que los datos volvieron a su estado íntegro:
SELECT TOP 10 CustomerID, AccountNumber, CreditLimit FROM AdventureWorks2014.Sales.Customer;
*/