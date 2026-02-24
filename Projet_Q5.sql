CREATE OR REPLACE PROCEDURE Lost_Book (
    i_Card_ID IN NUMBER,        -- Identifiant de la carte de membre
    i_Book_ID IN NUMBER         -- Identifiant du livre perdu
) IS
    v_Lost_Cost NUMBER;         -- Variable pour stocker le coût de la perte du livre
    v_Card_Status VARCHAR2(10); -- Variable pour stocker l'état de la carte
    v_Book_Status VARCHAR2(10); -- Variable pour stocker l'état du livre
BEGIN
    -- Vérifier l'état du livre (s'il est emprunté ou non)
    SELECT Status INTO v_Book_Status
    FROM BOOK
    WHERE Book_ID = i_Book_ID;
	


    IF v_Book_Status != 'RENTED' THEN
        DBMS_OUTPUT.PUT_LINE('Le livre doit etre emprunte avant d''etre declare perdu.');
        RETURN; -- Sortie prématurée de la procédure
    END IF;

    -- Vérifier le coût de la perte du livre
    SELECT Lost_Cost INTO v_Lost_Cost
    FROM BOOK
    WHERE Book_ID = i_Book_ID;

    -- Mettre à jour l'état du livre à 'LOST'
    UPDATE BOOK
    SET Status = 'LOST'
    WHERE Book_ID = i_Book_ID;

    -- Mettre à jour l'état de la carte à 'INACTIVE'
    UPDATE CARD
    SET Status = 'INACTIVE'
    WHERE Card_ID = i_Card_ID;

    -- Ajouter les frais de perte du livre dans la colonne Late_Fees de la table CARD
    UPDATE CARD
    SET Late_Fees = Late_Fees + v_Lost_Cost
    WHERE Card_ID = i_Card_ID;

    -- Afficher un message de confirmation
    DBMS_OUTPUT.PUT_LINE('Le livre a ete marque comme perdu et des frais ont ete appliques a la carte.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnee trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue ');
END;
/
