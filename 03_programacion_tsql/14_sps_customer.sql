/*
Proyecto integrador ABD — Implementación
Archivo: 14_sps_customer.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado de consulta de clientes que retorna datos personales, AccountNumber, CreditLimit y el estatus crediticio evaluado dinámicamente mediante dbo.fn_EvaluarCredito.

Precondiciones: 
- Función escalar dbo.fn_EvaluarCredito compilada y columna CreditLimit presente en Sales.Customer.
Parámetros y resultados esperados: 
- Entrada: @CustomerID (INT = NULL; si es NULL lista todos los clientes).
- Salida: Resultset con Id, FirstName, MiddleName, AccountNumber, CreditLimit y EstatusCredito; más @Estado y @Mensaje.
Evidencia de ejecución: Consulta general y filtrada de clientes mostrando 'Aprobado' o 'No aprobado' (@Estado = 200).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.sps_customer
    @CustomerID INT = NULL,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @CustomerID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se encontró ningún cliente con el ID especificado.';
            RETURN;
        END

        SELECT 
            c.CustomerID AS Id,
            ISNULL(p.FirstName, 'Empresa / Tienda') AS FirstName,
            ISNULL(p.MiddleName, '') AS MiddleName,
            c.AccountNumber,
            c.CreditLimit,
            dbo.fn_EvaluarCredito(c.CreditLimit) AS EstatusCredito
        FROM Sales.Customer c
        LEFT JOIN Person.Person p ON c.PersonID = p.BusinessEntityID
        WHERE c.CustomerID = ISNULL(@CustomerID, c.CustomerID)
        ORDER BY c.CustomerID ASC;

        SET @Estado = 200;
        SET @Mensaje = 'Consulta de clientes ejecutada correctamente.';
    END TRY
    BEGIN CATCH
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO