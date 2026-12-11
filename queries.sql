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
