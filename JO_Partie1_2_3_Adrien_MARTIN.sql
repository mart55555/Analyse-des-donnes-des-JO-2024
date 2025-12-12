/*==============================================================*/
/* Nom de SGBD :  ORACLE Version 11g                            */
/* Date de cration :  17/05/2025 16:27:28                      */
/*==============================================================*/

--mart0564 

drop table ACHAT cascade constraints;

drop table DEPARTEMENT cascade constraints;

drop table DISCIPLINE cascade constraints;

drop table EPREUVE cascade constraints;

drop table PANIER cascade constraints;

drop table SITE cascade constraints;

drop table TYPESITE cascade constraints;

/*==============================================================*/
/* Table : DISCIPLINE                                           */
/*==============================================================*/
create table DISCIPLINE 
(
   cdDiscip             CHAR(4)              not null,
   libDiscipFr          VARCHAR2(60)         not null,
   libDiscipAng         VARCHAR2(60),
   constraint PK_DISCIPLINE primary key (cdDiscip)
);

/*==============================================================*/
/* Table : PANIER                                               */
/*==============================================================*/
create table PANIER 
(
   cdPanier             INTEGER              not null,
   libPanier            VARCHAR2(60)         not null,
   constraint PK_PANIER primary key (cdPanier)
);

/*==============================================================*/
/* Table : TYPESITE                                             */
/*==============================================================*/
create table TYPESITE 
(
   numTpSite            INTEGER              not null,
   libTpSite            VARCHAR2(60)         not null,
   constraint PK_TYPESITE primary key (numTpSite)
);

/*==============================================================*/
/* Table : DEPARTEMENT                                          */
/*==============================================================*/
create table DEPARTEMENT 
(
   cdDpt                CHAR(3)              not null,
   nomDpt               VARCHAR2(60)         not null,
   constraint PK_DEPARTEMENT primary key (cdDpt)
);

/*==============================================================*/
/* Table : SITE                                                 */
/*==============================================================*/
create table SITE 
(
   cdSite               CHAR(3)              not null,
   numTpSite            INTEGER              not null,
   cdDpt                CHAR(3)              not null,
   nomSite              VARCHAR2(50)         not null,
   arrond               INTEGER             
      constraint CKC_ARROND_SITE check (arrond is null or (arrond between 1 and 20)),
   longitude            NUMBER(11,8)        not null,
   latitude             NUMBER(11,8)        not null,
   constraint PK_SITE primary key (cdSite),
   constraint FK_SITE_LIEN_TYPESITE foreign key (numTpSite)
         references TYPESITE (numTpSite),
   constraint FK_SITE_LIEN_DEPARTEMENT foreign key (cdDpt)
         references DEPARTEMENT (cdDpt)
);

/*==============================================================*/
/* Table : EPREUVE                                              */
/*==============================================================*/
create table EPREUVE 
(
   numEpr               INTEGER              not null,
   cdSite               CHAR(3)              not null,
   cdDiscip             CHAR(4)              not null,
   cdPanier             INTEGER              not null,
   nomEpr               VARCHAR2(60)         not null,
   phase                VARCHAR2(60)         not null,
   genreEpr             CHAR(1)              not null,
      constraint CKC_GENREEPR_EPREUVE check (genreEpr is null or (genreEpr in ('M','W','O','X'))),
   typeEpr              CHAR(5)              not null,         
      constraint CKC_TYPEEPR_EPREUVE check (typeEpr is null or (typeEpr in ('ATH','HATH','TEAM','HTEAM','COUP','HCOUP'))),
   dateDeb              DATE                 not null,
   dateFin              DATE                 not null,
   tarif                NUMBER(6,2),
   tarifFr              NUMBER(6,2),
   constraint PK_EPREUVE primary key (numEpr, cdSite),
   constraint FK_EPREUVE_LIEN_DISCIPLINE foreign key (cdDiscip)
         references DISCIPLINE (cdDiscip),
   constraint FK_EPREUVE_LIEN_PANIER foreign key (cdPanier)
         references PANIER (cdPanier),
   constraint FK_EPREUVE_LIEN_SITE foreign key (cdSite)
         references SITE (cdSite),
   constraint ck_dateFin_superior_dateDeb CHECK (dateFin >= dateDeb)
);

