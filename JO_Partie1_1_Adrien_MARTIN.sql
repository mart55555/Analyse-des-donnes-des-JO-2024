-- mart0564

--Ajout contrainte de cle primaire sur l'attribut numPers de la table PERSONNE
ALTER TABLE PERSONNE
ADD CONSTRAINT pk_numPers PRIMARY KEY(numPers);

--Ajout contrainte de clé primaire sur l’attribut cdPays de la table PAYS
ALTER TABLE PAYS
ADD CONSTRAINT pk_cdPays PRIMARY KEY(cdPays);

--Requete qui donne la liste des pays non anglais de la table PERSONNE
SELECT DISTINCT pays
FROM PERSONNE
WHERE pays NOT IN (SELECT nomang
                    FROM PAYS)
ORDER BY pays;


UPDATE PAYS
SET nomfr = SUBSTR(nomfr, 1, LENGTH(nomfr)-1)
WHERE SUBSTR(nomfr, LENGTH(nomfr), 1) = ' ';



UPDATE PAYS
SET nomang = SUBSTR(nomang, 1, LENGTH(nomang)-1)
WHERE SUBSTR(nomang,  LENGTH(nomang), 1) = ' ';

UPDATE PERSONNE
SET pays = 'Viet Nam'
WHERE pays = 'Vietnam';



UPDATE PERSONNE 
SET pays = 'United States of America'
WHERE pays = 'United States';

UPDATE PERSONNE
SET pays = 'United Kingdom of Great Britain and Northern Ireland'
WHERE pays = 'United Kingdom';

UPDATE PERSONNE
SET pays = 'Korea (the Republic of)'
WHERE pays = 'South Korea';

COMMIT;


ALTER TABLE PERSONNE
ADD cdPays CHAR(3);

UPDATE PERSONNE
SET cdPays = (Select cdpays
                from pays
                where (nomang=pays));

ALTER TABLE PERSONNE
DROP COLUMN pays;

ALTER TABLE PERSONNE
ADD CONSTRAINT fk_personne_pays FOREIGN KEY(cdpays)
    REFERENCES PAYS(cdPays);

DELETE FROM PAYS
WHERE nomang = 'France';
--cette suppression �choue car le pays 'France' est encore r�f�renc� dans la table PERSONNE 
--via une contrainte de cl� �trang�re, 
--ce qui emp�che sa suppression afin de garantir l'int�grit� r�f�rentielle 

--R1
SELECT COUNT(DISTINCT cdpays) as "Pays different"
FROM PERSONNE;

--R2
SELECT cdpays, region , count(numPers) as "nombre de personne"
FROM PERSONNE
WHERE UPPER(cdpays) = 'FRA' or UPPER(cdpays) = 'BEL'
GROUP BY cdpays , region
ORDER BY cdpays ,region;

--R3

SELECT cdpays , count(numPers)
FROM PERSONNE
GROUP BY cdpays
HAVING count(numPers)>8
ORDER BY cdpays;

--R4

SELECT nomPers , pnomPers
FROM PERSONNE
WHERE dateNais = (SELECT MIN(dateNais)
                  from personne);

--R5

SELECT cdpays
FROM PERSONNE
group by cdpays
having count(numPers) = (SELECT Max(count(numPers))
                            FROM PERSONNE
                            group by cdpays)
;

--R6

SELECT p1.nomPers , p1.pnomPers, ROUND(MONTHS_Between(sysdate, p1.dateNais)/12, 0) as "age doyen" , 
p1.cdpays
FROM PERSONNE p1
WHERE p1.dateNais = (SELECT Min(p2.dateNais)
                    FROM Personne p2
                    WHERE p1.cdpays = p2.cdpays
                    )
order by 3 DESC;

--R7

SELECT COUNT(pr.numPers) AS "nb pers", ps.nomAng AS pays
FROM PAYS ps
    left JOIN PERSONNE pr ON (pr.cdPays = ps.cdPays)
WHERE UPPER(continent)= 'OCÉANIE'
AND UPPER(ps.nomFr) LIKE '%A%E'
GROUP BY ps.nomAng
ORDER BY ps.nomAng;


