-- 1. Liste des employé·e·s avec le nom de leur service, triée par service puis par nom
-- Observation : 35 employé·e·s, réparti·e·s dans 7 services.
SELECT employe.prenom, employe.nom, service.nom
FROM employe
JOIN service ON employe.service_id = service.id
ORDER BY service.nom, employe.nom;

-- 2. Nombre d'employé·e·s par service
-- Observation : Conseil est le plus grand service (12), Direction le plus petit (2).
SELECT service.nom, COUNT(*)
FROM employe
JOIN service ON employe.service_id = service.id
GROUP BY service.nom;

-- 3. Chiffre d'affaires total de la machine à café, en euros
-- Observation : 904,60 € sur la période.
SELECT SUM(prix_centimes) / 100.0 AS total_euros
FROM transaction_cafe;

-- 4. Nombre de boissons par type : quelle est la plus populaire ?
-- Observation : l'espresso est la plus populaire (431), mais les chiffres sont très proches (396 à 431).
SELECT boisson, COUNT(*)
FROM transaction_cafe
GROUP BY boisson
ORDER BY COUNT(*) DESC;

-- 5. Montant dépensé en café par personne, du plus au moins dépensier
-- Observation : Marc Petit a dépensé 143,10 €, environ 5 fois plus que les autres (entre 14 et 28 €).
SELECT employe.nom, employe.prenom, SUM(transaction_cafe.prix_centimes) / 100.0 AS total_euros
FROM transaction_cafe
JOIN employe ON transaction_cafe.employe_id = employe.id
GROUP BY employe.id, employe.nom, employe.prenom
ORDER BY total_euros DESC;

--6. Les personnes qui tirent en moyenne plus de 4 cafés par jour de présence. Quelque chose te surprend ? Note-le en commentaire… puis va voir la question 7 avant de conclure.
-- Observation : seul Marc Petit dépasse 4 cafés/jour, avec environ 9 cafés par jour de présence. C'est très élevé pour une seule personne, et cohérent avec ses 143,10 € de dépenses (requête 5). Anomalie à vérifier en requête 7.
SELECT employe.nom, employe.prenom, COUNT(*) * 1.0 / COUNT(DISTINCT horodatage::date) AS moyenne 
FROM transaction_cafe
JOIN employe ON transaction_cafe.employe_id = employe.id
GROUP BY  employe.id, employe.nom, employe.prenom
HAVING COUNT(*) * 1.0 / COUNT(DISTINCT horodatage::date) > 4;

