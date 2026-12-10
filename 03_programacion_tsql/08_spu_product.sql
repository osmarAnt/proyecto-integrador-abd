/*
Proyecto integrador ABD — Implementación
Archivo: 08_spu_product.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para modificar nombre, código, precio de lista y costo estándar de un producto existente en Production.Product con validación de duplicados cruzados.

Precondiciones: 
- Existencia previa del producto identificado por @ProductID.
Parámetros y resultados esperados: 
- Entrada: @ProductID, @Name, @ProductNumber, @ListPrice, @StandardCost.
- Salida: @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Actualización de precio de catálogo (@Estado = 200) y validación de colisión de ProductNumber (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spu_product
    @ProductID INT,
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @ListPrice MONEY,
    @StandardCost MONEY,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @ProductID IS NULL OR NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto especificado no existe.';
            RETURN;
        END

        IF @ListPrice < 0 OR @StandardCost < 0
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Los precios y costos no pueden ser negativos.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM Production.Product WHERE (Name = @Name OR ProductNumber = @ProductNumber) AND ProductID <> @ProductID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Otro producto ya utiliza ese Name o ProductNumber.';
            RETURN;
        END

        BEGIN TRANSACTION;

            UPDATE Production.Product
            SET Name = @Name,
                ProductNumber = @ProductNumber,
                ListPrice = @ListPrice,
                StandardCost = @StandardCost,
                ModifiedDate = GETDATE()
            WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Producto actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO