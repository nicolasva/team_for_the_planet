# language: fr

Fonctionnalité: Gestion des achats de parts sociales
  En tant que système
  Je veux gérer les achats de parts sociales
  Afin de suivre les investissements des actionnaires

  Contexte:
    Etant donné un actionnaire existant

  Scénario: Créer un achat de parts valide
    Quand un achat de 10 parts est effectué le "2024-06-15"
    Alors l'achat doit être valide
    Et l'achat doit être en attente par défaut

  Scénario: Un achat sans quantité est invalide
    Quand un achat sans quantité est effectué
    Alors l'achat ne doit pas être valide
    Et il doit y avoir une erreur sur le champ "quantity"

  Scénario: Un achat avec une quantité négative est invalide
    Quand un achat de -5 parts est effectué
    Alors l'achat ne doit pas être valide

  Scénario: Un achat avec une quantité de 0 est invalide
    Quand un achat de 0 parts est effectué
    Alors l'achat ne doit pas être valide

  Scénario: Un achat sans date est invalide
    Quand un achat de 10 parts est effectué sans date
    Alors l'achat ne doit pas être valide
    Et il doit y avoir une erreur sur le champ "purchased_at"

  Scénario: Confirmer un achat après augmentation de capital
    Etant donné un achat de 10 parts en attente
    Quand l'achat est confirmé
    Alors l'achat doit avoir le statut confirmé

  Scénario: Filtrer les achats par année (badges millésimes)
    Etant donné un achat effectué en 2023
    Et un achat effectué en 2024
    Et un achat effectué en 2025
    Quand je filtre les achats de l'année 2024
    Alors je dois obtenir uniquement l'achat de 2024
