/*
Proyecto integrador ABD — Implementación
Archivo: 13_spd_customer.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para eliminar un cliente de Sales.Customer siempre que no tenga encabezados de órdenes de venta (Sales.SalesOrderHeader) vinculados.

Precondiciones: 
- Cliente existente sin órdenes de venta registradas en Sales.SalesOrderHeader.
Parámetros y resultados esperados: 
- Entrada: @CustomerID (INT).
- Salida: @Estado (200/400/500), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Eliminación de cliente sin compras (@Estado = 200) y bloqueo controlado ante cliente con historial de pedidos (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spd_customer
    @CustomerID INT,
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

        IF EXISTS (SELECT 1 FROM Sales.SalesOrderHeader WHERE CustomerID = @CustomerID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se puede eliminar el cliente porque tiene órdenes de venta asociadas.';
            RETURN;
        END

        BEGIN TRANSACTION;

            DELETE FROM Sales.Customer WHERE CustomerID = @CustomerID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Cliente eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO