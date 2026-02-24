CREATE OR REPLACE PROCEDURE Return_Book (
    i_Card_ID IN NUMBER,        -- Identifiant de la carte de membre
    i_Book_ID IN NUMBER         -- Identifiant du livre à retourner
) IS
    v_Return_Date DATE;         -- Variable pour stocker la date de retour
    v_Due_Date DATE;            -- Variable pour stocker la date d'échéance
    v_Late_Fees NUMBER := 0;    -- Variable pour stocker les frais de retard
    v_Card_Status VARCHAR2(10); -- Variable pour stocker l'état de la carte
    v_Book_Status VARCHAR2(10); -- Variable pour stocker l'état du livre
    v_Days_Late NUMBER := 0;    -- Nombre de jours de retard
BEGIN
    -- Vérifier l'état du livre
    SELECT Status INTO v_Book_Status
    FROM BOOK
    WHERE Book_ID = i_Book_ID;

    -- Si le livre est réservé, ne peut pas être retourné
    IF v_Book_Status = 'RESERVED' THEN
        DBMS_OUTPUT.PUT_LINE('Le livre est reserve. Impossible de le retourner.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;

    -- Mettre à jour le statut du livre à 'AVAILABLE'
    UPDATE BOOK
    SET Status = 'AVAILABLE'
    WHERE Book_ID = i_Book_ID;
    
    -- Récupérer la date d'échéance (Due_Date) du livre et la date de retour du livre (Return_Date)
    SELECT Due_Date INTO v_Due_Date
    FROM RENTAL
    WHERE Card_ID = i_Card_ID AND Book_ID = i_Book_ID;

    -- Mettre à jour la date de retour (Return_Date) du livre dans la table RENTAL
    UPDATE RENTAL
    SET Return_Date = SYSDATE
    WHERE Card_ID = i_Card_ID AND Book_ID = i_Book_ID;

    -- Vérifier si le livre est retourné en retard (c'est-à-dire si la date de retour dépasse la date d'échéance)
    IF SYSDATE > v_Due_Date THEN
        -- Calculer le nombre de jours de retard
        v_Days_Late := SYSDATE - v_Due_Date;
        
        -- Calculer les frais de retard (0.25$ par jour de retard)
        v_Late_Fees := v_Days_Late * 0.25;

        -- Ajouter les frais de retard à la colonne Late_Fees de la table CARD
        UPDATE CARD
        SET Late_Fees = Late_Fees + v_Late_Fees
        WHERE Card_ID = i_Card_ID;

        -- Mettre à jour l'état de la carte à INACTIVE si le membre est en retard
        UPDATE CARD
        SET Status = 'INACTIVE'
        WHERE Card_ID = i_Card_ID;
        
        DBMS_OUTPUT.PUT_LINE('Frais de retard appliques: ' || v_Late_Fees || ' $');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Le livre a etr retournr a temps. Aucun frais de retard.');
    END IF;

    -- Afficher un message de confirmation de retour
    DBMS_OUTPUT.PUT_LINE('Le livre a ete retourne avec succes.');
    
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnee trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue');
END;
/
