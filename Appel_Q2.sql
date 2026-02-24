SET SERVEROUTPUT ON;
SET VERIFY OFF;

DECLARE
    v_Card_ID NUMBER := &Card_ID;    -- Identifiant de la carte de membre (variable de substitution)
    v_Book_ID NUMBER := &Book_ID;    -- Identifiant du livre à renouveler (variable de substitution)
BEGIN
	-- Appel de la procédure Automatic_Renewal
	Automatic_Renewal(v_Card_ID, v_Book_ID);  -- Appel à la procédure avec les paramètres
     -- En cas de succès, afficher un message
    DBMS_OUTPUT.PUT_LINE('Renouvellement effectuer avec succes pour le livre ID ' || i_Book_ID || ' et la carte ID ' || i_Card_ID);
EXCEPTION
	WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Aucune donne trouvee pour la carte ou le livre.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erreur inattendue lors du renouvellement');
END;
/

