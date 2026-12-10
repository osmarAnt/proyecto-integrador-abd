/*
Proyecto integrador ABD — Implementación
Archivo: 03_spi_employee.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Procedimiento almacenado para dar de alta un nuevo empleado realizando inserción atómica en cascada sobre Person.BusinessEntity, Person.Person y HumanResources.Employee con manejo transaccional explícito (TRY/CATCH).

Precondiciones: 
- Esquemas Person y HumanResources íntegros y usuario ejecutor con permiso EXECUTE en dbo e INSERT en ambas tablas.
Parámetros y resultados esperados: 
- Entrada: @FirstName, @MiddleName, @LastName, @NationalIDNumber, @LoginID, @JobTitle, @BirthDate, @MaritalStatus, @Gender, @HireDate.
- Salida: @NuevoID (INT), @Estado (200 éxito, 400 error de validación, 500 error crítico), @Mensaje (VARCHAR(255)).
Evidencia de ejecución: Pruebas de inserción válida (@Estado = 200) y duplicado de NationalIDNumber (@Estado = 400).
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER PROCEDURE dbo.spi_employee
    @FirstName NVARCHAR(50),
    @MiddleName NVARCHAR(50) = NULL,
    @LastName NVARCHAR(50),
    @NationalIDNumber NVARCHAR(15),
    @LoginID NVARCHAR(256),
    @JobTitle NVARCHAR(50),
    @BirthDate DATE,
    @MaritalStatus NCHAR(1),
    @Gender NCHAR(1),
    @HireDate DATE,
    @NuevoID INT OUTPUT,
    @Estado INT OUTPUT,
    @Mensaje VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @FirstName IS NULL OR @LastName IS NULL OR @NationalIDNumber IS NULL OR @JobTitle IS NULL
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Campos obligatorios faltantes (FirstName, LastName, NationalIDNumber, JobTitle).';
            RETURN;
        END

        IF @MaritalStatus NOT IN ('S', 'M') OR @Gender NOT IN ('M', 'F')
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'MaritalStatus debe ser S/M y Gender debe ser M/F.';
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE NationalIDNumber = @NationalIDNumber OR LoginID = @LoginID)
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Ya existe un empleado con ese NationalIDNumber o LoginID.';
            RETURN;
        END

        BEGIN TRANSACTION;

            INSERT INTO Person.BusinessEntity (rowguid, ModifiedDate)
            VALUES (NEWID(), GETDATE());

            SET @NuevoID = SCOPE_IDENTITY();

            INSERT INTO Person.Person (BusinessEntityID, PersonType, NameStyle, FirstName, MiddleName, LastName, EmailPromotion, rowguid, ModifiedDate)
            VALUES (@NuevoID, 'EM', 0, @FirstName, @MiddleName, @LastName, 0, NEWID(), GETDATE());

            INSERT INTO HumanResources.Employee (
                BusinessEntityID, NationalIDNumber, LoginID, JobTitle, BirthDate, 
                MaritalStatus, Gender, HireDate, SalariedFlag, VacationHours, 
                SickLeaveHours, CurrentFlag, rowguid, ModifiedDate
            )
            VALUES (
                @NuevoID, @NationalIDNumber, @LoginID, @JobTitle, @BirthDate,
                @MaritalStatus, @Gender, @HireDate, 1, 0, 0, 1, NEWID(), GETDATE()
            );

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = 'Empleado registrado correctamente.';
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