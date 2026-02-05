# language: fr

Fonctionnalité: Gestion des actionnaires
  En tant que système
  Je veux gérer les actionnaires
  Afin de suivre leurs parts sociales

  Contexte:
    Etant donné un actionnaire individu "Pierre" "Bernard"

  Scénario: Afficher le nom d'un actionnaire individu
    Alors le nom affiché de l'actionnaire doit être "Pierre Bernard"

  Scénario: Afficher le nom d'un actionnaire entreprise
    Etant donné un actionnaire entreprise "EcoStart SAS"
    Alors le nom affiché de l'actionnaire entreprise doit être "EcoStart SAS"

  Scénario: Calculer le total des parts confirmées
    Etant donné que l'actionnaire a acheté 10 parts confirmées
    Et que l'actionnaire a acheté 20 parts confirmées
    Et que l'actionnaire a acheté 50 parts en attente
    Alors le total des parts confirmées doit être 30

  Scénario: Un actionnaire sans achats a 0 parts confirmées
    Alors le total des parts confirmées doit être 0

  Scénario: Supprimer un actionnaire supprime ses achats
    Etant donné que l'actionnaire a acheté 10 parts confirmées
    Quand l'actionnaire est supprimé
    Alors les achats de parts doivent être supprimés
