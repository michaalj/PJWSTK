-- Lab 02 - SQL Queries

-- TASK 1
-- Display first and last name of all people whose last name
-- does not start with 'E' or 'P', ordered by last name.
SELECT imie || ' ' || nazwisko AS Person
FROM T_Osoba
WHERE nazwisko NOT LIKE 'E%' AND nazwisko NOT LIKE 'P%'
ORDER BY nazwisko;


-- TASK 2
-- Display the name and price of the most expensive product.
SELECT nazwa, cena
FROM T_Produkt
WHERE cena = (SELECT MAX(cena) FROM T_Produkt);
-- alternative:
SELECT nazwa, cena
FROM T_Produkt
ORDER BY cena DESC
FETCH FIRST 1 ROWS ONLY;


-- TASK 3
-- Display full names of people who have never made a purchase.
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS "PEOPLE WITHOUT PURCHASES"
FROM T_Osoba Osoba
WHERE NOT EXISTS (SELECT 1 FROM T_Zakup WHERE klient = Osoba.id);


-- TASK 4.1
-- Display products more expensive than ALL products in the 'fruit' category.
SELECT nazwa, cena
FROM T_Produkt
WHERE cena > ALL (
    SELECT cena FROM T_Produkt
    JOIN T_Kategoria ON T_Produkt.kategoria = T_Kategoria.id
    WHERE T_Kategoria.nazwa = 'fruit'
);

-- TASK 4.2
-- Display products more expensive than ANY product in the 'vegetable' category.
SELECT nazwa, cena
FROM T_Produkt
WHERE cena > ANY (
    SELECT cena FROM T_Produkt
    JOIN T_Kategoria ON T_Produkt.kategoria = T_Kategoria.id
    WHERE T_Kategoria.nazwa = 'vegetable'
);


-- TASK 5
-- Display products, quantities and categories for purchase with id = 4,
-- ordered by quantity descending.
SELECT Produkt.nazwa AS Product, ListaProduktow.ilosc AS Quantity, Kategoria.nazwa AS Category
FROM T_Zakup Zakup
JOIN T_ListaProduktow ListaProduktow ON Zakup.id = ListaProduktow.zakup
JOIN T_Produkt Produkt ON Produkt.id = ListaProduktow.produkt
JOIN T_Kategoria Kategoria ON Kategoria.id = Produkt.kategoria
WHERE Zakup.id = 4
ORDER BY Quantity DESC;


-- TASK 6
-- Display currently employed employees with their position and start date,
-- ordered by start date.
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS Employee,
       Stanowisko.nazwa AS Position,
       Zatrudnienie.Od AS From
FROM T_Zatrudnienie Zatrudnienie
JOIN T_Stanowisko Stanowisko ON Zatrudnienie.stanowisko = Stanowisko.id
JOIN T_Pracownik Pracownik ON Zatrudnienie.pracownik = Pracownik.id
JOIN T_Osoba Osoba ON Osoba.id = Pracownik.id
WHERE Zatrudnienie.do IS NULL
ORDER BY From;


-- TASK 7 - solution using UNION
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS Employee, Szef.nazwisko AS Boss
FROM T_Pracownik Pracownik
JOIN T_Osoba Osoba ON Osoba.id = Pracownik.id
JOIN T_Osoba Szef ON Szef.id = Pracownik.szef
JOIN T_Zatrudnienie Zatrudnienie ON Zatrudnienie.pracownik = Pracownik.id
WHERE Pracownik.szef IS NOT NULL AND Zatrudnienie.Do IS NULL
UNION
SELECT Osoba.imie || ' ' || Osoba.nazwisko, 'No boss'
FROM T_Pracownik Pracownik
JOIN T_Osoba Osoba ON Osoba.id = Pracownik.id
JOIN T_Zatrudnienie Zatrudnienie ON Zatrudnienie.pracownik = Pracownik.id
WHERE Pracownik.szef IS NULL AND Zatrudnienie.Do IS NULL;

-- TASK 7 - alternative solution using CASE
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS Employee,
    CASE
        WHEN Pracownik.szef IS NOT NULL
            THEN (SELECT nazwisko FROM T_Osoba Szef WHERE Pracownik.szef = Szef.id)
        ELSE 'No boss'
    END AS Boss
FROM T_Pracownik Pracownik
JOIN T_Osoba Osoba ON Osoba.id = Pracownik.id
JOIN T_Zatrudnienie Zatrudnienie ON Zatrudnienie.pracownik = Pracownik.id
WHERE Zatrudnienie.Do IS NULL;


-- TASK 8
-- Count how many times each fruit product was purchased.
SELECT Produkt.nazwa AS Product, COUNT(*) AS "PURCHASE COUNT"
FROM T_Produkt Produkt
JOIN T_ListaProduktow ON Produkt.id = T_ListaProduktow.produkt
JOIN T_Zakup ON T_ListaProduktow.zakup = T_Zakup.id
JOIN T_Osoba ON T_Zakup.klient = T_Osoba.id
JOIN T_Kategoria Kategoria ON Produkt.kategoria = Kategoria.id
WHERE Kategoria.nazwa = 'fruit'
GROUP BY Produkt.nazwa;


-- TASK 9
-- Display customers who made purchases in 2020 or 2021 with purchase count.
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS Customer, COUNT(*) AS Purchases
FROM T_Zakup Zakup
JOIN T_Osoba Osoba ON Zakup.klient = Osoba.id
WHERE EXTRACT(YEAR FROM Zakup.Data) IN (2020, 2021)
GROUP BY Osoba.imie, Osoba.nazwisko;


-- TASK 10
-- Display customers who bought more than 20 fish in total.
SELECT Osoba.imie || ' ' || Osoba.nazwisko AS Customer,
       SUM(ListaProduktow.ilosc) AS "FISH QUANTITY"
FROM T_Zakup Zakup
JOIN T_ListaProduktow ListaProduktow ON ListaProduktow.zakup = Zakup.id
JOIN T_Produkt Produkt ON ListaProduktow.produkt = Produkt.id
JOIN T_Kategoria Kategoria ON Kategoria.id = Produkt.kategoria
JOIN T_Osoba Osoba ON Osoba.id = Zakup.klient
WHERE Kategoria.nazwa = 'fish'
GROUP BY Osoba.imie, Osoba.nazwisko
HAVING SUM(ListaProduktow.ilosc) > 20;


-- TASK 11
-- Display products purchased by Peter Paches' boss, ordered by quantity ascending.
SELECT Produkt.nazwa AS Product,
       SUM(ListaProduktow.ilosc) AS Quantity,
       Kategoria.nazwa AS Category
FROM T_Zakup Zakup
JOIN T_ListaProduktow ListaProduktow ON Zakup.id = ListaProduktow.zakup
JOIN T_Produkt Produkt ON ListaProduktow.produkt = Produkt.id
JOIN T_Kategoria Kategoria ON Kategoria.id = Produkt.kategoria
WHERE klient = (
    SELECT Pracownik.szef
    FROM T_Pracownik Pracownik
    JOIN T_Osoba Osoba ON Pracownik.id = Osoba.id
    WHERE Osoba.imie = 'Peter' AND Osoba.nazwisko = 'Paches'
)
GROUP BY Produkt.nazwa, Kategoria.nazwa
ORDER BY Quantity ASC;


-- TASK 12
-- Display products bought by Chris Cnemus with total value.
SELECT Produkt.nazwa AS Product,
       SUM(ilosc) * Produkt.cena || ' PLN' AS Value
FROM T_Zakup Zakup
JOIN T_ListaProduktow ListaProduktow ON Zakup.id = ListaProduktow.zakup
JOIN T_Produkt Produkt ON Produkt.id = ListaProduktow.produkt
JOIN T_Osoba Customer ON Zakup.klient = Customer.id
WHERE Customer.imie = 'Chris' AND Customer.nazwisko = 'Cnemus'
GROUP BY Produkt.nazwa, Produkt.cena
ORDER BY Value;


-- TASK 13
-- Display customers whose total purchase value exceeds 50.
SELECT Customer.imie || ' ' || Customer.nazwisko AS Customer,
       SUM(ilosc * Produkt.cena) || ' PLN' AS Value
FROM T_Zakup Zakup
JOIN T_ListaProduktow ListaProduktow ON Zakup.id = ListaProduktow.zakup
JOIN T_Produkt Produkt ON Produkt.id = ListaProduktow.produkt
JOIN T_Osoba Customer ON Zakup.klient = Customer.id
GROUP BY Customer.imie, Customer.nazwisko
HAVING SUM(ilosc * Produkt.cena) > 50;