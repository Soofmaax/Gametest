# Water Street, mesures et adaptation

Relevé de développement le 26 décembre 2026 (horloge UTC de la machine). La source est le réseau **NYC Street Centerline** de NYC Open Data, diffusé sous forme de données spatiales par Kieran Healy dans [nycstreets, révision 009cfdda](https://github.com/kjhealy/nycstreets/tree/009cfddadbccce11827185e1b7fa8f37f160ada8). Le paquet est sous [licence MIT](nycstreets-LICENSE.md). Le jeu ne contient ni fond cartographique ni fichier géographique tiers. Les positions décrivent un réseau contemporain et n’attestent pas de l’état des lieux en 2003.

## Mesure

Dans `data/nyc_streets_sf.rda`, sélectionner les axes par `full_stree` et leurs extrémités communes dans Brooklyn. Les coordonnées sont projetées en NAD83 / New York Long Island (EPSG 2263, pieds US). Sur chaque segment, multiplier la distance euclidienne par 1200/3937 pour obtenir les mètres. Les orientations sont celles de la marche vers l'est, calculées par atan2(Δnord, Δest), en degrés depuis l'est de la grille, sens trigonométrique.

| De → vers | Longueur | Orientation |
|---|---:|---:|
| Main St → Washington St | 91,97 m | −2,91° |
| Washington St → Adams St | 70,08 m | −2,27° |
| Adams St jusqu'au coude vers l'arche | 20,52 m | −66,24° |
| Coude → Anchorage Pl, six segments de Water St | 63,56 m | +21,73 à +21,89° |

Le raccord après Washington passe donc par une section d'Adams St. Les inflexions principales sont de 64° vers la droite puis 88° vers la gauche. Environ 246 m au total.

Points utilisés, aux arrondis près, dans l’ordre du tableau.

```text
986836.5546 195489.6286
987137.9025 195474.2940
987367.6495 195465.1833
987394.7755 195403.5658
987432.5817 195418.6770
987461.0811 195430.0685
987492.6295 195442.7422
987523.4793 195455.0357
987542.0503 195462.4698
987588.3807 195481.0165
```

## Découpage de jeu

Le niveau déroule cette trajectoire sur un axe de 245 m. Le décor et le lacet amorti de la caméra suggèrent les inflexions sans inverser la commande gauche/droite. Main et Washington sont espacées de 93 m. Pour laisser une zone d’apprentissage hors de la première patrouille, le tronçon Washington–Adams a été étiré à 105 m et l’approche d’Anchorage comprimée à 41 m. L’arche est une évocation. Le quai inondé, l’entrepôt et son toit, les véhicules, la cour, les affiches, la grille, les téléphones et les événements de la mission sont fictifs.
