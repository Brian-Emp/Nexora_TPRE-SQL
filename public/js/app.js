function formatPrix(montant) {
    return montant.toLocaleString('fr-FR', { style: 'currency', currency: 'EUR' });
}

//recalcul en direct des totals
function recalculerPanier() {
    let total = 0;

    document.querySelectorAll('.ligne-panier').forEach(function (ligne) {
        const prix = parseFloat(ligne.dataset.prix);
        const quantite = Math.max(0, parseInt(ligne.querySelector('input[name="quantite"]').value) || 0);
        const sousTotal = prix * quantite;

        ligne.querySelector('.sous-total').textContent = formatPrix(sousTotal);
        total += sousTotal;
    });

    const champTotal = document.getElementById('total-panier');
    if (champTotal) {
        champTotal.textContent = formatPrix(total);
    }
}

document.querySelectorAll('.ligne-panier input[name="quantite"]').forEach(function (champ) {
    champ.addEventListener('input', recalculerPanier);
});

// confirmation avant une action 
document.querySelectorAll('form[data-confirmer]').forEach(function (formulaire) {
    formulaire.addEventListener('submit', function (evenement) {
        if (!confirm(formulaire.dataset.confirmer)) {
            evenement.preventDefault();
        }
    });
});
