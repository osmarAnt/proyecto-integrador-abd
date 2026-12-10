/*
Proyecto integrador ABD — Implementación
Archivo: 10_sps_product.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado de consulta de productos que devuelve información básica del catálogo junto con el precio con IVA (16%) calculado mediante dbo.fn_CalcularPrecioConIVA.

Precondiciones: 
- Función escalar dbo.fn_CalcularPrecioConIVA compilada en AdventureWorks2014.
Parámetros y resultados esperados: 
- Entrada: @ProductID (INT = NULL; si es NULL lista todo el catálogo).
- Salida: Resultset con Id, Name, ProductNumber, ListPrice y PrecioConIVA; más @Estado y @Mensaje.
Evidencia de ejecución: Ejecución general y filtrada por ProductID (@Estado = 200).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.sps_product
    @ProductID INT = NULL,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @ProductID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se encontró ningún producto con el ID especificado.';
            RETURN;
        END

        SELECT 
            ProductID AS Id,
            Name,
            ProductNumber,
            ListPrice,
            dbo.fn_CalcularPrecioConIVA(ListPrice) AS PrecioConIVA
        FROM Production.Product
        WHERE ProductID = ISNULL(@ProductID, ProductID)
        ORDER BY ProductID ASC;

        SET @Estado = 200;
        SET @Mensaje = 'Consulta de productos ejecutada correctamente.';
    END TRY
    BEGIN CATCH
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO