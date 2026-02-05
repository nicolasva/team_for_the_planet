# language: fr

Fonctionnalité: Gestion des entreprises
  En tant que système
  Je veux gérer les personnes morales
  Afin qu'elles puissent devenir actionnaires

  Scénario: Créer une entreprise valide
    Etant donné une entreprise avec le nom "Acme Corp"
    Alors l'entreprise doit être valide

  Scénario: Une entreprise sans nom est invalide
    Etant donné une entreprise sans nom
    Alors l'entreprise ne doit pas être valide
    Et il doit y avoir une erreur sur le champ "name"

  Scénario: Une entreprise peut devenir actionnaire
    Etant donné une entreprise "GreenTech SA" enregistrée
    Quand cette entreprise devient actionnaire
    Alors un actionnaire doit être créé pour cette entreprise
