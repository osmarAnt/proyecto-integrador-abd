/*
Proyecto integrador ABD — Implementación
Archivo: 09_spd_product.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para eliminar un producto de Production.Product verificando previamente que no tenga movimientos en órdenes de venta ni existencias en inventario.

Precondiciones: 
- Producto existente sin registros dependientes en Sales.SalesOrderDetail o Production.ProductInventory.
Parámetros y resultados esperados: 
- Entrada: @ProductID (INT).
- Salida: @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Eliminación de producto sin movimientos (@Estado = 200) y bloqueo ante producto con historial de ventas (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spd_product
    @ProductID INT,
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

        IF EXISTS (SELECT 1 FROM Sales.SalesOrderDetail WHERE ProductID = @ProductID)
           OR EXISTS (SELECT 1 FROM Production.ProductInventory WHERE ProductID = @ProductID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se puede eliminar el producto porque tiene ventas o inventario registrado.';
            RETURN;
        END

        BEGIN TRANSACTION;

            DELETE FROM Production.Product WHERE ProductID = @ProductID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Producto eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO