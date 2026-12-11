INSERT INTO visiteur (nom, prenom, societe) VALUES
('Martin', 'Claire', 'Datalyse'),
('Bernard', 'Hugo', 'Logistix'),
('Dubois', 'Sofia', 'Cabinet Rhône'),
('Lefèvre', 'Yanis', 'TechVision'),
('Moreau', 'Inès', 'Recrut+');

INSERT INTO visite (visiteur_id, employe_id, date_visite, motif) VALUES
(1, 3, '2026-05-06', 'reunion'),
(1, 3, '2026-05-20', 'reunion'),
(2, 7, '2026-05-12', 'livraison'),
(2, 7, '2026-06-02', 'livraison'),
(3, 1, '2026-05-14', 'reunion'),
(4, 12, '2026-05-27', 'autre'),
(5, 20, '2026-06-03', 'entretien'),
(5, 20, '2026-06-10', 'entretien'),
(3, 5, '2026-06-17', 'reunion'),
(4, 15, '2026-06-24', 'reunion');