/*
Proyecto integrador ABD — Implementación
Archivo: 04_spu_employee.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para actualizar los datos personales y laborales de un empleado existente en Person.Person y HumanResources.Employee bajo una transacción explícita.

Precondiciones: 
- Existencia previa del empleado identificado por @BusinessEntityID.
Parámetros y resultados esperados: 
- Entrada: @BusinessEntityID, @FirstName, @MiddleName, @LastName, @JobTitle, @MaritalStatus, @Gender.
- Salida: @Estado (200 actualizado, 400 ID inexistente o parámetros inválidos, 500 error crítico), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Actualización exitosa de puesto/estado civil (@Estado = 200) y prueba con ID inexistente (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spu_employee
    @BusinessEntityID INT,
    @FirstName NVARCHAR(50),
    @MiddleName NVARCHAR(50) = NULL,
    @LastName NVARCHAR(50),
    @JobTitle NVARCHAR(50),
    @MaritalStatus NCHAR(1),
    @Gender NCHAR(1),
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @BusinessEntityID IS NULL OR NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El empleado especificado no existe.';
            RETURN;
        END

        IF @MaritalStatus NOT IN ('S', 'M') OR @Gender NOT IN ('M', 'F')
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Valores inválidos para MaritalStatus (S/M) o Gender (M/F).';
            RETURN;
        END

        BEGIN TRANSACTION;

            UPDATE Person.Person
            SET FirstName = @FirstName,
                MiddleName = @MiddleName,
                LastName = @LastName,
                ModifiedDate = GETDATE()
            WHERE BusinessEntityID = @BusinessEntityID;

            UPDATE HumanResources.Employee
            SET JobTitle = @JobTitle,
                MaritalStatus = @MaritalStatus,
                Gender = @Gender,
                ModifiedDate = GETDATE()
            WHERE BusinessEntityID = @BusinessEntityID;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Empleado actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();
    END CATCH
END;
GO