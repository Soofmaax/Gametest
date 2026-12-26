# La nuit du 14 au 15 août 2003 à DUMBO

Étude de la demande [#3](https://github.com/Soofmaax/Gametest/issues/3), effectuée le 26 décembre 2026 selon l’horloge UTC de la machine. L’heure de scène choisie pour le calcul est **23 h le jeudi 14 août**, heure d’été de New York (EDT, UTC−4), donc **03 h UTC le 15 août**. Elle ne prétend pas dater une observation, une photo ou un événement précis de la panne.

## Ce que les relevés permettent d’affirmer

La station **NY CITY CENTRAL PARK, NY US** (GHCN-Daily USW00094728) se situe à Manhattan, à plusieurs kilomètres de Water Street. Deux copies de la série journalière attribuée à NOAA/NCEI concordent pour les jours encadrant la scène.

| Date de la série | Minimum | Maximum | Précipitations cumulées |
|---|---:|---:|---:|
| 14 août 2003 | 75 °F / 23,9 °C | 91 °F / 32,8 °C | 0,00 po / 0 mm |
| 15 août 2003 | 72 °F / 22,2 °C | 89 °F / 31,7 °C | 0,00 po / 0 mm |

Ces chiffres sont compatibles avec une soirée chaude et sèche. Ils ne donnent **ni la température à 23 h, ni l’humidité relative, ni la visibilité sur le toit**. Les indicateurs de traces de précipitations manquent dans les copies. Zéro mesurable à Central Park n’exclut ni quelques gouttes ni une averse localisée à Brooklyn. Le code quotidien WT08 du 14 (fumée ou brume sèche) ne suffit pas à fixer la transparence de l’air à 23 h.

- [Copie du relevé NOAA/NCEI en unités américaines](https://github.com/youtingw11/ps5060-class11-data/tree/c197ff86bb1565f306bb33bd0480448f1566b19e), avec l’identifiant et le nom de la station.
- [Autre extraction de la même série](https://github.com/kabilesh16/nyc-climate-model/tree/9f983a0dcb6694e479aca546408b1fac671728d2). Son [convertisseur](https://github.com/kabilesh16/nyc-climate-model/blob/9f983a0dcb6694e479aca546408b1fac671728d2/data_fetcher.py) convertit les températures en degrés Celsius et laisse PRCP en dixièmes de millimètre. Ces deux copies proviennent du même poste.
- **Vérification directe en attente.** Le réseau de travail a refusé avec HTTP 403 les accès à la [série quotidienne NOAA](https://www.ncei.noaa.gov/pub/data/ghcn/daily/all/USW00094728.dly), au [fichier horaire GHCNh 2003](https://www.ncei.noaa.gov/oa/global-historical-climatology-network/hourly/access/by-year/2003/psv/GHCNh_USW00094728_2003.psv) et à la [page de référence du NWS](https://www.weather.gov/okx/centralparkhistorical). Pour lever l’incertitude, contrôler les indicateurs de qualité, les éventuelles traces et les heures d’observation autour du 15 à 03 h UTC, en vérifiant le fuseau du fichier. Garder les lacunes éventuelles liées à la panne. La vérification ne doit pas interpoler une mesure absente.

## Ciel calculé pour la fiction

Point d’observation représentatif près de [Water et Washington](REPERES.md), latitude 40,7032° N, longitude 73,9890° O, altitude conventionnelle 10 m. Les directions sont topocentriques, sans réfraction atmosphérique. L’azimut est mesuré depuis le nord vrai dans le sens horaire. La hauteur est comptée depuis l’horizon horizontal théorique.

| Astre | Azimut | Hauteur | Apparence |
|---|---:|---:|---|
| Lune | 110,50° | 14,24° | Gibbeuse décroissante, 90,65 % éclairés, diamètre apparent 0,51° |
| Mars | 130,10° | 18,81° | Point orangé, magnitude −2,86 et diamètre apparent proche de 24 secondes d’arc |

La séparation angulaire est de **19,32°**. Depuis un toit tourné vers l’est-sud-est, Mars apparaît à droite et un peu au-dessus de la Lune. Un obstacle de 10 m au-dessus de l’œil à 30 m de distance masque déjà un astre sous 18,4°. Un cadrage vers Manhattan au nord-ouest ne doit donc pas servir de fond à ces deux astres. La géométrie des bâtiments et les nuages peuvent masquer le ciel. La [légende APOD archivée](https://github.com/jimkang/random-apod/blob/df7f1de59e416583100daf5fbf7d4e3b92657273/apod.json) de *Bright Lights, Dark City*, publiée le 18 août, situe les quatre vues de Bill Rosen dans le New Jersey vers 22 h le 14 août et décrit la même position relative de Mars. La [page NASA](https://science.nasa.gov/image-article/apod-2003-august-18-bright-lights-dark-city/) demeure inaccessible ici. Aucun cliché n’a servi de texture ou de base de tracé.

## Choix pour la version en revue

La nuit chaude et sèche est proposée par défaut. Les silhouettes se découpent sur les façades et quelques lumières restent visibles au loin. Les traits de pluie et les reflets donnent à la variante pluvieuse un contraste plus marqué au sol, au risque de brouiller la torche. Ce choix de pluie reste disponible dans les options, pour la prochaine mission lancée. Les sauvegardes antérieures conservent leur pluie. La vue du ciel est consultable depuis le titre et le dossier de fin. Les astres y sont agrandis pour la lecture, les azimuts et hauteurs sont calculés.

Sans atténuation par temps sec, le premier essai de course a abouti à une capture au premier point de reprise. Les [réglages](../ai/tuning.gd) retiennent un rayon sonore de course de 7,2 m à sec (8 × 0,9) et de 6,4 m sous la pluie (8 × 0,8), avant les obstacles. La brume de chaleur fictive ralentit de 10 % la hausse de détection visuelle par temps sec hors vigilance. L’alerte conserve son multiplicateur de 1,25. Ce sont des réglages de jeu. Les [16 combinaisons de parcours](VALIDATION.md) aboutissent, le confort de lecture reste à évaluer auprès de joueurs.

## Contrôle reproductible

Dans un environnement Python 3.12 isolé, installer `python -m pip install ephem==4.2.1 astronomy-engine==2.1.19` puis exécuter le bloc Python ci-dessous. Aucun paquet supplémentaire n’est requis par le jeu. Les deux CSV restent hors du dépôt. Le contrôle vérifie les empreintes des copies lues, les dates, les unités et les directions par deux bibliothèques. Exécution de référence réussie avec un écart inférieur à 0,001° entre les deux calculs célestes.

```python
import csv
import hashlib
import io
import math
import urllib.request
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
import ephem
import astronomy as ast

def station(path, digest):
    url = "https://raw.githubusercontent.com/" + path
    with urllib.request.urlopen(url, timeout=60) as response:
        payload = response.read()
    assert hashlib.sha256(payload).hexdigest() == digest
    rows = csv.DictReader(io.StringIO(payload.decode()))
    return {r["DATE"]: r for r in rows if r["STATION"] == "USW00094728"}

us = station(
    "youtingw11/ps5060-class11-data/c197ff86bb1565f306bb33bd0480448f1566b19e/NYC_weather.csv",
    "2960333895519a037e043400902f27a322cc5e3324270e8add9e25609745c3c5",
)
si = station(
    "kabilesh16/nyc-climate-model/9f983a0dcb6694e479aca546408b1fac671728d2/data/USW00094728_daily.csv",
    "6a67a7d4c97074d1ace5f2d54c5b44e88759fcb1388e7c122c8cba723aaeb672",
)
for day, low, high in [("2003-08-14", 75, 91), ("2003-08-15", 72, 89)]:
    for field, temp in [("TMIN", low), ("TMAX", high)]:
        assert float(us[day][field]) == temp
        assert round((temp - 32) * 5 / 9, 1) == float(si[day][field])
    assert float(us[day]["PRCP"]) * 25.4 == float(si[day]["PRCP"]) / 10 == 0
assert int(us["2003-08-14"]["WT08"]) == 1

local = datetime(2003, 8, 14, 23, tzinfo=ZoneInfo("America/New_York"))
utc = local.astimezone(timezone.utc)
assert utc.isoformat() == "2003-08-15T03:00:00+00:00"
o = ephem.Observer()
o.lat, o.lon, o.elevation = "40.7032", "-73.989", 10
o.date, o.pressure = utc, 0
moon, mars = ephem.Moon(o), ephem.Mars(o)
assert round(moon.phase, 2) == 90.65
assert ephem.previous_full_moon(o.date) > ephem.previous_new_moon(o.date)
assert round(math.degrees(ephem.separation(moon, mars)), 2) == 19.32
observer = ast.Observer(40.7032, -73.989, 10)
t = ast.Time.Parse(utc.strftime("%Y-%m-%dT%H:%M:%SZ"))
for body, reference in [(ast.Body.Moon, moon), (ast.Body.Mars, mars)]:
    eq = ast.Equator(body, t, observer, True, True)
    h = ast.Horizon(t, observer, eq.ra, eq.dec, ast.Refraction.Airless)
    assert abs(h.azimuth - math.degrees(reference.az)) < 0.001
    assert abs(h.altitude - math.degrees(reference.alt)) < 0.001
    print(body.name, h.azimuth, h.altitude, reference.size, reference.mag)
```
