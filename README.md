# qgis-pag-plugin
Plugin QGIS pour la gestion des PAG du Ministère des Affaires intérieures du Grand-Duché de Luxembourg

## Documentation

[Aide utilisateur du plugin PAG Luxembourg](https://rawcdn.githack.com/Geoportail-Luxembourg/qgis-pag-plugin/d8acd21551f2b6f0a3e4f8c203c2cffca0c3dd3a/help/user/index.html)


## Installation

Version 2.0.4, pour **QGIS 4.4 ou plus récent**.

1. Construire le zip d'installation (voir [Compilation](#compilation)).
2. Dans QGIS : *Extensions > Installer/Gérer les extensions > Installer depuis un ZIP*, choisir le zip construit, puis *Installer l'extension*.
3. Dans l'onglet *Installées*, vérifier que les extensions **Geometry Checker** et **Topology Checker**, fournies avec QGIS, sont activées : le plugin en a besoin.

## Compilation

Il est nécessaire de construire un fichier zip pour une installation via QGIS.

Le script `package.bat` construit le zip d'installation à partir des fichiers du dossier du plugin. Pour compiler, executer le fichier package.bat en ligne de commande ou via une exécution dans l'explorateur
Le numéro de version renseigné est celui de `metadata.txt`.

Ce script créé dans fichier zip portant le nom `dist\PagLuxembourg-<version>.zip`. Si un fichier porte déjà le même nom (même version), il est remplacé.


Pour construire le fichier de traduction (fichier .ts), exécuter le script `./i18n/update.bat` qui va générer les variables à traduire .ts à partir des différents fichiers python. Renseigner ensuite les traductions dans le fichier .ts.
Exécuter ensuite le script  `./i18n/release.bat` pour générer le fichier de langue .qm. C'est ce dernier qui est lu.


### Contraintes

Le script ne fonctionne que sous Windows 10 ou 11 : il utilise `robocopy.exe` et `tar.exe`, fournis avec le système.

### Nouvelle version

1. Mettre à jour `version=` dans `metadata.txt`.
2. Lancer `package.bat`.
3. Tester le zip dans un profil QGIS de test : le plugin doit se charger et afficher la bonne version.

### Paramètres

Les paramètres se trouvent en tête de `package.bat`, dans la partie `PARAMETRES` :

| Variable | Rôle |
|---|---|
| `NOM_PLUGIN` | Dossier racine du zip, et début du nom du zip (sans point : Python ne pourrait pas l'importer). |
| `SORTIE` | Dossier où est créé le zip, exclu automatiquement de la copie. |
| `DOSSIERS_EXCLUS` | Dossiers (et leur contenu) exclus du zip, un par ligne. |
| `FICHIERS_EXCLUS` | Fichiers exclus du zip, un par ligne. |

Les fichiers non exclus sont intégrés au zip. Pour exclure un nouveau fichier de développement, copier une ligne existante et changer le nom. Un nom seul (ex. `__pycache__`, `*. yc`) est exclu à tous les niveaux du plugin ; un chemin `"%SOURCE%\..."` (ex. `"%SOURCE%\help\source"`) n'exclue que le dossier.

### Fonctionnement

1. `package.bat` lit la version de l'addIn dans `metadata.txt`.
2. Il copie le dossier dans un dossier temporaire
   (`%TEMP%\pag_package_NNNN\PagLuxembourg`), sans les fichiers exclus.
3. Il zippe cette copie, place le zip dans le dossier de sortie (`dist\` par
   défaut), puis supprime le dossier temporaire.

Si le message `impossible d'ecrire ...` s'affiche, fermer le zip de `dist\` ouvert dans un autre programme, puis relancer : l'ancien zip reste intact.
