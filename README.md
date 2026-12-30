# Big Digits Run

Data field Connect IQ pour **Garmin Forerunner 955 / 955 Solar** (écran rond 260×260 MIP), dans le langage visuel 7 segments de **Big Digits**.

## Écran

- **Haut** : chrono (gauche) et distance (droite).
- **Centre** : allure lissée sur 5 s en grands chiffres 7 segments (`/km` ou `/mi` selon la montre).
- **Bas** : fréquence cardiaque (gauche) et cadence (droite).

Aucune permission, aucun réseau, aucun service en arrière-plan, aucune animation. Les unités suivent les réglages de la montre (`paceUnits`, `distanceUnits`).

## Compilation

Prérequis : SDK Connect IQ (9.3.0 testé), device `fr955`, clé de développeur `developer_key.der` à la racine (non versionnée).

```bash
./build.sh
# -> bin/big-digits-run-fr955.prg
```

## Installation

Copier le `.prg` dans `GARMIN/Apps/` de la montre (ou via Connect IQ Store pour une version publiée), débrancher/rebrancher, puis :

`Activités et applications → Course à pied → Réglages de course → Écrans de données → Ajouter un écran → 1 champ → Connect IQ → Big Digits Run`

## Tests

```bash
monkeyc -d fr955 -f monkey.jungle -y developer_key.der -o bin/tests.prg --unit-test
monkeydo bin/tests.prg fr955 -t
```

4 tests unitaires couvrent le formatage d'allure, le calcul d'allure depuis la vitesse, le chrono/la distance et le lissage 5 s.

## Licence

MIT.
