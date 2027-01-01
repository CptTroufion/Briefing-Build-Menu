# Briefing Enhanced

**Briefing Enhanced** extends the PAYDAY 2 mission briefing with a central `BUILD` menu. Configure skills, perk decks, outfits, gloves and weapons without leaving the lobby, then modify owned weapons through a briefing-safe 2D interface.

Version: **1.10.2**  
Author: **CptTroufion**  
Required: **PAYDAY 2 + SuperBLT**

- [English](#english)
- [Français](#français)
- [Developer documentation](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md)

---

# English

## Features

- Open the vanilla skill tree and perk deck screens from `BUILD`.
- Open the vanilla player-style and glove grids from `BUILD`.
- Right-click the briefing primary or secondary slot to open its inventory or modify it.
- Right-click the briefing armor slot to open Gloves, Outfit or Armor.
- Equip, buy and sell weapons through the vanilla BlackMarket actions.
- Right-click an owned weapon in the briefing BlackMarket to sell or modify that exact slot.
- Browse weapon-part categories and pages in a dedicated 2D screen.
- Inspect part availability, ownership, price, description and achievement locks.
- Install, replace or remove parts through vanilla confirmations and transactions.
- Compare vanilla `TOTAL / BASE / MOD / SKILL` weapon statistics.
- Use optional integrations with Drag and Drop Inventory, More Weapon Stats and PD2Builder loader.
- Keep briefing chat accessible while custom screens are open, and temporarily hide EHI's overlapping XP panel before restoring it on close.

## Why a 2D weapon modification screen?

The vanilla workshop requires the BlackMarket 3D scene. That scene is not guaranteed in the mission briefing and may crash when workshop or inventory mods expect `managers.menu_scene`.

Briefing Enhanced therefore reuses vanilla weapon data, compatibility rules, prices, confirmations and transactions without opening the 3D preview.

## Installation

1. Install [SuperBLT](https://superblt.znix.xyz/).
2. Copy the mod folder into `PAYDAY 2/mods/`.
3. Ensure `mod.txt` is directly inside that folder.
4. Start or restart PAYDAY 2.

SuperBLT displays the installed mod as **Briefing Enhanced**.

SuperBLT checks the GitHub update metadata from the main menu and downloads the archive associated with the published tag. Update installation remains user-confirmed; restart PAYDAY 2 after installation.

## Usage

### BUILD

Open the mission briefing and select `BUILD`. The menu provides:

- `SKILL TREE`;
- perk deck selection;
- player styles;
- gloves;
- `WEAPON MODIFICATIONS`;
- `IMPORT BUILD` and `EXPORT BUILD` when PD2Builder loader is available.

### Loadout context menus

- Right-click the primary or secondary weapon: `OPEN INVENTORY`, `MODIFY WEAPON`, `CANCEL`.
- Right-click the armor slot: `GLOVES`, `OUTFIT`, `ARMOR`, `CANCEL`.

In the briefing weapon inventory, the vanilla context menu retains weapon sale and routes weapon modification to the safe 2D component. The last usable weapon in a category cannot be sold.

### Weapon modifications

1. Open `BUILD` → `WEAPON MODIFICATIONS`, or right-click a specific owned weapon.
2. Select a part category and page.
3. Select a part to inspect its state, price, description and stat preview.
4. Confirm `INSTALL` or `REMOVE`.

`BUILD` targets the equipped weapon. The BlackMarket context action targets the exact selected inventory slot. Achievement and milestone locks are checked before confirmation and again before the transaction.

## Optional integrations

Optional mods are detected at runtime and are not bundled.

| Integration | When available | Fallback |
|---|---|---|
| Drag and Drop Inventory | Enables weapon move and swap behavior in briefing grids | Vanilla equip, purchase and sale |
| More Weapon Stats | Adds its extended statistic rows | Vanilla weapon statistics |
| PD2Builder loader | Adds build import and export entries | Entries are hidden |
| Market Favorites | Its hooks decorate the reused weapon, outfit and glove grids automatically | Unmodified vanilla grids |

## Limitations

- No 3D weapon preview.
- No weapon skin, custom-color or skin-editor management.
- PD2Builder controls its own import scope and does not replace weapons.
- Compatibility with mods that override the same PAYDAY 2 menu classes can depend on their load order and chaining behavior.

## Development

The code follows one feature per folder. Runtime hooks are kept separate from controllers, game rules, rendering and optional-mod adapters.

See [the technical documentation](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md) for architecture, trigger maps, runtime flows, compatibility rules, extension tutorials and the minimum in-game test matrix.

## Patch notes

### v1.10.2

- Migrated automatic updates to the native SuperBLT updater.
- Updates now resolve through GitHub metadata and download the archive for the matching release tag.
- Removed the obsolete updater manifest and optional updater dependency.

### v1.10.0

#### Added

- Weapon purchase and sale from briefing BlackMarket grids.
- Optional Drag and Drop Inventory integration for moving and swapping weapons.
- Right-click menus for primary and secondary briefing weapon slots.
- Right-click armor menu with Gloves, Outfit and Armor routes.
- Safe modification of the exact weapon selected in the briefing BlackMarket.
- Paginated weapon-part categories.
- Contextual part descriptions resolved through vanilla weapon-factory data.
- Achievement and milestone lock validation before weapon-part transactions.
- Large right-side vanilla weapon statistics with optional More Weapon Stats rows.
- Optional PD2Builder import and export.
- Automatic compatibility with Market Favorites on reused vanilla grids.

#### Improved

- Weapon-part images now preserve their aspect ratio.
- Weapon modification status, price, ownership and stat comparisons.
- Outfit and glove selection through guarded vanilla loadout nodes.
- Custom screens now hide EHI's overlapping XP panel and restore its previous visibility on close, while briefing chat remains accessible.
- Weapon modification no longer enters the vanilla BlackMarket 3D workshop, preventing briefing crashes and reducing conflicts with inventory/workshop mods.

#### Fixed

- Missing weapon-part descriptions no longer display `ERROR: <localization_id>`.
- Locked achievement parts can no longer be installed through the custom screen.
- Closing or failing to open a custom screen no longer leaves BUILD or outfit updates blocked.
- Unsafe briefing preview and customization actions are removed from reused grids.

### v1.8.1

- Added outfit selection.
- Added menu selection.

### v1.7.1

- Removed legacy files.

### v1.7.0

- Refactored the codebase.

---

# Français

## Description

**Briefing Enhanced** enrichit le briefing de mission avec un menu central `BUILD`. Il permet de gérer les compétences, le perk deck, les tenues, les gants et les armes sans quitter le lobby, puis de modifier les armes possédées dans une interface 2D sûre.

## Fonctionnalités

- Ouverture des écrans vanilla de compétences et de perk decks.
- Sélection vanilla des tenues et des gants.
- Menus contextuels sur les armes et l'armure du briefing.
- Équipement, achat et vente d'armes avec les actions BlackMarket vanilla.
- Modification de l'arme équipée ou du slot d'inventaire précisément sélectionné.
- Catégories et pages de pièces, descriptions, prix, quantités et verrous.
- Installation, remplacement et retrait avec les confirmations et transactions vanilla.
- Statistiques `TOTAL / BASE / MOD / SKILL`.
- Intégrations optionnelles avec Drag and Drop Inventory, More Weapon Stats et PD2Builder loader.
- Mise à jour intégrée avec l’updater natif SuperBLT.
- Compatibilité avec le chat du briefing, EHI et les grilles décorées par Market Favorites.

## Pourquoi une interface 2D ?

L'atelier vanilla dépend de la scène 3D BlackMarket, qui n'est pas garantie dans le briefing et peut provoquer un crash lorsque `managers.menu_scene` est absent.

Le mod réutilise donc les données, règles de compatibilité, prix, confirmations et transactions vanilla sans ouvrir cette scène.

## Installation

1. Installer [SuperBLT](https://superblt.znix.xyz/).
2. Copier le dossier du mod dans `PAYDAY 2/mods/`.
3. Vérifier que `mod.txt` se trouve directement dans ce dossier.
4. Démarrer ou redémarrer PAYDAY 2.

SuperBLT affiche le mod sous le nom **Briefing Enhanced**.

SuperBLT consulte les métadonnées GitHub depuis le menu principal et télécharge l’archive associée au tag publié. L’installation reste confirmée par l’utilisateur ; redémarrer PAYDAY 2 après celle-ci.

## Utilisation

- Ouvrir `BUILD` pour accéder aux compétences, perk decks, tenues, gants, modifications d'armes et, si disponible, PD2Builder.
- Faire un clic droit sur l'arme principale ou secondaire du briefing pour ouvrir son inventaire ou la modifier.
- Faire un clic droit sur l'armure pour ouvrir Gants, Tenue ou Armure.
- Dans l'inventaire d'armes du briefing, employer les actions vanilla pour équiper, acheter ou vendre, et l'action de modification pour ouvrir le composant 2D.

L'entrée `BUILD` cible l'arme équipée. Le menu BlackMarket cible le slot possédé sélectionné. Les verrous de succès et de milestone sont revérifiés avant toute transaction.

## Intégrations optionnelles

| Intégration | Si disponible | Repli |
|---|---|---|
| Drag and Drop Inventory | Déplacement et permutation des armes | Équipement, achat et vente vanilla |
| More Weapon Stats | Lignes de statistiques étendues | Statistiques vanilla |
| PD2Builder loader | Import et export de build | Entrées masquées |
| Market Favorites | Décoration automatique des grilles vanilla réutilisées | Grilles vanilla inchangées |

## Limites

- Aucune prévisualisation 3D des armes.
- Aucun traitement des skins, couleurs personnalisées ou de l'éditeur de skins.
- PD2Builder contrôle son propre périmètre d'import et ne remplace pas les armes.
- Les mods qui remplacent les mêmes classes de menu peuvent rester sensibles à l'ordre de chargement.

## Développement

Le code suit le principe « une fonctionnalité, un dossier ». Consulter [la documentation technique](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md) pour l'architecture, les déclencheurs, les flux runtime, la compatibilité, les tutoriels d'évolution et la matrice minimale de tests en jeu.

## Notes de version

La liste détaillée de la version **1.10.2** se trouve dans la section anglaise [Patch notes](#patch-notes). Les entrées historiques y sont également conservées.

## Credits

Créé par **CptTroufion**.

## Fix invalid weapon workshop colors

Use the vanilla friend_color with a text fallback. No setting, dependency or transaction change. Palette checks use the real vanilla key.

## Add briefing mask selection

BUILD now opens paginated owned masks in equip-only mode. Purchases, sales and 3D previews remain in the regular BlackMarket. No optional dependency or new setting.

## Add briefing outfit variation selection

Use Customize on a briefing outfit to equip its unlocked variants and colors. Routing is limited to this mod; 3D previews stay disabled. Native registered variations need no new dependency.

## Add briefing background setting

Mod Options > Briefing Enhanced > Use Briefing Background controls Skills and Perk Decks. Enabled by default; stored in SavePath/briefing_enhanced.json. Previous visibility is restored when leaving. Requires SuperBLT only.

## Add briefing bot equipment customization

Open BOTS next to SOUNDTRACK, or BUILD > BOTS if the tab cannot fit. Edit three local crew slots: masks, primary weapons, unlocked abilities/boosts, outfits and gloves. Native unlock restrictions and perk transfers remain enforced; clients edit their own future crew setup, not the current host crew. Mouse and controller supported; no new setting or dependency.

## Add host-controlled bot character selection

The host can choose each bot character or Automatic in BOTS. Choices last for the lobby and synchronize to compatible clients. Existing gear is preserved; unmodded peers can still join. Native spawn hooks are installed with the feature; no new setting.

## Add bot perk purchases from briefing

Locked Crew Abilities and Crew Boosts can be purchased with Continental Coins through the native price confirmation. Equip separately after purchase; existing assignment transfers are preserved. No new economy or persistence layer.

## Add host bot bonus summary

A read-only summary above YOUR BOT CONFIGURATION shows host bot abilities and boosts. Existing native synchronized bots need no host mod; the initial-briefing fallback requires a compatible host. Empty and unavailable states are distinct; transitions clear stale data. No new setting, save or dependency.

## Apply briefing background setting to inventory menus

Use Briefing Background also covers weapon inventories, outfits, gloves, masks and crew perk pickers. Leaving a screen restores the panels owned by that transition. The existing setting is reused, without changing unrelated menus or adding dependencies.

## Support MultipleWeaponModRows in briefing workshop

When MultipleWeaponModRows is enabled and initialized, the workshop reads its rows, columns and item height. Invalid or unavailable options fall back to seven columns and one row. Rendering and navigation share the same effective layout; dense grids fit the available area. No 3D workshop or third-party settings write.

## Improve briefing weapon workshop navigation

BACK returns through the normal briefing navigation; Escape remains available. With the background hidden, larger pagination, cash/coins/level and repositioned chat share a reserved footer. HUD hover colors match, hidden chat stays hidden, and native close releases session guards. Existing transactions and optional integrations are preserved.
