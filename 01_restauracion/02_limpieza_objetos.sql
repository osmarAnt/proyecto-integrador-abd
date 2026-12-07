/*
Proyecto integrador ABD — Implementación
Archivo: 02_limpieza_objetos.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Script dinámico basado en cursores sobre sys.procedures y sys.schemas que identifica y elimina todos los procedimientos almacenados predeterminados de usuario (is_ms_shipped = 0) en AdventureWorks2014, dejando el entorno limpio para la nueva arquitectura T-SQL.

Precondiciones: 
- Base de datos AdventureWorks2014 restaurada y en estado ONLINE.
- Ejecución bajo contexto de administrador (sa o db_owner).
Parámetros y resultados esperados: 
- Eliminación dinámica mediante sp_executesql de los procedimientos nativos de negocio.
- La consulta final de verificación sobre sys.procedures (is_ms_shipped = 0) debe retornar 0 filas.
Evidencia de ejecución: Mensajes PRINT listando cada sentencia DROP PROCEDURE ejecutada y tabla final vacía de procedimientos de usuario.
*/

USE AdventureWorks2014;
GO

DECLARE @Esquema NVARCHAR(128);
DECLARE @Procedimiento NVARCHAR(128);
DECLARE @SQL NVARCHAR(MAX);

DECLARE cur_LimpiarSPs CURSOR FOR
SELECT 
    s.name AS Esquema,
    p.name AS Procedimiento
FROM sys.procedures p
INNER JOIN sys.schemas s ON p.schema_id = s.schema_id
WHERE p.is_ms_shipped = 0;

OPEN cur_LimpiarSPs;
FETCH NEXT FROM cur_LimpiarSPs INTO @Esquema, @Procedimiento;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @SQL = N'DROP PROCEDURE ' + QUOTENAME(@Esquema) + N'.' + QUOTENAME(@Procedimiento) + N';';
    PRINT 'Eliminando: ' + @SQL;
    EXEC sp_executesql @SQL;

    FETCH NEXT FROM cur_LimpiarSPs INTO @Esquema, @Procedimiento;
END

CLOSE cur_LimpiarSPs;
DEALLOCATE cur_LimpiarSPs;
GO

-- Verificación: Debe devolver 0 filas
SELECT s.name AS Esquema, p.name AS ProcedimientoRestante
FROM sys.procedures p
INNER JOIN sys.schemas s ON p.schema_id = s.schema_id
WHERE p.is_ms_shipped = 0;
GO