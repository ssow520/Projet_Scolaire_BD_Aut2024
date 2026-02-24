SET SERVEROUTPUT ON;
SET VERIFY OFF; 

DECLARE
    -- Déclaration des variables locales
    i_Card_ID NUMBER := &i_Card_ID;  -- Utilisation de la variable de substitution pour l'ID de la carte
    i_Book_ID NUMBER := &i_Book_ID;  -- Utilisation de la variable de substitution pour l'ID du livre
BEGIN
    -- Appel de la procédure avec les paramètres définis
    Reserve_Book(i_Card_ID, i_Book_ID);
    
    -- Si la réservation est effectuée avec succès, afficher un message
    DBMS_OUTPUT.PUT_LINE('Réservation effectuée avec succès pour le livre ID ' || i_Book_ID || ' et la carte ID ' || i_Card_ID);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donnée trouvée pour la carte ou le livre avec les ID spécifiés.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue lors de l''exécution');
END;
/
