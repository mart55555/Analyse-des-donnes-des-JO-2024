--mart0564

--Partie 1

--a)
--Insertions dans TypeSite
INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('1', 'Centre aquatique');

INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('2', 'Espace urbain embl�matique');

INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('3', 'Salle int�rieure');

INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('4', 'Site naturel/plein air');

INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('5', 'Stade');

INSERT INTO TYPESITE (numTpSite, libTpSite)
VALUES ('6', 'V�lodrome');


--Insertions dans Departement
INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('06', 'Alpes-Maritimes');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('13', 'Bouches-du-Rh�ne');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('33', 'Gironde');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('36', 'Indre');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('42', 'Loire');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('44', 'Loire-Atlantique');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('59', 'Nord');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('69', 'Rh�ne');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('75', 'Paris');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('77', 'Seine-et-Marne');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('78', 'Yvelines');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('92', 'Hauts-de-Seine');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('93', 'Seine-Saint-Denis');

INSERT INTO DEPARTEMENT (cdDpt, nomDpt)
VALUES ('987', 'Nouvelle-Cal�donie');


--Insertions dans Panier
INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('1', 'Pr�liminaires/S�ries');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('2', 'Qualifications');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('3', 'Demi-finales');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('4', 'Finales');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('5', 'Eliminatoires');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('6', 'Rep�chage');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('7', 'Match pour le bronze');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('8', 'Entra�nements');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('9', 'Match de classement');

INSERT INTO PANIER (cdPanier, libPanier)
VALUES ('10', 'Inclassables');


--c)
INSERT INTO DISCIPLINE
SELECT cdDiscip, libDiscipFr, libDiscipAn
FROM JO2024.DISCIPLINE_IMPORT;

ALTER TABLE ATHLETE
ADD cdDiscip CHAR(4);

ALTER TABLE ATHLETE
ADD CONSTRAINT fk_code_discipline FOREIGN KEY(cdDiscip)
    REFERENCES DISCIPLINE(cdDiscip);
    
UPDATE ATHLETE a
SET cdDiscip = (SELECT DISCIPLINE  
                FROM JO2024.ATHLETE_IMPORT aI
                WHERE a.numAth = aI.numero
                AND cdNation IS NOT NULL AND cdPays IS NOT NULL);
                

--d)
INSERT INTO EPREUVE ( numEpr, cdSite, cdDiscip, cdPanier, nomEpr, phase, genreEpr, typeEpr,
dateDeb, dateFin, tarif, tarifFr)
SELECT numEpr, cdSite, cdDiscip, cdPanier, nomEpr, phase, genreEpr, typeEpr, dateDeb,
        dateFin, tarif, tarifr as "tarifFr"
FROM JO2024.EPREUVE_IMPORT;
                
INSERT INTO PARTICIPATIONJO
SELECT DISTINCT numAth, cdSite, numEpr
FROM JO2024.PARTICIPATION_IMPORT p
WHERE EXISTS (SELECT NULL
                FROM ATHLETE a
                WHERE a.numAth = p.numAth);
               

--e)
CREATE TABLE ACCUEIL (
    cdDiscip CHAR(4),
    cdSite CHAR(3),
    CONSTRAINT pk_ACCUEIL PRIMARY KEY(cdDiscip, cdSite));
    
ALTER TABLE ACCUEIL
ADD CONSTRAINT fk_site
    FOREIGN KEY (cdSite) 
        REFERENCES SITE(cdSite);
        
ALTER TABLE ACCUEIL
ADD CONSTRAINT fk_discipline
    FOREIGN KEY (cdDiscip) 
        REFERENCES DISCIPLINE(cdDiscip);
        
DELETE FROM ACCUEIL
WHERE cdDiscip NOT IN (
    SELECT cdDiscip FROM DISCIPLINE);        
    
    
--f)    
SELECT e.numEpr, 
        s.cdSite
FROM EPREUVE e 
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE UPPER(s.nomSite) = 'TROCAD�RO'    
ORDER BY numEpr;

DROP SEQUENCE date_Achat;

CREATE SEQUENCE date_Achat
INCREMENT BY 25
START WITH  10
MINVALUE 10;

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
SELECT SYSDATE-date_Achat.NEXTVAL, '1', e.numEpr, s.cdSite, 1, null, 'CB'
FROM EPREUVE e 
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE UPPER(s.nomSite) = 'TROCAD�RO';

SELECT e.cdSite
FROM EPREUVE e
JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE s.cdDpt <> '75';
      
INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-30, '1', '1', 'BOR', '3', '2', 'CHQ');  

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-40, '1', '59', 'AQC', '2', '1', 'CHQ');

SELECT e.cdsite as "code site",
        e.numEpr as "numero �preuve",
        s.nomSite as "nom Site",
        e.cdPanier as "Code panier", 
        e.phase  as "Phase"
FROM SITE s 
 JOIN EPREUVE e on (e.cdSite = s.cdSite)
WHERE UPPER(nomSite) LIKE 'ARENA%'
ORDER BY nomSite; 

DROP SEQUENCE numero_Personne;

CREATE SEQUENCE numero_Personne
INCREMENT BY 5
START WITH  2
MINVALUE 2;

DELETE FROM ACHAT;

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '39', 'BCY', '7' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '319', 'CDM', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '50', 'SP1', '3' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '13', 'BCY', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '9', 'VER', '6' ,'4' , 'ESP');
        
INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '39', 'BCY', '7' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '319', 'CDM', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '50', 'SP1', '3' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '13', 'BCY', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '9', 'VER', '6' ,'4' , 'ESP');        
        
INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '39', 'BCY', '9' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '319', 'CDM', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '50', 'SP1', '3' ,'1' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '13', 'BCY', '1' ,null , 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '9', 'VER', '6' ,'4' , 'ESP');        
        
INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '138', 'CPL', '10' , '5' , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '129', 'RGA', '25' , null , 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '77', 'INV', '15' , '7' , 'CHQ');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (SYSDATE-date_Achat.NEXTVAL , numero_Personne.NEXTVAL, '319', 'CDM', '4' , null , 'CHQ');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('15/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 50, 'SP1', 3, 1, 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('20/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 13, 'BCY', 1, NULL, 'CB');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('10/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 9, 'VER', 6, 4, 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('05/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 138, 'CPL', 10, 5, 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('25/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 129, 'RGA', 25, NULL, 'ESP');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('22/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 77, 'INV', 15, 7, 'CHQ');

INSERT INTO ACHAT (dateAchat, numPers, numEpr, cdSite, nbBill, nbBillTr, modeReglt)
VALUES (TO_DATE('18/06/2024', 'DD/MM/YYYY'), numero_Personne.NEXTVAL, 319, 'CDM', 4, NULL, 'CHQ');
--Partie 2

--a)
--R1

--R1 Jointures
SELECT DISTINCT pe.pnomPers ||' '|| pe.nomPers AS "Personne",
        UPPER(pa.nomFr) AS "Pays en Fran�ais"
FROM PERSONNE pe
    JOIN PAYS pa ON (pe.cdPays = pa.cdPays)
    JOIN ACHAT a ON (pe.numPers = a.numPers)
    JOIN EPREUVE e ON (a.numEpr = e.numEpr)
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE s.cdSite <> '75';

--R1 Sous-Requ�te
SELECT pe.pnomPers ||' '|| pe.nomPers AS "Personne",
        UPPER(pa.nomFr) AS "Nom pays" 
FROM PERSONNE pe
    JOIN PAYS pa ON (pe.cdPays = pa.cdPays)
WHERE pe.numPers IN (SELECT numPers
                FROM ACHAT 
                WHERE numEpr IN (SELECT numEpr
                                FROM EPREUVE
                                WHERE cdSite IN (SELECT cdSite
                                        FROM SITE 
                                        WHERE cdSite <> '75')));
                                        
-- Retourne 1 ligne


--R2
SELECT e.nomEpr AS "Epreuve",
        p.libPanier AS "Panier",
        s.nomSite AS "Site",
        a.nbBill AS "Nombre billets",
        a.nbBillTr AS "Nombre billets tarif r�duit",
        e.tarif AS "Tarif",
        e.tarifFr AS "Tarif R�duit",
        (a.nbBill*e.tarif) AS "Recette"
FROM EPREUVE e
        JOIN SITE s ON (e.cdSite = s.cdSite)
        JOIN PANIER p ON (e.cdPanier = p.cdPanier)
        JOIN ACHAT a ON (e.numEpr = a.numEpr)
WHERE UPPER(e.typeEpr) IN ('ATH', 'HATH')
AND UPPER(s.nomSite) LIKE '%ARENA%'
AND UPPER(p.libPanier) LIKE '%FINAL%'
ORDER BY p.libPanier;

--Retourne 1 ligne


--R3
SELECT  DISTINCT s.nomSite as "nom Site",
        NVl(d.libDiscipFr, 'aucune discipline') AS "Discipline"
