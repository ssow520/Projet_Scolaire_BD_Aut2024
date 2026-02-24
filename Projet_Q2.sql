CREATE OR REPLACE PROCEDURE Automatic_Renewal (
    i_Card_ID IN NUMBER,        -- Identifiant de la carte de membre
    i_Book_ID IN NUMBER         -- Identifiant du livre à renouveler
) IS
    v_Card_Status VARCHAR2(10); -- Variable pour stocker l'état de la carte
    v_Book_Status VARCHAR2(10); -- Variable pour stocker l'état du livre
    v_Return_Date DATE;         -- Variable pour la date de retour actuelle
    v_Rental_Date DATE;         -- Variable pour la date de location
    v_Due_Date DATE;            -- Variable pour la date d'échéance du livre
BEGIN
    -- Vérifier l'état de la carte
    SELECT Status INTO v_Card_Status
    FROM CARD
    WHERE Card_ID = i_Card_ID;
    
    -- Si la carte n'est pas ACTIVE, générer une erreur
    IF v_Card_Status != 'ACTIVE' THEN
        DBMS_OUTPUT.PUT_LINE('La carte n''est pas ACTIVE. Impossible de renouveler le livre.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Vérifier l'état du livre
    SELECT Status INTO v_Book_Status
    FROM BOOK
    WHERE Book_ID = i_Book_ID;
    
    -- Si le livre est RÉSERVÉ, générer une erreur
    IF v_Book_Status = 'RESERVED' THEN
        DBMS_OUTPUT.PUT_LINE('Le livre est reserve. Impossible de renouveler.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;

    -- Vérifier si le livre est déjà retourné (Return_Date est NULL)
    SELECT Return_Date INTO v_Return_Date
    FROM RENTAL
    WHERE Card_ID = i_Card_ID AND Book_ID = i_Book_ID;
    
    -- Si le livre est déjà retourné, il ne peut pas être renouvelé
    IF v_Return_Date IS NOT NULL THEN
        DBMS_OUTPUT.PUT_LINE('Le livre a deja ete retourne. Impossible de renouveler.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;

    -- Vérifier la date d'échéance du livre (DUE_DATE)
    SELECT Due_Date INTO v_Due_Date
    FROM RENTAL
    WHERE Card_ID = i_Card_ID AND Book_ID = i_Book_ID;
    
    -- Si le livre est en retard, il ne peut pas être renouvelé
    IF SYSDATE > v_Due_Date THEN
        DBMS_OUTPUT.PUT_LINE('Le livre est en retard. Impossible de renouveler.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;

    -- Insérer une nouvelle ligne dans la table RENTAL pour le renouvellement
    INSERT INTO RENTAL (Card_ID, Book_ID, Rent_Date, Return_Date, Due_Date)
    VALUES (i_Card_ID, i_Book_ID, SYSDATE, NULL, v_Due_Date + 15);  -- 15 jours de renouvellement
    
    DBMS_OUTPUT.PUT_LINE('Le renouvellement a ete effectue avec succes. Date d''echeance du renouvellement : ' || TO_CHAR(v_Due_Date + 15, 'DD/MM/YYYY'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnee trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue');
END;
/
