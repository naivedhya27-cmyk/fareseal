# FareSeal

A sealed fare meter for private ambulances. The crew's phone counts the kilometres, prices them on the official fare card and signs the receipt. If anybody changes the amount after that, the receipt shows it.

It is live at [fareseal.serverpod.space](https://fareseal.serverpod.space). The server sleeps when nobody uses it, so the first page can take a few seconds.

![The crew's meter on arrival, the same trip on the family's phone, and the sealed receipt](docs/phones.png)

## Why

A family in Pune was charged ₹8,000 for 7 km ([Punekar News](https://www.punekarnews.in/?p=65158)). On the city's present fare card such a trip costs between ₹700 and ₹2,500, depending on the vehicle. Kerala has a card as well. What families do not have is a way to see, during the ride, what the card makes of their trip, and a receipt they can trust afterwards.

## What it does

1. The crew registers the vehicle once, with its number plate, class, UPI ID and a PIN. The phone makes a signing key, and the private half never leaves it.
2. When the patient boards, the crew starts the meter. The family scans a code and follows the same trip on their own phone, in English, Hindi, Marathi or Malayalam.
3. Every GPS fix, stop and minute of oxygen becomes a line in a log. Each line is locked to the line before it.
4. At the hospital the server and the phone price the trip separately. If they agree, the phone signs the receipt.
5. The family's phone checks the receipt by itself and shows a UPI code for exactly that amount. If more was asked, one button tells the transport office.
6. The transport office sees fares, detours and reports in one list. It does not see the road a patient was driven.

![The transport office's list of sealed trips](docs/office.png)

## Try it

1. Open [the live app](https://fareseal.serverpod.space) and choose "Register a vehicle". A made-up number plate and UPI ID will do.
2. No ambulance is needed. Under "No ambulance here?" pick "The long road through Nedumangad" and press "Play this trip". About 50 minutes of driving pass in 50 seconds.
3. Press "Waiting" or "Oxygen on" on the way if you like. On arrival press "End the trip", then "Yes, stop and seal".
4. The receipt opens by itself. Under "Try to change it" type another amount and see what happens to the seal.

In a replay the road is real and the GPS signal is simulated: one position a second, with 5 m of noise. Everything after that is the same code as on a live trip. The receipt of a replay says what it is and asks for no money. A live trip uses the phone's own GPS.

## How the fare is worked out

- The minimum fare covers the first 20 km in Kerala and the first 25 km in Pune. Every further kilometre has the rate on the card. The meter reads to 100 m.
- The way there is measured by GPS and billed up to 10% above the fastest road. What lies beyond that is not billed, and the office sees a flag. If the ambulance waits five minutes or more somewhere, that place becomes part of the fastest road, so a first hospital without a free bed does not count as a detour.
- Both cards count the way back. FareSeal takes the fastest road from the hospital back to where the patient boarded.
- Waiting and oxygen count in whole minutes, rounded down. Waiting ends by itself once the ambulance is 150 m away. Where a card has no rate, the minutes are shown and nothing is charged.
- The concessions are the ones on the card: in Kerala ₹2 a km off for cancer patients and children, and 20% off the ICU class for BPL families. In Pune the day rate applies when it is lower.

## How the seal works

- The log is a chain. It starts with the SHA-256 of `FareSeal|<phone>`, and each line makes the SHA-256 of `<last value>|<line>`. Adding, changing or removing one line changes every value after it.
- The receipt is a short JSON text with the vehicle, the fingerprint of the card file, the kilometres, every part of the fare, the payment link and the last value of the chain. The phone signs it with an Ed25519 key that the browser made and will not hand out, not even to this app.
- The server takes a signature only if it fits the receipt the server has priced itself.
- Whoever holds the receipt link can check it. The browser does it there and then: signature, fare card, route, sum, payment code and trip log.

## Where the rates come from

| Region | Read from |
| --- | --- |
| Kerala, five classes | [Onmanorama, 13 February 2025](https://www.onmanorama.com/news/kerala/2025/02/13/ambulance-rates-standardised-special-rate-cancer-children-bpl.html) |
| Pune, Pimpri-Chinchwad and Baramati, five classes | [Punekar News, 11 August 2026](https://www.punekarnews.in/?p=241995) |

These are press reports of the orders, not the orders themselves. Each card in [`cards.json`](fareseal_server/assets/cards.json) carries the sentence it was read from. Two points needed a reading:

- For the ICU class the Kerala report says that the 20 km include the return trip. For the other classes it only says 20 km. An [earlier report](https://thesouthfirst.com/kerala/in-a-first-kerala-to-roll-out-a-uniform-fare-system-for-ambulances-to-make-affordable-emergency-care-a-reality/) gives every class a minimum fare for the first 10 km, so FareSeal takes 20 km as there and back for all five.
- The Kerala report gives a free first hour of waiting for the ICU class only. For the other four it names an hourly rate and no free time. FareSeal shows their waiting and does not charge it.

## Run it on your own computer

[Dart](https://dart.dev/get-dart) 3.12.2 or newer is all it needs. There is no database to install: Serverpod fetches a small PostgreSQL at the first start.

```
git clone https://github.com/naivedhya27-cmyk/fareseal.git
cd fareseal
dart pub get
cd fareseal_server
```

Copy `config/passwords.example.yaml` to `config/passwords.yaml` and put your own values in. Then start the server and open http://localhost:8082.

```
dart bin/main.dart --apply-migrations
```

Browsers give a page the phone's position only over https or on `localhost`, so for a drive on a real road use the live app.

| Setting | Where | What it does |
| --- | --- | --- |
| `officePin` | `config/passwords.yaml` | Opens the transport office's list, with the sign-in name RTA |
| `viewerPin` | `config/passwords.yaml` | Opens the same list with number plates half hidden, with the sign-in name RTADEMO |
| `OSRM_HOST` | environment variable | A routing server of your own instead of the public one |

The live app runs on [Serverpod Cloud](https://docs.serverpod.dev/cloud) with its PostgreSQL. `fareseal_server/scloud.yaml` names the project. The two PINs are set there with `scloud password set`, and the platform makes the other passwords itself.

## Tests

In `fareseal_server`:

```
dart test
node --test test/js/rules.test.mjs
```

The first runs the server's rules and whole trips against a test database that Serverpod starts itself. The second runs the phone's rules (Node 20 or newer).

The rules exist twice, in Dart for the server and in JavaScript for the phone, because two programs have to agree before a fare is sealed. Both have to give the same answers to the same questions: 900 fares over all ten cards, 200 fares on 40 real routes, GPS tracks with and without noise, and a signed receipt with its 2,183 log lines.

## What is where

| Folder | What it holds |
| --- | --- |
| `fareseal_server/lib/src/rules` | Fare, kilometres, route cap, chain and signature, with no server code in them |
| `fareseal_server/lib/src/app` | Accounts, trips, road distances, the office list and the codes to scan |
| `fareseal_server/lib/src/web` | The pages and the JSON API under `/api` |
| `fareseal_server/lib/src/meter` | The database tables, and an endpoint that checks a receipt for other programs |
| `fareseal_server/web` | Pages, style sheet and scripts of the phones. No framework and no build step |
| `fareseal_server/assets` | Fare cards, hospitals and the four roads for replays |
| `fareseal_client` | The Dart client that Serverpod generates |

## Made before this app

The fare rules, the counting of kilometres and the seal were first written and tested in R for the idea round, on 20 December 2026. The fare cards, the list of hospitals and the replay roads come from there too, and so do the answers in `test/fixtures`. The server, the pages, and the Dart and JavaScript rules were written after it, for the prototype.

## Limits

- Two regions so far, with five vehicle classes each.
- A number plate is taken as typed. A city would check it against its vehicle register.
- The seal shows every later change. It cannot show that a phone was given a false GPS position from the start.
- Starting a trip and sealing it need a connection. In between the phone keeps the log and sends it when the signal is back.
- With 5 to 20 m of GPS noise, 95% of the test tracks came out within 3.5% of the length of the road. Winding roads read a little short.
- Road distances come from the public OSRM server, which is meant for light use.
- The Hindi, Marathi and Malayalam texts still need the eye of a native speaker.

## Credits

- [Serverpod](https://serverpod.dev) 4.2.0 (Server Side Public License), and the Dart packages `crypto` and `qr` (BSD) and `cryptography` (Apache 2.0).
- Roads, hospitals and place names: © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, Open Database License. This covers `hospitals.json` and `replays.json`. Routes by [OSRM](https://project-osrm.org).
- Typefaces: Barlow and Barlow Condensed by Jeremy Tribby, [SIL Open Font License](fareseal_server/web/static/fonts/OFL.txt).

FareSeal is a prototype by Team Scholar Scribe and is not run by any government. © 2026 Dr. Naivedhya Agrawal. The code is public so that it can be read, run and checked. Please ask before using it elsewhere.
