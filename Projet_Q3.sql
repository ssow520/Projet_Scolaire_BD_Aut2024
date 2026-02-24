CREATE OR REPLACE PROCEDURE Reserve_Book (
    i_Card_ID IN NUMBER,        -- Identifiant de la carte de membre
    i_Book_ID IN NUMBER         -- Identifiant du livre à réserver
) IS
    v_Card_Status VARCHAR2(10); -- Variable pour stocker l'état de la carte
    v_Book_Status VARCHAR2(10); -- Variable pour stocker l'état du livre
BEGIN
    -- Vérifier l'état de la carte
    SELECT Status INTO v_Card_Status
    FROM CARD
    WHERE Card_ID = i_Card_ID;
    
    -- Si la carte n'est pas ACTIVE, générer une erreur
    IF v_Card_Status != 'ACTIVE' THEN
        DBMS_OUTPUT.PUT_LINE('La carte n''est pas ACTIVE. Impossible de réserver le livre.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Vérifier l'état du livre
    SELECT Status INTO v_Book_Status
    FROM BOOK
    WHERE Book_ID = i_Book_ID;
    
    -- Si le livre est déjà réservé, générer une erreur
    IF v_Book_Status = 'RESERVED' THEN
        DBMS_OUTPUT.PUT_LINE('Le livre est deja reserve. Impossible de reserver a nouveau.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Si le livre est ni RENTED ni AVAILABLE, générer une erreur
    IF v_Book_Status NOT IN ('RENTED', 'AVAILABLE') THEN
        DBMS_OUTPUT.PUT_LINE('Le livre ne peut pas etre reserve (il n''est ni emprunte ni disponible).');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Insérer une nouvelle ligne dans la table Reservation
    INSERT INTO RESERVATION (Card_ID, Book_ID, Reservation_Date)
    VALUES (i_Card_ID, i_Book_ID, SYSDATE);  -- La date actuelle est enregistrée pour la réservation
    
    -- Mettre à jour l'état du livre à RESERVED
    UPDATE BOOK
    SET Status = 'RESERVED'
    WHERE Book_ID = i_Book_ID;
    
    DBMS_OUTPUT.PUT_LINE('Reservation effectuee avec succes pour le livre avec ID ' || i_Book_ID);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnee trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue');
END;
/
