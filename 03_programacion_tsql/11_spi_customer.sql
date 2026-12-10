/*
Proyecto integrador ABD — Implementación
Archivo: 11_spi_customer.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para registrar un nuevo cliente en Sales.Customer vinculándolo a un PersonID y/o StoreID existente y asignando su límite de crédito inicial.

Precondiciones: 
- Columna CreditLimit agregada en Sales.Customer.
- Existencia de @PersonID en Person.Person o @StoreID en Sales.Store.
Parámetros y resultados esperados: 
- Entrada: @PersonID, @StoreID, @TerritoryID, @CreditLimit.
- Salida: @NuevoID (INT), @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Registro de cliente válido (@Estado = 200) y rechazo por PersonID inexistente o crédito negativo (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spi_customer
    @PersonID INT = NULL,
    @StoreID INT = NULL,
    @TerritoryID INT = NULL,
    @CreditLimit MONEY = 5000.00,
    @NuevoID INT OUTPUT,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @PersonID IS NULL AND @StoreID IS NULL
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Debe proporcionar al menos un PersonID o un StoreID para registrar al cliente.';
            RETURN;
        END

        IF @PersonID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Person.Person WHERE BusinessEntityID = @PersonID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El PersonID especificado no existe en Person.Person.';
            RETURN;
        END

        IF @StoreID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Sales.Store WHERE BusinessEntityID = @StoreID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El StoreID especificado no existe en Sales.Store.';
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

            INSERT INTO Sales.Customer (PersonID, StoreID, TerritoryID, CreditLimit, rowguid, ModifiedDate)
            VALUES (@PersonID, @StoreID, @TerritoryID, ISNULL(@CreditLimit, 5000.00), NEWID(), GETDATE());

            SET @NuevoID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Cliente registrado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @NuevoID = NULL;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO