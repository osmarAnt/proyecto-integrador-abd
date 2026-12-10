/*
Proyecto integrador ABD — Implementación
Archivo: 05_spd_employee.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para eliminar un empleado sin historial laboral o de pagos asociado, revirtiendo en orden inverso de integridad referencial (Employee -> Person -> BusinessEntity).

Precondiciones: 
- El empleado debe existir y no tener registros dependientes en EmployeeDepartmentHistory ni EmployeePayHistory.
Parámetros y resultados esperados: 
- Entrada: @BusinessEntityID (INT).
- Salida: @Estado (200 eliminado, 400 ID inexistente o con dependencias activas, 500 error crítico), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Borrado limpio de empleado de prueba (@Estado = 200) y bloqueo controlado de empleado histórico (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spd_employee
    @BusinessEntityID INT,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @BusinessEntityID IS NULL OR NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El empleado no existe o el ID es nulo.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM HumanResources.EmployeeDepartmentHistory WHERE BusinessEntityID = @BusinessEntityID)
           OR EXISTS (SELECT 1 FROM HumanResources.EmployeePayHistory WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'No se puede eliminar el empleado porque tiene historial laboral o de pagos asociado.';
            RETURN;
        END

        BEGIN TRANSACTION;

            DELETE FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID;
            DELETE FROM Person.Person WHERE BusinessEntityID = @BusinessEntityID;
            DELETE FROM Person.BusinessEntity WHERE BusinessEntityID = @BusinessEntityID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Empleado eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO