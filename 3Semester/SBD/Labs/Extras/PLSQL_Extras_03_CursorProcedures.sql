-- ============================================================
-- Extras - PL/SQL Procedures with Cursors
-- (Oracle PL/SQL)
-- ============================================================

-- -------------------------------------------------------
-- TASK 1
-- Procedure that adjusts lecturer salaries using a cursor:
--   - Below lower bound  → increase by 10%
--   - Above upper bound  → decrease by 10%
-- Prints name and new salary for every changed record.
-- -------------------------------------------------------
CREATE OR REPLACE PROCEDURE AdjustSalaries
    (p_lower_bound IN NUMBER,
     p_upper_bound IN NUMBER)
IS
    CURSOR cur IS
        SELECT d.IdOsoba, o.Imie, o.Nazwisko, d.Placa
        FROM DYDAKTYK d
        JOIN OSOBA    o ON d.IdOsoba = o.IdOsoba
        WHERE d.Placa < p_lower_bound OR d.Placa > p_upper_bound;

    v_new_salary NUMBER(10,2);
BEGIN
    FOR rec IN cur LOOP
        IF rec.Placa < p_lower_bound THEN
            v_new_salary := ROUND(rec.Placa * 1.10, 2);
        ELSE
            v_new_salary := ROUND(rec.Placa * 0.90, 2);
        END IF;

        UPDATE DYDAKTYK SET Placa = v_new_salary WHERE IdOsoba = rec.IdOsoba;

        DBMS_OUTPUT.PUT_LINE(rec.Imie || ' ' || rec.Nazwisko
            || ': salary changed from ' || rec.Placa
            || ' to '                   || v_new_salary);
    END LOOP;
END;
/

EXEC AdjustSalaries(2500, 8000);


-- -------------------------------------------------------
-- TASK 2
-- Create SALARY_GRID table and fill it with a cursor:
--   - Minimum rate → engineer (highest IdStopien = lowest rank)
--   - Each next lower IdStopien (higher rank) → rate +20%
-- After the procedure, apply rates via correlated UPDATE.
-- -------------------------------------------------------

BEGIN
    EXECUTE IMMEDIATE '
        CREATE TABLE SALARY_GRID (
            IdStopien int  NOT NULL REFERENCES STOPIEN(IdStopien),
            Rate      NUMBER(10,2) NOT NULL
        )';
    DBMS_OUTPUT.PUT_LINE('SALARY_GRID created.');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -955 THEN
            DBMS_OUTPUT.PUT_LINE('SALARY_GRID already exists — skipping CREATE.');
        ELSE RAISE;
        END IF;
END;
/

CREATE OR REPLACE PROCEDURE FillSalaryGrid
    (p_min_rate IN NUMBER)
IS
    CURSOR cur_degrees IS
        SELECT IdStopien FROM STOPIEN ORDER BY IdStopien DESC;

    v_rate NUMBER(10,2) := p_min_rate;
BEGIN
    DELETE FROM SALARY_GRID;

    FOR rec IN cur_degrees LOOP
        INSERT INTO SALARY_GRID (IdStopien, Rate) VALUES (rec.IdStopien, v_rate);

        DBMS_OUTPUT.PUT_LINE('Degree id= ' || rec.IdStopien
            || ' | Rate = ' || v_rate);

        v_rate := ROUND(v_rate * 1.20, 2);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('Salary grid filled.');
END;
/

EXEC FillSalaryGrid(2000);

-- Correlated UPDATE: assign rates to all lecturers
UPDATE DYDAKTYK d
SET d.Placa = (
    SELECT sg.Rate
    FROM SALARY_GRID sg
    WHERE sg.IdStopien = d.IdStopien
)
WHERE d.IdStopien IS NOT NULL;

DBMS_OUTPUT.PUT_LINE('Lecturer salaries updated from salary grid.');
