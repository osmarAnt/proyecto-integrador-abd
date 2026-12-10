/*
Proyecto integrador ABD — Implementación
Archivo: 06_sps_employee.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado de consulta general o individual de empleados que integra la función escalar dbo.fn_CalcularEdad sobre BirthDate.

Precondiciones: 
- Función escalar dbo.fn_CalcularEdad compilada en AdventureWorks2014.
Parámetros y resultados esperados: 
- Entrada: @BusinessEntityID (INT = NULL; si es NULL lista todos los empleados).
- Salida: Resultset con Id, FirstName, MiddleName, JobTitle, BirthDate, MaritalStatus, Gender, Edad; más @Estado y @Mensaje.
Evidencia de ejecución: Ejecución sin parámetros (@BusinessEntityID = NULL) y con ID específico (@Estado = 200).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.sps_employee
    @BusinessEntityID INT = NULL,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @BusinessEntityID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se encontró ningún empleado con el ID especificado.';
            RETURN;
        END

        SELECT 
            e.BusinessEntityID AS Id,
            p.FirstName,
            ISNULL(p.MiddleName, '') AS MiddleName,
            e.JobTitle,
            e.BirthDate,
            e.MaritalStatus,
            e.Gender,
            dbo.fn_CalcularEdad(e.BirthDate) AS Edad
        FROM HumanResources.Employee e
        INNER JOIN Person.Person p ON e.BusinessEntityID = p.BusinessEntityID
        WHERE e.BusinessEntityID = ISNULL(@BusinessEntityID, e.BusinessEntityID)
        ORDER BY e.BusinessEntityID ASC;

        SET @Estado = 200;
        SET @Mensaje = 'Consulta de empleados ejecutada correctamente.';
    END TRY
    BEGIN CATCH
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO