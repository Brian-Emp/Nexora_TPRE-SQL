<?php
function lirePanier(): array
{
    $panier = $_SESSION['panier'] ?? [];
    $resultat = ['lignes' => [], 'total' => 0.0, 'ajuste' => false];

    if (empty($panier)) {
        return $resultat;
    }

    $ids = array_keys($panier);
    $marqueurs = implode(', ', array_fill(0, count($ids), '?'));

    $requete = Database::get()->prepare(
        "SELECT id_produit, nom, marque, prix, stock
           FROM produits
          WHERE actif = 1 AND id_produit IN ($marqueurs)
          ORDER BY nom"
    );
    $requete->execute($ids);

    $panierPropre = [];
    foreach ($requete->fetchAll() as $produit) {
        $id = (int) $produit['id_produit'];
        $quantite = min($panier[$id], (int) $produit['stock']);

        if ($quantite < 1) {
            continue;
        }

        $produit['quantite'] = $quantite;
        $produit['sous_total'] = $quantite * (float) $produit['prix'];

        $panierPropre[$id] = $quantite;
        $resultat['lignes'][] = $produit;
        $resultat['total'] += $produit['sous_total'];
    }

    // Si quelque chose a changé (produit retiré ou quantité baissée), on le signale
    $resultat['ajuste'] = ($panierPropre != $panier);
    $_SESSION['panier'] = $panierPropre;

    return $resultat;
}