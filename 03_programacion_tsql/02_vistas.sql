/*
Proyecto integrador ABD — Implementación
Archivo: 02_vistas.sql
Equipo: Hernández Herrera Osmar Antonio (Trabajo Individual)

Descripción: Creación de 3 vistas corporativas consolidadas con nombres calificados (Esquema.Tabla) y columnas explícitas (sin SELECT *): vw_EmpleadosDepartamento, vw_DirectorioPersonasFinanzas y vw_ClientesTerritorios.

Precondiciones: 
- Base de datos AdventureWorks2014 restaurada y función dbo.fn_EvaluarCredito compilada previamente.
Parámetros y resultados esperados: 
- vw_EmpleadosDepartamento: listado de empleados activos con su departamento y turno vigente (EndDate IS NULL).
- vw_DirectorioPersonasFinanzas: directorio de personas con correo, teléfono y tarjetas de crédito vinculadas.
- vw_ClientesTerritorios: clientes con nombre, territorio comercial, límite de crédito y estatus evaluado.
Evidencia de ejecución: Consultas SELECT TOP 10 * FROM dbo.vw_... y verificación de acceso bajo roles de área.
*/

USE AdventureWorks2014;
GO

CREATE OR ALTER VIEW dbo.vw_EmpleadosDepartamento
AS
SELECT 
    e.BusinessEntityID AS EmployeeID,
    p.FirstName,
    ISNULL(p.MiddleName, '') AS MiddleName,
    p.LastName,
    e.JobTitle,
    d.Name AS Departamento,
    d.GroupName AS GrupoDepartamento,
    s.Name AS Turno,
    s.StartTime AS HoraEntrada,
    s.EndTime AS HoraSalida,
    edh.StartDate AS FechaAsignacion
FROM HumanResources.Employee e
INNER JOIN Person.Person p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources.EmployeeDepartmentHistory edh 
    ON e.BusinessEntityID = edh.BusinessEntityID AND edh.EndDate IS NULL
INNER JOIN HumanResources.Department d 
    ON edh.DepartmentID = d.DepartmentID
INNER JOIN HumanResources.Shift s 
    ON edh.ShiftID = s.ShiftID;
GO

CREATE OR ALTER VIEW dbo.vw_DirectorioPersonasFinanzas
AS
SELECT 
    p.BusinessEntityID,
    p.PersonType,
    p.FirstName,
    ISNULL(p.MiddleName, '') AS MiddleName,
    p.LastName,
    ISNULL(ea.EmailAddress, 'Sin correo') AS EmailAddress,
    ISNULL(pp.PhoneNumber, 'Sin teléfono') AS PhoneNumber,
    ISNULL(pnt.Name, 'No especificado') AS TipoTelefono,
    ISNULL(cc.CardType, 'Sin tarjeta') AS TipoTarjeta,
    ISNULL(cc.CardNumber, 'N/A') AS NumeroTarjeta
FROM Person.Person p
LEFT JOIN Person.EmailAddress ea 
    ON p.BusinessEntityID = ea.BusinessEntityID
LEFT JOIN Person.PersonPhone pp 
    ON p.BusinessEntityID = pp.BusinessEntityID
LEFT JOIN Person.PhoneNumberType pnt 
    ON pp.PhoneNumberTypeID = pnt.PhoneNumberTypeID
LEFT JOIN Sales.PersonCreditCard pcc 
    ON p.BusinessEntityID = pcc.BusinessEntityID
LEFT JOIN Sales.CreditCard cc 
    ON pcc.CreditCardID = cc.CreditCardID;
GO

CREATE OR ALTER VIEW dbo.vw_ClientesTerritorios
AS
SELECT 
    c.CustomerID,
    c.AccountNumber,
    ISNULL(p.FirstName + ' ' + p.LastName, 'Cliente Corporativo / Tienda') AS NombreCliente,
    ISNULL(st.Name, 'Sin territorio') AS Territorio,
    ISNULL(st.CountryRegionCode, 'N/A') AS CodigoPais,
    ISNULL(st.[Group], 'Sin región') AS RegionGrupo,
    c.CreditLimit,
    dbo.fn_EvaluarCredito(c.CreditLimit) AS EstatusCredito
FROM Sales.Customer c
LEFT JOIN Person.Person p 
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.SalesTerritory st 
    ON c.TerritoryID = st.TerritoryID;
GO