--7. Pour la personne repérée en 6 : à quelles heures tire-t-elle ses cafés ? Toutes les boissons sont-elles pour elle ? (Indice : personne ne boit 4 cappuccinos ET 3 chocolats ET 2 thés par jour. Hypothèse plausible : elle badge pour tout son open space. Une anomalie n'est pas une preuve.)
-- Observation : 325 boissons pour Marc Petit, toutes pendant les heures de bureau (environ 9h-17h). Les boissons sont très variées (thé, chocolat, espresso, allongé), parfois à quelques secondes d'intervalle (ex. 24/06 : un thé à 14:37:41 puis un allongé à 14:38:02). Hypothèse plausible : il badge pour son open space. Une anomalie n'est pas une preuve.
SELECT horodatage, boisson
FROM transaction_cafe
JOIN employe ON transaction_cafe.employe_id = employe.id
WHERE employe.nom = 'Petit' and employe.prenom = 'Marc'
ORDER BY horodatage;

--8. Tous les badgeages effectués après 21h, triés par date. Observe les sens : des sorties tardives, c'est normal. Et le reste ?
-- Observation : 26 badgeages après 21h. La plupart sont des sorties par la porte principale (normal). Mais Nadia Benali a 3 entrées tardives par la porte arrière : les 16, 17 et 18 juin vers 21h45. C'est anormal.
SELECT  employe.nom, employe.prenom, horodatage, sens, porte
FROM badgeage
JOIN employe ON badgeage.employe_id = employe.id
WHERE horodatage::time > '21:00'
ORDER BY horodatage;

--9. Isole les entrées après 21h. Qui ? Quelle porte ? Quelles dates ?
-- Observation : 3 entrées après 21h, toutes par Nadia Benali, par la porte arrière, les 16, 17 et 18 juin 2026 (vers 21h45).
SELECT  employe.nom, employe.prenom, horodatage, sens, porte
FROM badgeage
JOIN employe ON badgeage.employe_id = employe.id
WHERE horodatage::time > '21:00' and sens = 'entree'
ORDER BY horodatage;

--10. Cette personne était-elle censée être là ? Croise avec la table conge : liste les badgeages effectués par un·e employé·e pendant l'un de ses congés.
-- Observation : les 3 entrées tardives de Nadia Benali (16, 17 et 18 juin, porte arrière) ont eu lieu pendant son congé payé (CP du 15 au 26 juin 2026). Elle n'était donc pas censée être présente. Son badge a-t-il été utilisé par quelqu'un d'autre ?
SELECT  employe.nom, employe.prenom, badgeage.horodatage, badgeage.porte, conge.date_debut, conge.date_fin, conge.type
FROM badgeage
JOIN employe ON badgeage.employe_id = employe.id
JOIN conge ON conge.employe_id = badgeage.employe_id
WHERE badgeage.horodatage::date BETWEEN conge.date_debut and conge.date_fin
ORDER BY badgeage.horodatage;

--11. Le badge a aussi servi à la machine à café ces soirs-là. Prouve-le.
-- Observation : le badge de Nadia Benali a tiré 6 espressos (2 par soir) les 16, 17 et 18 juin entre 22h10 et 22h52, juste après les entrées tardives par la porte arrière, alors qu'elle était en congé.
SELECT employe.nom, employe.prenom, transaction_cafe.horodatage, transaction_cafe.boisson
FROM transaction_cafe
JOIN employe ON transaction_cafe.employe_id = employe.id
WHERE employe.nom = 'Benali' AND employe.prenom = 'Nadia'
AND transaction_cafe.horodatage::time > '21:00'
ORDER BY transaction_cafe.horodatage;

--12. La question à 1 million : qui était physiquement présent·e ces soirs-là ? Le badge de la porte peut s'emprunter… mais on vient en voiture avec son propre badge de parking. Croise les accès parking avec les horaires des badgeages suspects.
-- Observation : seul Julien Weber est entré au parking ces 3 soirs (vers 21h30) et en est ressorti vers 23h30. Ses entrées au parking précèdent d'environ 15 minutes les entrées avec le badge de Nadia Benali par la porte arrière. Il était donc physiquement présent. Hypothèse : il a utilisé le badge de Nadia. Une anomalie n'est pas une preuve.
SELECT employe.nom, employe.prenom, acces_parking.horodatage, acces_parking.sens
FROM acces_parking
JOIN employe ON acces_parking.employe_id = employe.id
WHERE acces_parking.horodatage::date IN ('2026-06-16', '2026-06-17', '2026-06-18')
AND acces_parking.horodatage::time > '21:00'
ORDER BY acces_parking.horodatage;

--13. Vérifie ton hypothèse : la personne suspectée a-t-elle badgé à une porte avec son propre badge ces soirs-là ? Que faisait-elle les jours en question (ses badgeages en journée) ?
-- Observation : avec son propre badge, Julien Weber a des journées normales (entrées et sorties par la porte principale) et ressort à 17h13, 19h59 et 19h17. Aucun badgeage de porte à son nom le soir, alors que sa voiture entre au parking vers 21h30. Les entrées du soir ont été faites avec le badge de Nadia Benali (en congé). Cela renforce l'hypothèse que Julien Weber a utilisé son badge, mais ce n'est pas une preuve.
SELECT employe.nom, employe.prenom, badgeage.horodatage, badgeage.sens, badgeage.porte
FROM badgeage
JOIN employe ON badgeage.employe_id = employe.id
WHERE employe.nom = 'Weber' AND employe.prenom = 'Julien'
AND badgeage.horodatage::date IN ('2026-06-16', '2026-06-17', '2026-06-18')
ORDER BY badgeage.horodatage;

-- Extension 1. Les visites avec le nom du visiteur et de l'employé qui reçoit
SELECT visite.date_visite, visite.motif, visiteur.nom AS visiteur_nom, visiteur.prenom AS visiteur_prenom, visiteur.societe, employe.nom AS employe_nom, employe.prenom AS employe_prenom
FROM visite
JOIN visiteur ON visite.visiteur_id = visiteur.id
JOIN employe ON visite.employe_id = employe.id
ORDER BY visite.date_visite;

-- Extension 2. Le nombre de visites reçues par employé
SELECT employe.nom, employe.prenom, COUNT(*) AS nb_visites
FROM visite
JOIN employe ON visite.employe_id = employe.id
GROUP BY employe.id, employe.nom, employe.prenom
ORDER BY nb_visites DESC;