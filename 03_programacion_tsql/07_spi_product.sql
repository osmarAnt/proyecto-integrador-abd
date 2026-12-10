/*
Proyecto integrador ABD — Implementación
Archivo: 07_spi_product.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para registrar nuevos productos en Production.Product validando unicidad de Name y ProductNumber, costos no negativos y niveles mínimos de inventario.

Precondiciones: 
- Tabla Production.Product disponible y usuario con permisos EXECUTE en dbo e INSERT en Production.Product.
Parámetros y resultados esperados: 
- Entrada: @Name, @ProductNumber, @SafetyStockLevel, @ReorderPoint, @StandardCost, @ListPrice, @DaysToManufacture, @SellStartDate.
- Salida: @NuevoID (INT), @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Alta exitosa de artículo (@Estado = 200) y rechazo por precio negativo o clave duplicada (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spi_product
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @SafetyStockLevel SMALLINT = 100,
    @ReorderPoint SMALLINT = 75,
    @StandardCost MONEY = 0.00,
    @ListPrice MONEY = 0.00,
    @DaysToManufacture INT = 1,
    @SellStartDate DATETIME = NULL,
    @NuevoID INT OUTPUT,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @Name IS NULL OR @ProductNumber IS NULL
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El nombre y número de producto son obligatorios.';
            RETURN;
        END

        IF @ListPrice < 0 OR @StandardCost < 0 OR @SafetyStockLevel <= 0 OR @ReorderPoint <= 0
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Los precios no pueden ser negativos y los niveles de inventario deben ser mayores a 0.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM Production.Product WHERE Name = @Name OR ProductNumber = @ProductNumber)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Ya existe un producto con ese Name o ProductNumber.';
            RETURN;
        END

        BEGIN TRANSACTION;

            INSERT INTO Production.Product (
                Name, ProductNumber, MakeFlag, FinishedGoodsFlag, SafetyStockLevel, 
                ReorderPoint, StandardCost, ListPrice, DaysToManufacture, 
                SellStartDate, rowguid, ModifiedDate
            )
            VALUES (
                @Name, @ProductNumber, 1, 1, @SafetyStockLevel,
                @ReorderPoint, @StandardCost, @ListPrice, @DaysToManufacture,
                ISNULL(@SellStartDate, GETDATE()), NEWID(), GETDATE()
            );

            SET @NuevoID = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Producto registrado correctamente.';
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