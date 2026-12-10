/*
Proyecto integrador ABD — Implementación
Archivo: 01_funciones_escalares.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Migración previa para agregar la columna CreditLimit a Sales.Customer e implementación de 3 funciones escalares deterministas/negocio: fn_CalcularEdad, fn_CalcularPrecioConIVA (16%) y fn_EvaluarCredito (>= $7,500).

Precondiciones: 
- Base de datos AdventureWorks2014 restaurada y en estado ONLINE.
- Permisos de ddl_admin / db_owner para alterar Sales.Customer y crear funciones en dbo.
Parámetros y resultados esperados: 
- fn_CalcularEdad(@BirthDate DATE) -> INT (edad exacta o NULL si es fecha futura/nula).
- fn_CalcularPrecioConIVA(@ListPrice MONEY) -> DECIMAL(12,2) (precio con 16% de IVA o 0.00 si es negativo).
- fn_EvaluarCredito(@CreditLimit MONEY) -> VARCHAR(15) ('Aprobado' si >= 7500, 'No aprobado' en caso contrario).
Evidencia de ejecución: Consulta a sys.objects (type = 'FN') y pruebas unitarias SELECT dbo.fn_... retornando valores esperados.
*/

USE AdventureWorks2014;
GO

IF COL_LENGTH('Sales.Customer', 'CreditLimit') IS NULL
BEGIN
    ALTER TABLE Sales.Customer 
    ADD CreditLimit MONEY NULL CONSTRAINT DF_Customer_CreditLimit DEFAULT (5000.00) WITH VALUES;
END
GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad (@BirthDate DATE)
RETURNS INT
AS
BEGIN
    IF @BirthDate IS NULL OR @BirthDate > GETDATE()
        RETURN NULL;

    DECLARE @Edad INT;
    SET @Edad = DATEDIFF(YEAR, @BirthDate, GETDATE()) - 
                CASE 
                    WHEN (MONTH(@BirthDate) > MONTH(GETDATE())) OR 
                         (MONTH(@BirthDate) = MONTH(GETDATE()) AND DAY(@BirthDate) > DAY(GETDATE())) 
                    THEN 1 
                    ELSE 0 
                END
    RETURN @Edad
END
GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA (@ListPrice MONEY)
RETURNS DECIMAL(12,2)
AS
BEGIN
    IF @ListPrice IS NULL OR @ListPrice < 0
        RETURN 0.00;

    RETURN CAST(@ListPrice * 1.16 AS DECIMAL(12,2));
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito (@CreditLimit MONEY)
RETURNS VARCHAR(15)
AS
BEGIN
    IF ISNULL(@CreditLimit, 0) >= 7500.00
        RETURN 'Aprobado';

    RETURN 'No aprobado';
END;
GO