FROM SITE s
    JOIN TYPESITE ts ON (ts.numTpSite = s.numTpSite)
    LEFT JOIN EPREUVE e ON (e.cdSite = s.cdSite)
    LEFT JOIN DISCIPLINE d ON (d.cdDiscip = e.cdDiscip)
WHERE UPPER(libTpSite) LIKE 'ESPACE URBAIN%'
ORDER BY 1,2;

--Retourne 20 lignes donc 20 sites 


--R4

--R4 Jointure
SELECT a.nomAth as "nom Athlète",
        a.pnomAth as "prenom Athlète",
        d.libDiscipFr as "libillé discipline en francais",
        a.cdPays AS "Pays",
        a.cdNation AS "Nationalit�"
FROM ATHLETE a
     LEFT JOIN PARTICIPATIONJO pj ON (pj.numAth = a.numAth)
     JOIN DISCIPLINE d ON (d.cdDiscip = a.cdDiscip)
WHERE UPPER(a.cdPays) <> UPPER(a.cdNation)
AND pj.numEpr IS NULL
ORDER BY 1;

--R4 Minus 
SELECT a.nomAth as "nom Athlète",
       a.pnomAth as "prenom Athlète",
       d.libDiscipFr as "libillé discipline en francais",
       a.cdPays AS "Pays",
       a.cdNation AS "Nationalit�"
FROM ATHLETE a
    JOIN DISCIPLINE d ON (d.cdDiscip = a.cdDiscip)
WHERE UPPER(a.cdPays) <> UPPER(a.cdNation)
MINUS
SELECT a.nomAth as "nom Athlète",
       a.pnomAth as "prenom Athlète",
       d.libDiscipFr as "libillé discipline en francais",
       a.cdPays AS "Pays",
       a.cdNation AS "Nationalit�"
FROM ATHLETE a
    JOIN PARTICIPATIONJO pj ON (pj.numAth = a.numAth)
    JOIN DISCIPLINE d ON (d.cdDiscip = a.cdDiscip)
WHERE UPPER(a.cdPays) <> UPPER(a.cdNation)
ORDER BY 1;

--R4 Sous-requ�te NOT EXISTS  
SELECT a.nomAth as "nom Athlète",
       a.pnomAth as "prenom Athlète",
       d.libDiscipFr as "libillé discipline en francais",
       a.cdPays AS "Pays",
       a.cdNation AS "Nationalit�"
FROM ATHLETE a
JOIN DISCIPLINE d ON (d.cdDiscip = a.cdDiscip)
WHERE UPPER(a.cdPays) <> UPPER(a.cdNation)
AND NOT EXISTS (SELECT NULL
                FROM PARTICIPATIONJO pj
                WHERE pj.numAth = a.numAth)
ORDER BY a.nomAth;     

--Retourne 8 lignes


--R5
SELECT UPPER(nomath) || ' ' || pnomath AS "Personne" ,
        dateNais AS "Date de naissance",
        'ATHLETE' AS "Type personne"
FROM ATHLETE 
WHERE cdPays = 'FRA'
  AND dateNais < '05/10/1985'
UNION
SELECT UPPER(nomPers) || ' ' || pnomPers AS "Personne",
        dateNais AS "Date de naissance",
        'SPECTATEUR' AS "Type personne"
FROM PERSONNE
WHERE cdPays = 'FRA'
AND dateNais < '05/10/1985'
ORDER BY 1;

--Retourne 19 lignes


--b)
--R6 
SELECT COUNT(typeEpr) AS "Type Epreuve"
FROM EPREUVE
WHERE typeEpr  LIKE 'H%'
AND cdSite IN (SELECT cdSite
                FROM SITE
                WHERE UPPER(nomSite) LIKE 'STADE%');

-- Nombre d'�preuves paralympique dont le nom du site commence par "stade"


--R7 
SELECT p.nomPers || ' ' ||  p.pnomPers AS "Personne",
        MIN(p.dateNais) AS "Date de naissance",
        p.cdPays AS "Pays"
FROM PERSONNE p
        LEFT JOIN ACHAT a ON (p.numPers = a.numPers)
WHERE p.dateNais BETWEEN '01/01/1980' AND '31/12/1980'
GROUP BY p.cdPays, p.nomPers, p.pnomPers;
-- Liste des personnes n�es en 1980 les plus vieilles par pays qui ont effectu� un achat ou non



