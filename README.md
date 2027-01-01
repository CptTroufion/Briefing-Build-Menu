# Briefing Enhanced

**Briefing Enhanced** extends the PAYDAY 2 mission briefing with a central `BUILD` menu. Configure skills, perk decks, outfits and their variants, gloves, masks and weapons without leaving the lobby, then modify owned weapons through a briefing-safe 2D interface.

Version: **1.12.0**
Author: **CptTroufion**  
Required: **PAYDAY 2 + SuperBLT**

- [English](#english)
- [Français](#français)
- [Developer documentation](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md)

---

# English

## Features

- Customize the three AI crew slots directly from the mission briefing.

- Open the vanilla skill tree and perk deck screens from `BUILD`.
- Open the vanilla player-style, glove and mask grids from `BUILD`.
- Browse and equip vanilla or Tailor Expansion outfit variations and colors.
- Use `Mod Options → Briefing Enhanced → Use Briefing Background` to keep the briefing visible behind Skills, Perk Decks, primary and secondary weapons, outfits, gloves, masks, Crew Boosts and Crew Abilities. Turn it off to hide the briefing behind those menus; the briefing returns when you leave them.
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

### Bots

The heading **YOUR BOT CONFIGURATION** separates the host's active bonuses from your editable bot table. It is shown inside BOTS, directly below the host summary and above the column headers.

Open `BOTS` next to `SOUNDTRACK`. Each row shows the bot's character, mask, primary weapon, Crew Ability, Crew Boost, outfit and gloves. Click a cell or confirm it with the controller to open its picker. Only the host can choose a character or Automatic; the choice lasts for the lobby, preserves the bot's gear, and is shown to compatible clients.

Mask, Primary, Outfit and Gloves use the briefing's BlackMarket grid in equip-only mode. An unavailable Ability or Boost can be unlocked for Continental Coins using the game's purchase confirmation, then equipped separately. A perk assigned to another bot shows where it will be moved from. If the tab cannot fit, `BUILD` → `BOTS`, immediately below `WEAPON MODIFICATIONS`, opens the same pickers.

The editor uses your local game crew setup. If you aren't the host, the BOTS tab and its BUILD fallback explain that your gear changes are saved locally and do not apply to the current heist, which uses the host's crew setup. Bot character selection remains host-only.

A small read-only summary at the top left inside BOTS shows bot Crew Abilities and Crew Boosts separately from your editable local setup. When the game has synchronized the actual bots, their native loadouts take priority: the host does not need Briefing Enhanced. Human characters, removed bots and dead bots do not contribute to that snapshot. Before bots exist, compatible clients request the host's planned setup every two seconds. If neither source is available, or a bot's loadout is still loading, the summary remains unavailable rather than claiming there are no bonuses. A confirmed empty state is separate. Native data is re-read as bots change, and mission/session transitions clear previous data. The summary adds no setting or dependency beyond SuperBLT and does not change equipment or saves. Native availability before Ready during a drop-in still needs in-game validation.

### BUILD

Open the mission briefing and select `BUILD`. The menu provides:

- `SKILL TREE`;
- perk deck selection;
- player styles;
- gloves;
- masks;
- `WEAPON MODIFICATIONS`;
- `IMPORT BUILD` and `EXPORT BUILD` when PD2Builder loader is available.

### Loadout context menus

- Right-click the primary or secondary weapon: `OPEN INVENTORY`, `MODIFY WEAPON`, `CANCEL`.
- Right-click the armor slot: `GLOVES`, `OUTFIT`, `ARMOR`, `CANCEL`.

In the briefing weapon inventory, the vanilla context menu retains weapon sale and routes weapon modification to the safe 2D component. The last usable weapon in a category cannot be sold.

### Weapon modifications

The bottom-right **BACK [ESC]** button returns through the normal briefing navigation (the controller shows its own Back prompt). With **Use Briefing Background** off, PREVIOUS/NEXT use the same large style, the page counter stays at the bottom left, and a separate vanilla-style cash/Continental Coin/level row appears below. The chat is temporarily moved above this footer. With the background on, pagination stays compact.

If **MultipleWeaponModRows** is installed, enabled and initialized, this 2D workshop reads its row, column and item-height options on opening. Without it, the default is seven columns and one row. Dense grids adapt their cell height to the available space without changing the other mod's settings; the selected part's details stay available above the grid. No 3D workshop is opened.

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
| Tailor Expansion | Its registered player styles and suit variations appear through the vanilla population methods | Vanilla styles and variations |

## Limitations

- No 3D weapon preview.
- No 3D character preview in the briefing outfit, glove or mask grids.
- Masks are equip-only; mask purchase, sale and customization remain in the regular BlackMarket.
- No weapon skin, custom-color or skin-editor management.
- PD2Builder controls its own import scope and does not replace weapons.
- Compatibility with mods that override the same PAYDAY 2 menu classes can depend on their load order and chaining behavior.


## Development

The code follows one feature per folder. Runtime hooks are kept separate from controllers, game rules, rendering and optional-mod adapters.

See [the technical documentation](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md) for architecture, trigger maps, runtime flows, compatibility rules, extension tutorials and the minimum in-game test matrix.

## Patch notes

Release version: **v1.12.0**. Previous version: **v1.10.3**.

See [the changelog](CHANGELOG.md#english) for the v1.12.0 user-facing changes.

---

# Français

## Description

**Briefing Enhanced** enrichit le briefing de mission avec un menu central `BUILD`. Il permet de gérer les compétences, le perk deck, les tenues et leurs variantes, les gants, les masques et les armes sans quitter le lobby, puis de modifier les armes possédées dans une interface 2D sûre.

## Fonctionnalités

- Personnalisation des trois emplacements de bots directement depuis le briefing.

- Ouverture des écrans vanilla de compétences et de perk decks.
- Sélection vanilla des tenues, de leurs variantes/couleurs, des gants et des masques.
- Compatibilité pilotée par les données avec les variantes ajoutées par Tailor Expansion.
- Dans `Mod Options → Briefing Enhanced`, décochez `Use Briefing Background` pour masquer le briefing derrière les compétences, les perk decks, les armes primaires et secondaires, les tenues, les gants, les masques, les Crew Boosts et les Crew Abilities. Le briefing réapparaît à la sortie de ces menus.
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

Dans l'atelier de modification d'arme, **BACK [ESC]** apparaît en bas à droite (invite Retour adaptée à la manette). Avec **Use Briefing Background** désactivé, PREVIOUS/NEXT reprennent son grand format et la ligne vanilla argent liquide/pièces continentales/niveau se place dessous à gauche ; le chat est temporairement remonté. Avec le fond activé, la pagination reste compacte. Le fond et les éléments déplacés ou masqués sont restaurés à la sortie.

**MultipleWeaponModRows** est optionnel : s'il est activé et initialisé, ses lignes, colonnes et hauteur des cases sont lues à l'ouverture. Sinon, la grille reste en 7 × 1. La hauteur effective est adaptée à l'espace disponible sans changer ses options ; les grilles denses privilégient les libellés, et les détails de la sélection restent au-dessus. Aucun atelier 3D ni nouvelle sauvegarde. Contrôles hors jeu réalisés ; rendu et comportement avec les HUD à confirmer en jeu.

- Ouvrir `BOTS` à côté de `SOUNDTRACK`. Les trois lignes affichent, dans l'ordre, le masque, l'arme primaire, la Crew Ability, le Crew Boost, la tenue et les gants. Cliquer sur une case ou l'activer à la manette pour ouvrir son sélecteur.
- Les masques, armes, tenues et gants s'ouvrent dans la grille BlackMarket du briefing, en mode équipement uniquement. Les capacités et boosts ouvrent deux sélecteurs distincts avec les icônes du jeu, les verrous et les affectations existantes. Si l'onglet ne tient pas dans la barre, `BUILD` → `BOTS`, juste sous `WEAPON MODIFICATIONS`, ouvre les mêmes sélecteurs.
- Si vous n’êtes pas l’hôte, BOTS et son accès via BUILD précisent que vos changements d’équipement sont sauvegardés localement mais ne s’appliquent pas à la partie en cours. Seul l’hôte peut choisir les personnages des bots.
- En haut à gauche de BOTS, le récapitulatif utilise en priorité les capacités et boosts natifs des bots déjà synchronisés : l'hôte n'a alors pas besoin de Briefing Enhanced. Les humains, bots supprimés et bots morts sont exclus. Avant l'apparition des bots, l'échange existant avec un hôte compatible reste disponible toutes les deux secondes. Sans source ou lorsqu'un loadout attend sa synchronisation, l'état reste « indisponible », distinct d'une absence confirmée de bonus. Les unités sont relues quand elles changent, et les anciennes données oubliées au changement de mission/session. Aucun nouveau réglage, dépendance ou changement de sauvegarde. Le moment exact de disponibilité avant Ready lors d'une arrivée en cours de mission reste à vérifier en jeu.
- Le récapitulatif est encadré d'un trait fin ; quatre séparateurs droits délimitent les en-têtes et les trois lignes de bots. Tous utilisent la couleur du contour de sélection, sans aplat de fond ni nouveau réglage, pour une présentation sobre.

- Ouvrir `BUILD` pour accéder aux compétences, perk decks, tenues, variantes de tenue, gants, masques, modifications d'armes et, si disponible, PD2Builder.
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
| Tailor Expansion | Affichage de ses tenues et variantes enregistrées dans les données vanilla | Tenues et variantes vanilla |

## Limites

- Aucune prévisualisation 3D des armes.
- Aucune prévisualisation 3D du personnage dans les grilles de tenues, gants ou masques du briefing.
- Les masques peuvent uniquement être équipés ; leur achat, vente et personnalisation restent dans le BlackMarket normal.
- Aucun traitement des skins, couleurs personnalisées ou de l'éditeur de skins.
- PD2Builder contrôle son propre périmètre d'import et ne remplace pas les armes.
- Les mods qui remplacent les mêmes classes de menu peuvent rester sensibles à l'ordre de chargement.


## Développement

Le code suit le principe « une fonctionnalité, un dossier ». Consulter [la documentation technique](TECHNICAL_DOCUMENTATION_Briefing_Build_Menu.md) pour l'architecture, les déclencheurs, les flux runtime, la compatibilité, les tutoriels d'évolution et la matrice minimale de tests en jeu.

## Notes de version

Version de cette distribution : **v1.12.0**. Version précédente : **v1.10.3**.

Voir le [changelog en français](CHANGELOG.md#français) pour les changements utilisateur de la v1.12.0.

## Credits

Créé par **CptTroufion**.
