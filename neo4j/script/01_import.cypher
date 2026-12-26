// Uniqueness constraints: each ID exists only once.
// They also create indexes, which make the MATCH/MERGE below fast.
CREATE CONSTRAINT equipe_id IF NOT EXISTS
FOR (e:Equipe) REQUIRE e.equipe_id IS UNIQUE;

CREATE CONSTRAINT joueur_id IF NOT EXISTS
FOR (j:Joueur) REQUIRE j.joueur_id IS UNIQUE;

CREATE CONSTRAINT partie_id IF NOT EXISTS
FOR (p:Partie) REQUIRE p.partie_id IS UNIQUE;

// Extra index: almost every mission filters on mode = 'Capture'
CREATE INDEX partie_mode IF NOT EXISTS
FOR (p:Partie) ON (p.mode);

// One node per line of equipes.csv
LOAD CSV WITH HEADERS FROM 'file:///equipes.csv' AS row
MERGE (e:Equipe {equipe_id: row.equipe_id})
SET e.nom = row.nom,
    e.region = row.region;

// Create each player, then link him to his permanent team
LOAD CSV WITH HEADERS FROM 'file:///joueurs.csv' AS row
MERGE (j:Joueur {joueur_id: row.joueur_id})
SET j.pseudo = row.pseudo,
    j.region = row.region,
    j.plateforme = row.plateforme,
    j.niveau = toInteger(row.niveau),
    j.date_inscription = date(row.date_inscription)
WITH j, row
MATCH (e:Equipe {equipe_id: row.equipe_id})
MERGE (j)-[:MEMBRE_DE]->(e);

LOAD CSV WITH HEADERS FROM 'file:///parties.csv' AS row
MERGE (p:Partie {partie_id: row.partie_id})
SET p.mode = row.mode,
    p.carte = row.carte,
    p.debut = datetime(row.debut),
    p.duree_min = toInteger(row.duree_min),
    p.vainqueur = row.vainqueur,
    p.region = row.region;

LOAD CSV WITH HEADERS FROM 'file:///parties.csv' AS row
MERGE (p:Partie {partie_id: row.partie_id})
SET p.mode = row.mode,
    p.carte = row.carte,
    p.debut = datetime(row.debut),
    p.duree_min = toInteger(row.duree_min),
    p.vainqueur = row.vainqueur,
    p.region = row.region;