--R8 
SELECT p.numPers as "numero Personne",
        ps.nomAng as "Nom en anglais",
        p.nomPers || '-' || p.pnomPers AS nom_complet,
        SUM(a.nbBill) AS total_billets,
        SUM(a.nbBillTr) AS total_billets_reduits
FROM PERSONNE p
    JOIN ACHAT a ON (p.numPers = a.numPers)
    JOIN PAYS ps ON (ps.cdPays = p.cdPays)
WHERE UPPER(ps.nomAng) = 'INDONESIA'
GROUP BY p.numPers, p.nomPers, p.pnomPers, ps.nomAng 
HAVING SUM(a.nbBill) > AVG(a.nbBill);

--Liste des personnes d�Indon�sie qui ont achet� un nombre total de billets sup�rieur � la moyenne


--R9
SELECT COUNT(a.numAth) AS "Nombre d'athl�tes",
        a.cdPays AS "Pays"
FROM ATHLETE a 
        LEFT JOIN PARTICIPATIONJO p ON (a.numAth = p.numAth)
WHERE p.numAth IS NULL
GROUP BY a.cdPays
HAVING COUNT(a.numAth)=(SELECT MAX(COUNT(a.numAth))
                        FROM ATHLETE a
                            LEFT JOIN PARTICIPATIONJO p ON (a.numAth = p.numAth)
                        WHERE p.numAth IS NULL
                        GROUP BY a.cdPays);

--Pays ayant le plus grand nombre d'athl�te qui n'as jamais particip� aux JO


--Insertion pour que la requ�te 10 retourne une ligne
INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'MAM');

INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'HDV');

INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'GRP');

INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'ELA');

INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'EIF');

INSERT INTO ACCUEIL (cdDiscip, cdSite)
VALUES ('TRI', 'VE1');
  

--R10
SELECT d.libDiscipFr AS "Discipline"
FROM DISCIPLINE d
    JOIN ACCUEIL a ON d.cdDiscip = a.cdDiscip
    JOIN SITE s ON a.cdSite = s.cdSite
GROUP BY d.libDiscipFr
HAVING COUNT(DISTINCT s.numTpSite) = (SELECT COUNT(numTpSite)
                                        FROM TYPESITE);

-- Liste la ou les discipline(s) se d�roulant dans tous les type de site 


--c)
REVOKE ALL PRIVILEGES ON ACHAT FROM tali0004;
REVOKE ALL PRIVILEGES ON SITE FROM tali0004;
REVOKE ALL PRIVILEGES ON VIEW_ACHAT_EDITABLE FROM tali0004;
REVOKE ALL PRIVILEGES ON VIEW_EPREUVE_LIMITEE FROM tali0004;

GRANT SELECT ON EPREUVE TO tali0004;
GRANT SELECT, INSERT, UPDATE, DELETE ON SITE TO tali0004;
GRANT SELECT, DELETE, UPDATE(dateAchat, nbBill, nbBillTr, modeReglt) ON ACHAT TO tali0004;

SELECT cdSite
FROM SITE 
WHERE cdDpt = '36';

CREATE VIEW view_epreuve_limitee AS
SELECT numEpr, cdSite, cdDiscip, cdPanier, nomEpr, phase, 
genreEpr, typeEpr, dateDeb, dateFin
FROM EPREUVE
WHERE cdSite = 'CTX'
AND EXTRACT(MONTH FROM dateDeb) = 8
AND EXTRACT(YEAR FROM dateDeb) = 2024;

GRANT SELECT ON view_epreuve_limitee TO tali0004;
GRANT INSERT(cdSite, numEpr, nomEpr, dateDeb, dateFin) ON view_epreuve_limitee TO tali0004;
GRANT UPDATE(cdSite, numEpr, nomEpr, dateDeb, dateFin) ON view_epreuve_limitee TO tali0004;


--Effectu� sur le compte tali0004
UPDATE MART0564.VIEW_EPREUVE_LIMITEE
SET dateFin = dateFin + 30, 
 dateDeb = dateDeb + 30
WHERE UPPER(nomEpr) = 'SKEET MEN'
AND numEpr IN (SELECT numEpr
                FROM EPREUVE
                WHERE UPPER(phase) LIKE '%FINAL%');

DELETE FROM MART0564.ACHAT
WHERE numEpr IN (SELECT a.numEpr
                    FROM MART0564.ACHAT a
                    JOIN MART0564.EPREUVE e ON (a.numEpr = e.numEpr)
                    WHERE a.dateAchat > e.dateFin);
                    
                    
