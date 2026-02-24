CREATE OR REPLACE PROCEDURE Borrow_Book (
    i_Card_ID IN NUMBER,        -- Identifiant de la carte de membre
    i_Book_ID IN NUMBER         -- Identifiant du livre à emprunter
) IS
    v_Card_Status VARCHAR2(10); -- Variable pour stocker l'état de la carte
    v_Book_Status VARCHAR2(10); -- Variable pour stocker l'état du livre
    v_Return_Date DATE;         -- Date de retour prévue (15 jours après l'emprunt)
BEGIN
    -- Vérifier l'état de la carte
    SELECT Status INTO v_Card_Status
    FROM CARD
    WHERE Card_ID = i_Card_ID;
    
    -- Si la carte n'est pas ACTIVE, générer une erreur
    IF v_Card_Status != 'ACTIVE' THEN
        DBMS_OUTPUT.PUT_LINE('La carte n''est pas ACTIVE. Impossible d''emprunter le livre.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Vérifier si le livre est disponible
    SELECT Status INTO v_Book_Status
    FROM BOOK
    WHERE Book_ID = i_Book_ID;
    
    -- Si le livre n'est pas disponible, générer une erreur
    IF v_Book_Status != 'AVAILABLE' THEN
        DBMS_OUTPUT.PUT_LINE('Le livre n''est pas DISPONIBLE.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;
    
    -- Calculer la date de retour (15 jours à partir de la date actuelle)
    v_Return_Date := SYSDATE + 15;
    
    -- Insérer une nouvelle ligne dans la table RENTAL pour enregistrer l'emprunt
    INSERT INTO RENTAL (Card_ID, Book_ID, Rent_Date, Return_Date)
    VALUES (i_Card_ID, i_Book_ID, SYSDATE, v_Return_Date);
    
    -- Mettre à jour le statut du livre à RENTED
    UPDATE BOOK
    SET Status = 'RENTED'
    WHERE Book_ID = i_Book_ID;
    
    DBMS_OUTPUT.PUT_LINE('Le livre a ete emprunte avec succes. Retour prevu le ' || TO_CHAR(v_Return_Date, 'DD/MM/YYYY'));
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnee trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue');
END;
/
