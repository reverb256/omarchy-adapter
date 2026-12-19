# Configuration : Omarchy Adapter

Français. English version: [CONFIGURATION.md](CONFIGURATION.md).
Traduction à relire par une personne francophone avant publication.

## Ce qui se configure aujourd'hui

C'est un greffon de type service (`kinds: ["service"]`, point d'entrée
`service` : `Service.qml`). Il n'a pas de widget de barre, donc aucune
surface vérifiée `barWidget.defaults` ou `barWidget.schema`. N'ajoutez
pas de cles de réglages inventees au manifeste : la forme des réglages
de l'hote pour un greffon service seulement n'a pas ete vérifiée sur un
shell installe au moment d'ecrire ce document.

| Réglage | Ou | Valeurs | Défaut |
|---|---|---|---|
| Mode RGB | `~/.config/omarchy/rgb-mode` (texte brut, un mot) | `static`, `breathing`, `spectrum` | `static` si le fichier est absent |
| Source du theme | Le theme Omarchy actif, rendu par Omarchy | Tout theme installe | Theme courant |
| Clients Discord vises | Répertoires de configuration Vencord détectés | Vesktop et clients compatibles trouvés | Tous les clients détectés |
| RGB matériel | OpenRGB et le pont OmaRGB facultatif | Present ou absent | Absent : etapes RGB ignorees |

Changez le mode RGB avec `omarchy-rgb-mode`, ou écrivez un des trois
mots ci-dessus dans le fichier de mode. Toute autre valeur n'est pas
prise en charge; supprimez le fichier pour revenir au défaut.

## Priorité

1. Le fichier de mode RGB, quand il est present et valide.
2. Le défaut integre, `static`.

Aucune variable d'environnement, aucun secret. Si un réglage futur
exige un secret, il devra vivre dans un fichier réservé au proprietaire
(mode 0600), hors de `shell.json`, du manifeste et de ce depot.

## Exemple

Voir [config.example.json](config.example.json). C'est de la
documentation, pas un fichier lu par le greffon.

## Vérifier l'installation

```bash
bash scripts/doctor.sh --check
```

Le docteur est en lecture seule. Inconnu reste inconnu, jamais sain.

## Soumission

La soumission au marché est en attente. Ce document ne change rien.
