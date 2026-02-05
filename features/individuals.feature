# language: fr

Fonctionnalité: Gestion des individus
  En tant que système
  Je veux gérer les personnes physiques
  Afin qu'elles puissent devenir actionnaires

  Scénario: Créer un individu valide
    Etant donné un individu avec le prénom "Jean" et le nom "Dupont"
    Alors l'individu doit être valide
    Et le nom complet doit être "Jean Dupont"

  Scénario: Un individu sans prénom est invalide
    Etant donné un individu sans prénom
    Alors l'individu ne doit pas être valide
    Et il doit y avoir une erreur sur le champ "first_name"

  Scénario: Un individu sans nom est invalide
    Etant donné un individu sans nom
    Alors l'individu ne doit pas être valide
    Et il doit y avoir une erreur sur le champ "last_name"

  Scénario: Un individu peut devenir actionnaire
    Etant donné un individu "Marie" "Martin" enregistré
    Quand cet individu devient actionnaire
    Alors un actionnaire doit être créé pour cet individu
