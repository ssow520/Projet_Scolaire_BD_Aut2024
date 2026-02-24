SET SERVEROUTPUT ON;
SET VERIFY OFF;

DECLARE
    v_Card_ID NUMBER := &CARD_ID;    -- Identifiant de la carte de membre (variable de substitution)
    v_Book_ID NUMBER := &BOOK_ID;    -- Identifiant du livre à emprunter (variable de substitution)
BEGIN
    -- Appel de la procédure Borrow_Book
        Borrow_Book(v_Card_ID, v_Book_ID);

EXCEPTION
-- Exception si la carte n'est pas active
     WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur lors de l''emprunt du livre');
END;
/