/*==============================================================*/
/* Table : ACHAT                                                */
/*==============================================================*/
create table ACHAT 
(
   dateAchat            CHAR(4)              not null,
   numPers              INTEGER              not null,
   numEpr               INTEGER              not null,
   cdSite               CHAR(3)              not null,
   nbBill               INTEGER,
   nbBillTR             INTEGER,
   modeReglt            CHAR(3)             
      constraint CKC_MODEREGLT_ACHAT check (modeReglt is null or (modeReglt in ('CB','CHQ','ESP'))),
   constraint PK_ACHAT primary key (dateAchat, numPers, numEpr, cdSite),
   constraint FK_ACHAT_LIEN_EPREUVE foreign key (numEpr, cdSite)
         references EPREUVE (numEpr, cdSite)
);




drop table ATHLETE;
drop table PARTICIPATIONJO;

CREATE TABLE ATHLETE (
    numAth INTEGER not null,
    cdPays CHAR(3) not null,
    cdNation CHAR(3) not null,
    nomAth VARCHAR2(50) not null,
    pnomAth VARCHAR2(50) not null,
    genreAth CHAR(1) not null,
    dateNais DATE,
    constraint PK_ATHLETE primary key(numAth));
    




CREATE TABLE PARTICIPATIONJO (
    numAth INTEGER   not null,
    cdSite CHAR(3)  not null,
    numEpr INTEGER   not null,
    CONSTRAINT pk_participationjo PRIMARY KEY(numAth, numEpr, cdSite),
    CONSTRAINT fk_epreuve FOREIGN KEY(numEpr, cdSite)
            REFERENCES epreuve(numEpr, cdSite), 
    CONSTRAINT fk_athlete FOREIGN KEY(numAth)
            REFERENCES athlete(numAth));
            
            
            

INSERT INTO ATHLETE (numAth, cdPays, cdNation, nomAth, pnomAth, genreAth, dateNais)
SELECT
    numero,       
    cdPays,     
    cdNation,    
    nom,
    prenom,
    DECODE(genre, 'Female', 'F', 'Male', 'M'),
    BIRTH_DATE
FROM JO2024.ATHLETE_IMPORT
WHERE cdNation IS NOT NULL AND cdPays IS NOT NULL;

ALTER TABLE ATHLETE
ADD CONSTRAINT fk_athlete_nation FOREIGN KEY(cdNation)
    REFERENCES PAYS(cdPays)
    ON DELETE SET NULL;

ALTER TABLE ATHLETE
ADD CONSTRAINT fk_athlete_pays FOREIGN KEY(cdPays)
    REFERENCES PAYS(cdPays)
    ON DELETE CASCADE;



ALTER TABLE EPREUVE 
    ADD dureeEp NUMBER GENERATED ALWAYS AS (dateFin - dateDeb) VIRTUAL;


--c)


ALTER TABLE DEPARTEMENT
ADD CONSTRAINT uu_nom_departement UNIQUE (nomDpt);

--Bonus)
CREATE INDEX fk_cdPays_PERSONNE on PERSONNE(cdpays);

CREATE INDEX fk_cdDiscip_EPREUVE on EPREUVE(cdDiscip);
CREATE INDEX fk_cdPanier_EPREUVE on EPREUVE(cdPanier);
CREATE INDEX fk_cdSite_EPREUVE on EPREUVE(cdSite);

CREATE INDEX fk_cdPays_ATHLETE on ATHLETE(cdPays);
CREATE INDEX fk_cdNation_ATHLETE on ATHLETE(cdNation);

CREATE INDEX fk_numAth_PARTICIPATIONJO on PARTICIPATIONJO(numAth);
CREATE INDEX fk_cdSite_PARTICIPATIONJO on PARTICIPATIONJO(cdSite);
CREATE INDEX fk_numEpr_PARTICIPATIONJO on PARTICIPATIONJO(numEpr);

CREATE INDEX idx_nomSite_SITE on SITE(nomSite);
CREATE INDEX idx_nom_prenom_ATHLETE on ATHLETE(nomAth, pnomAth);
CREATE INDEX idx_nomEpreuve_Epreuve on EPREUVE(nomEpr);


