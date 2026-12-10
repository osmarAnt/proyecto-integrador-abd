/*
Proyecto integrador ABD — Implementación
Archivo: 12_spu_customer.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para actualizar el territorio comercial y el límite de crédito (CreditLimit) de un cliente existente en Sales.Customer.

Precondiciones: 
- Existencia previa del cliente identificado por @CustomerID y columna CreditLimit creada.
Parámetros y resultados esperados: 
- Entrada: @CustomerID, @TerritoryID, @CreditLimit.
- Salida: @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Incremento de límite de crédito (@Estado = 200) y prueba con cliente inexistente (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spu_customer
    @CustomerID INT,
    @TerritoryID INT = NULL,
    @CreditLimit MONEY,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @CustomerID IS NULL OR NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El cliente especificado no existe.';
            RETURN;
        END

        IF @TerritoryID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID = @TerritoryID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El TerritoryID especificado no existe.';
            RETURN;
        END

        IF @CreditLimit < 0
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El límite de crédito no puede ser negativo.';
            RETURN;
        END

        BEGIN TRANSACTION;

            UPDATE Sales.Customer
            SET TerritoryID = @TerritoryID,
                CreditLimit = @CreditLimit,
                ModifiedDate = GETDATE()
            WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Cliente actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO