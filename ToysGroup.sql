USE ToysGroup

-- Eliminazione di tabelle e viste esistenti per evitare errori di duplicazione e garantire una nuova creazione pulita

DROP TABLE IF EXISTS Sales;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Country;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS Region;
DROP VIEW IF EXISTS VistaProdotti;
DROP VIEW IF EXISTS VistaGeografia;

-- Creazione delle tabelle principali con chiavi primarie e relazioni per garantire l’integrità referenziale

CREATE TABLE Category (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(100)
);

CREATE TABLE Region (
    RegionID INT PRIMARY KEY,
    RegionName VARCHAR(100)
);

CREATE TABLE Product (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    CategoryID INT,
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

CREATE TABLE Country (
    CountryID INT PRIMARY KEY,
    CountryName VARCHAR(100),
    RegionID INT,
    FOREIGN KEY (RegionID) REFERENCES Region(RegionID)
);

CREATE TABLE Sales (
    SalesID INT PRIMARY KEY,
    ProductID INT,
    CountryID INT,
    SaleDate DATE,
    Quantity INT,
    Amount DECIMAL(10,2),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (CountryID) REFERENCES Country(CountryID)
);

-- Inserimento di dati di esempio nelle tabelle e verifica tramite SELECT del corretto popolamento

INSERT INTO Category VALUES
(1, 'Bikes'),
(2, 'Clothing');


INSERT INTO Region VALUES
(1, 'WestEurope'),
(2, 'SouthEurope');

INSERT INTO Product VALUES
(1, 'Bike-100', 1),
(2, 'Bike-200', 1),
(3, 'Gloves M', 2);

INSERT INTO Country VALUES
(1, 'France', 1),
(2, 'Germany', 1),
(3, 'Italy', 2);

INSERT INTO Sales VALUES
(1, 1, 1, '2024-01-10', 10, 1000.00),
(2, 2, 2, '2024-02-15', 5, 750.00),
(3, 3, 3, '2024-03-20', 20, 400.00);

SELECT * FROM Category;
SELECT * FROM Region;
SELECT * FROM Product;
SELECT * FROM Country;
SELECT * FROM Sales;

-- Query per verificare unicità PK

SELECT CategoryID, COUNT(*) AS Conteggio
FROM Category
GROUP BY CategoryID
HAVING COUNT(*) > 1;

SELECT CountryID, COUNT(*) AS Conteggio
FROM Country
GROUP BY CountryID
HAVING COUNT(*) > 1;

SELECT ProductID, COUNT(*) AS Conteggio
FROM Product
GROUP BY ProductID
HAVING COUNT(*) > 1;

SELECT CountryID, COUNT(*) AS Conteggio
FROM Country
GROUP BY CountryID
HAVING COUNT(*) > 1;

SELECT SalesID, COUNT(*) AS Conteggio
FROM Sales
GROUP BY SalesID
HAVING COUNT(*) > 1;

-- Estrazione delle transazioni con dettagli completi tramite JOIN e calcolo condizione >180 giorni


SELECT 
    s.SalesID AS CodiceDocumento,
    s.SaleDate AS DataVendita,
    p.ProductName AS NomeProdotto,
    c.CategoryName AS Categoria,
    co.CountryName AS Stato,
    r.RegionName AS Regione,
    CASE 
        WHEN DATEDIFF(DAY, s.SaleDate, GETDATE()) > 180 THEN 'True'
        ELSE 'False'
    END AS Oltre_180_Giorni
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
JOIN Country co ON s.CountryID = co.CountryID
JOIN Region r ON co.RegionID = r.RegionID;

-- Selezione dei prodotti con quantità venduta superiore alla media nell’ultimo anno disponibile

SELECT 
    s.ProductID,
    SUM(s.Quantity) AS TotaleVenduto
FROM Sales s
WHERE YEAR(s.SaleDate) = (
    SELECT MAX(YEAR(SaleDate)) FROM Sales
)
GROUP BY s.ProductID
HAVING SUM(s.Quantity) > (
    SELECT AVG(Quantity)
    FROM Sales
    WHERE YEAR(SaleDate) = (
        SELECT MAX(YEAR(SaleDate)) FROM Sales
    )
);

-- Calcolo del fatturato totale per prodotto e per anno tramite aggregazione delle vendite

SELECT 
    p.ProductName,
    YEAR(s.SaleDate) AS Anno,
    SUM(s.Amount) AS FatturatoTotale
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
GROUP BY 
    p.ProductName,
    YEAR(s.SaleDate);

 -- Calcolo del fatturato totale per stato e anno con ordinamento per anno e fatturato decrescente

SELECT 
    co.CountryName AS Stato,
    YEAR(s.SaleDate) AS Anno,
    SUM(s.Amount) AS FatturatoTotale
FROM Sales s
JOIN Country co ON s.CountryID = co.CountryID
GROUP BY 
    co.CountryName,
    YEAR(s.SaleDate)
ORDER BY 
    Anno,
    FatturatoTotale DESC;

-- Individuazione della categoria più richiesta in base alla quantità totale venduta

    SELECT TOP 1
    c.CategoryName,
    SUM(s.Quantity) AS TotaleVenduto
FROM Sales s
JOIN Product p ON s.ProductID = p.ProductID
JOIN Category c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY TotaleVenduto DESC;

-- Individuazione dei prodotti invenduti tramite LEFT JOIN e filtro sui valori NULL

SELECT p.ProductName
FROM Product p
LEFT JOIN Sales s ON p.ProductID = s.ProductID
WHERE s.ProductID IS NULL;

-- Creazione di una vista denormalizzata dei prodotti con categoria e verifica del contenuto

GO

CREATE VIEW VistaProdotti AS
SELECT 
    p.ProductID,
    p.ProductName,
    c.CategoryName
FROM Product p
JOIN Category c ON p.CategoryID = c.CategoryID;

GO

SELECT * FROM VistaProdotti;

-- Creazione di una vista per le informazioni geografiche (stato e regione) e verifica del contenuto

GO

CREATE VIEW VistaGeografia AS
SELECT 
    co.CountryName,
    r.RegionName
FROM Country co
JOIN Region r ON co.RegionID = r.RegionID;

GO

SELECT * FROM VistaGeografia;