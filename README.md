# qgis-pag-plugin
Plugin QGIS pour la gestion des PAG du Ministère des Affaires intérieures du Grand-Duché de Luxembourg

## Installation

Version 2.0.0, pour **QGIS 4.4 ou plus récent**.

1. Construire le zip d'installation (voir [Compilation](#compilation)).
2. Dans QGIS : *Extensions > Installer/Gérer les extensions > Installer depuis un ZIP*, choisir le zip construit, puis *Installer l'extension*.
3. Dans l'onglet *Installées*, vérifier que les extensions **Geometry Checker** et **Topology Checker**, fournies avec QGIS, sont activées : le plugin en a besoin.

## Compilation

Le script `package.bat` construit le zip d'installation à partir des fichiers du
dossier tels qu'ils sont sur le disque.
Le numéro de version est celui de `metadata.txt`. Depuis la racine du dossier,
par double-clic ou en ligne de commande :

```
.\package.bat
```

Le zip est créé dans `dist\PagLuxembourg-<version>.zip` (le dossier `dist` est ignoré par Git) ; un zip existant de la même version est remplacé. Il contient un seul dossier `PagLuxembourg/`, sans les fichiers de développement.

Le zip proposé par GitHub (*Code > Download ZIP*) ne s'installe pas tel quel dans QGIS : l'extraire, puis lancer `package.bat` dans le dossier extrait.

Pour construire le fichier de traduction, exécuter d'abord quiva construire le ficher .ts à artir des variablse de traduction du fichier ./i18n/update.bat
puis exécuter au préalable ./i18n/release.bat pour générer le fichier de langue .qm


### Contraintes

Le script ne fonctionne que sous Windows 10 ou 11 : il utilise `robocopy.exe` et `tar.exe`, fournis avec le système.

### Nouvelle version

1. Mettre à jour `version=` dans `metadata.txt`.
2. Lancer `package.bat`.
3. Tester le zip dans un profil QGIS de test : le plugin doit se charger et
   afficher la bonne version.

### Réglages

Les réglages se trouvent en tête de `package.bat`, dans la partie `REGLAGES` :

| Variable | Rôle |
|---|---|
| `NOM_PLUGIN` | Dossier racine du zip, et début du nom du zip (sans point : Python ne pourrait pas l'importer). |
| `SORTIE` | Dossier où est créé le zip, exclu automatiquement de la copie. |
| `DOSSIERS_EXCLUS` | Dossiers (et leur contenu) exclus du zip, un par ligne. |
| `FICHIERS_EXCLUS` | Fichiers exclus du zip, un par ligne. |

Tout fichier non exclu part dans le zip. Pour exclure un nouveau fichier de
développement, copier une ligne existante et changer le nom. Un nom seul
(ex. `__pycache__`, `*.pyc`) est exclu à tous les niveaux du plugin ; un chemin
`"%SOURCE%\..."` (ex. `"%SOURCE%\help\source"`) ne vise que cet élément.

Après un changement de `SORTIE`, supprimer l'ancien dossier de sortie et
mettre à jour `.gitignore`.

### Fonctionnement

1. `package.bat` lit la version dans `metadata.txt`.
2. Il copie le dossier dans un dossier temporaire
   (`%TEMP%\pag_package_NNNN\PagLuxembourg`), sans les fichiers exclus.
3. Il zippe cette copie, place le zip dans le dossier de sortie (`dist\` par
   défaut), puis supprime le dossier temporaire.

Si le message `impossible d'ecrire ...` s'affiche, fermer le zip de `dist\` ouvert dans un autre programme, puis relancer : l'ancien zip reste intact.

## Documentation

[Aide utilisateur du plugin PAG Luxembourg](https://rawcdn.githack.com/Geoportail-Luxembourg/qgis-pag-plugin/d8acd21551f2b6f0a3e4f8c203c2cffca0c3dd3a/help/user/index.html)
