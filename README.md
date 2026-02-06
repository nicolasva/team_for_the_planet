# Team For The Planet - Gestion des Actionnaires

Application Ruby on Rails pour la gestion des actionnaires de Team For The Planet.

## Fonctionnalités

- Gestion des actionnaires (individus et entreprises)
- Suivi des achats de parts sociales (pending/confirmed)
- Système de badges financiers (fourmi, luciole, abeille)
- Système de badges millésimes (par année d'achat)
- Services et Query Objects pour une architecture propre

## Prérequis

- Ruby 3.2+
- Rails 8.0.4
- SQLite3
- Bundler

## Installation

### 1. Cloner le projet

```bash
git clone <repository-url>
cd team_for_the_planet
```

### 2. Installer les dépendances

```bash
bundle install
```

### 3. Configurer la base de données

```bash
# Créer et migrer la base de données
bin/rails db:create db:migrate

# (Optionnel) Charger les données de test
bin/rails db:seed
```

## Lancer l'application

```bash
bin/rails server
```

L'application sera accessible sur http://localhost:3000

## Exécuter les tests

### Tests RSpec (unitaires et services)

```bash
# Tous les tests RSpec
bundle exec rspec

# Avec formatage détaillé
bundle exec rspec --format documentation

# Tests spécifiques
bundle exec rspec spec/models/
bundle exec rspec spec/services/
bundle exec rspec spec/services/badge_service_spec.rb
```

### Tests Cucumber (BDD)

```bash
# Tous les tests Cucumber
bundle exec cucumber

# Avec formatage détaillé
bundle exec cucumber --format pretty

# Tests spécifiques
bundle exec cucumber features/services/
bundle exec cucumber features/services/badge_service.feature
```

### Tous les tests

```bash
bundle exec rspec && bundle exec cucumber
```

## Structure du projet

```
app/
├── controllers/          # Contrôleurs CRUD
│   ├── individuals_controller.rb
│   ├── companies_controller.rb
│   ├── shareholders_controller.rb
│   └── share_purchases_controller.rb
├── models/
│   ├── concerns/
│   │   └── badge_definition.rb    # Configuration des badges
│   ├── individual.rb
│   ├── company.rb
│   ├── shareholder.rb
│   ├── share_purchase.rb
│   └── shareholder_badge.rb
├── services/              # Logique métier
│   ├── individual_service.rb
│   ├── company_service.rb
│   ├── shareholder_service.rb
│   ├── share_purchase_service.rb
│   ├── badge_service.rb
│   └── registration_service.rb    # Création en masse
├── queries/               # Query Objects
│   ├── individual_query.rb
│   ├── company_query.rb
│   ├── shareholder_query.rb
│   ├── share_purchase_query.rb
│   └── badge_query.rb
└── views/                 # Vues CRUD

spec/
├── factories/             # FactoryBot factories
├── models/                # Tests modèles
└── services/              # Tests services

features/
├── services/              # Scénarios Cucumber
└── step_definitions/      # Définitions des étapes
```

## Modèle de données

```
Individual (1) ──── (0,1) Shareholder (1) ──── (n) SharePurchase
                              │
Company (1) ────── (0,1) ─────┘
                              │
                         (1) ─┴─ (n) ShareholderBadge
```

## Utilisation des Services

### RegistrationService - Création en masse

```ruby
params = {
  individuals: [
    {
      first_name: "Jean",
      last_name: "Dupont",
      share_purchases: [
        { quantity: 50, purchased_at: "2024-01-15", status: :confirmed }
      ]
    }
  ],
  companies: [
    {
      name: "Acme Corp",
      share_purchases: [
        { quantity: 100, purchased_at: "2024-02-10", status: :confirmed }
      ]
    }
  ]
}

result = RegistrationService.call(params)
result.success?           # => true
result.individuals.count  # => 1
result.companies.count    # => 1
```

### BadgeService - Attribution des badges

```ruby
# Attribution pour un actionnaire
shareholder = Shareholder.first
BadgeService.new(shareholder).assign_financial_badges
BadgeService.new(shareholder).assign_vintage_badge

# Attribution en masse (après augmentation de capital)
BadgeService.bulk_assign_financial_badges
BadgeService.assign_vintage_badges_to_all

# Vérifier les badges
shareholder.has_badge?(:financial, :abeille)  # => true/false
shareholder.financial_badges.pluck(:badge_key) # => ["fourmi", "luciole"]
```

## Badges

### Badges Financiers (cumulatifs)

| Badge | Seuil | Description |
|-------|-------|-------------|
| Fourmi | >= 1 part | Badge Fourmi - 1 action minimum |
| Luciole | >= 10 parts | Badge Luciole - 10 actions minimum |
| Abeille | >= 50 parts | Badge Abeille - 50 actions minimum |

### Badges Millésimes

Attribués automatiquement selon l'année du premier achat confirmé (ex: "2023", "2024").

### Ajouter un nouveau badge financier

Modifier `app/models/concerns/badge_definition.rb`:

```ruby
CATEGORIES = {
  financial: {
    fourmi:  { threshold: 1,  description: "...", position: 1 },
    luciole: { threshold: 10, description: "...", position: 2 },
    abeille: { threshold: 50, description: "...", position: 3 },
    papillon: { threshold: 100, description: "Badge Papillon - 100 actions", position: 4 }
  }
}
```

## Console Rails

```bash
bin/rails console
```

Exemples:

```ruby
# Créer un individu actionnaire
individual = IndividualService.new.create({ first_name: "Jean", last_name: "Dupont" }, as_shareholder: true)

# Ajouter un achat de parts
shareholder = individual.shareholder
SharePurchaseService.new.create(shareholder, { quantity: 50, purchased_at: Date.today, status: :confirmed })

# Attribuer les badges
BadgeService.new(shareholder).assign_all_badges

# Statistiques
BadgeService.new(shareholder).statistics
# => { total_badges: 4, financial_badges: ["fourmi", "luciole", "abeille"], vintage_badges: ["2024"], missing_financial: [] }
```

## Tests

| Type | Commande | Couverture |
|------|----------|------------|
| RSpec | `bundle exec rspec` | 144 tests |
| Cucumber | `bundle exec cucumber` | 58 scénarios |

## Licence

Projet privé - Team For The Planet
