# tim-15

## Članovi tima

| Ime i prezime | Broj indeksa | GitHub nalog |
|---|---|---|
| Lav Andrić | 61/24 SI | landric04 |
| Anja Varga | 88/24 SI | avarga04 |

## Opis sistema

Scoreboard Management System je multiplatformski softverski sistem koji omogućava korisnicima da pretražuju igrice, pregledaju liderboarde za izabranu igricu i, ukoliko žele, prijave se i dodaju sebe na odgovarajući liderboard. Administratori imaju posebna ovlašćenja za upravljanje korisnicima — mogu da dodaju, uklanjaju i menjaju korisničke naloge i njihove rezultate.

Sistem se sastoji od pet delova koji dele isti domenski kod napisan u Dartu:

| Deo | Tehnologija | Opis |
|---|---|---|
| `apps/mobile` | Flutter | mobilna aplikacija za korisnike (offline-first, Drift SQLite) |
| `apps/backoffice` | Flutter | desktop/web aplikacija za administratore |
| `apps/public_web` | Jaspr | javni veb sajt, server-renderovan, indeksabilan |
| `apps/server` | Relic + PostgreSQL | API server, čuva podatke i sprovodi pravila |
| `src/*` | Dart (bez Fluttera) | deljeni paketi: domenski kod, pravila, Bloc-ovi, API ugovor, klijent, dizajn tokeni, tekst |

### Deljeni paketi (bez Flutter zavisnosti)

- `src/domain` — domenski model, **poslovna pravila** i Bloc stanja.
- `src/api` — ugovor API-ja (DTO-i, endpointi, greške).
- `src/api_client` — HTTP klijent i auth repository.
- `src/shared` — **dizajn tokeni** (paleta boja), srpski tekst (plural, format
  datuma), formatiranje brojeva. Koriste ga i Flutter aplikacije i Jaspr sajt.
- `src/platform` — platformski portovi (secure storage, haptic feedback).

Sva logika, validacija, tekst, formatiranje i dizajn tokeni koji se dele
između Fluttera i Jaspr sajta nalaze se u ovim paketima; nijedan od njih ne
zavisi od Fluttera.

## Zahtevi

### Uloge

Sistem ima najmanje dve uloge sa različitim ovlašćenjima: korisnik (gost) i
administrator. Korisnik može da pretražuje igrice, pregleda liderboarde i
prijavi sebe na liderboard, dok administrator može da upravlja korisnicima
(dodaje, uklanja, menja naloge) i kontroliše sadržaj liderboarda.

### Stanja

Glavni pojam sistema — prijava na liderboard — prolazi kroz najmanje četiri
stanja: na čekanju, odobrena, odbijena i arhivirana.

### Pravila

Korisnik može imati samo jedan upis na istom liderboardu, a svoj postojeći
rezultat može ažurirati bez kreiranja duplog upisa. Svaki rezultat mora biti
u dozvoljenom opsegu za datu igricu i validira se na serveru. Maksimalni
rezultat i broj mesta u liderboardu predstavljaju odvojena podešavanja.
Administrator može da deaktivira korisnika, pri čemu se njegovi prethodni
rezultati i istorija prijava čuvaju. Administrator može da odobri ili odbije
samo prijave koje su na čekanju. Ukoliko je liderboard ograničen na određeni
broj učesnika, novi rezultat mora biti dovoljno dobar da se plasira među
dozvoljeni broj najboljih rezultata, u suprotnom, upis se odbija.

## Tri kritična poslovna pravila i njihovi testovi

1. **Opseg rezultata** — svaki rezultat mora biti u opsegu `0..maxScore` date
   table; server istu proveru ponavlja.
   Test: `src/domain/test/business_rules_test.dart` (grupa *rule 1*).
2. **Kapacitet liderboarda** — ako je tabla ograničena na `capacity` mesta,
   novi rezultat mora da uđe među najboljih `capacity` rezultata, inače se
   prijava odbija.
   Test: `src/domain/test/business_rules_test.dart` (grupa *rule 2*).
3. **Mašina stanja prijave** — administrator može da odobri/odbije samo
   prijavu na čekanju; korisnik može da povuče ili izmeni samo prijavu na
   čekanju ili odobrenu.
   Test: `src/domain/test/business_rules_test.dart` (grupa *rule 3*).

## Pokretanje sa čistog kloniranja

### Preduslovi

- Dart SDK `^3.13` / Flutter `3.30+` (testirano na Flutter 3.50.3 / Dart 3.14)
- Docker i Docker Compose (za bazu, API i javni sajt)
- Android emulator/uređaj za mobilnu aplikaciju

### 1. Infrastruktura (API + baza + javni sajt)

```pwsh
git clone <repo> && cd tim-15
flutter pub get
docker compose up -d --build
docker compose ps
```

Provera:

- API: <http://localhost:8080/api/health> → `{"status":"ok"}`
- Javni sajt: <http://localhost:8082/> (lista igrica, liderboardi,
  statistika; stranice `/privacy` i `/account-deletion`; nepostojeća adresa
  vraća 404)

Podaci se seju automatski pri prvom pokretanju (`seedIfEmpty`), pa su
demopodaci uvek dostupni.

### 2. Mobilna aplikacija

```pwsh
cd apps/mobile
flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080   # Android emulator
```

(Za iOS simulator: `http://localhost:8080`.)

### 3. Backoffice

```pwsh
cd apps/backoffice
flutter run -d windows --dart-define=SERVER_URL=http://localhost:8080
# ili web: flutter run -d chrome --dart-define=SERVER_URL=http://localhost:8080
```

### Bez Docker-a (lokalni demo na jednom računaru)

Server umeće ugrađeni PostgreSQL i pokreće i javni sajt, bez ikakve
konfiguracije:

```pwsh
dart pub get
dart compile exe apps/public_web/lib/main.dart -o build_tmp/public_web.exe
dart run apps/server/tool/local_demo.dart
```

Skripa pokreće API na `:18080` i sajt na `:18081` i sama proverava da li
sve radi.

## Demo nalozi

| Korisnik | Lozinka | Uloga |
|---|---|---|
| `gost` | `gost123` | korisnik |
| `megi` / `lena` / `masa` / `anja` / `djordje` / `ivana` / `tara` | `<ime>123` | korisnici |
| `filip` | `filip123` | korisnik |
| `admin` | `admin123` | **administrator** |

Javni sajt ne zahteva nalog — katalog, liderboarde i statistiku vide
svi, uključujući i pretraživače (server-renderovan HTML, meta/opengraph podaci,
JSON-LD, `404` status za nepostojeće stranice).

## Brisanje naloga

Brisanje je dostupno u mobilnoj aplikaciji: **meni naloga (gornji desni
ugao) → Delete account → potvrdni dijalog** (bez potvrde kucanja nema
slanja zahteva; dugme je onemogućeno dok korisnik ne potvrdi razumevanje).

Šta server radi pri brisanju (`DELETE /api/auth/account`):

1. Obaveštava i arhivira sve prijave tog korisnika (uklanja lične podatke —
   umesto korisničkog imena ostaje `deleted-user`, Prijave napuštaju sve
   liderboarde).
2. Briše nalog (korisničko ime i bcrypt hash).
3. Poništava sve sesijske žetone — svaki žeton izdat **pre** brisanja
   odmah dobija `401`.
4. Briše idempotency ključeve korisnika.

### Kako demonstrirati i proveriti

```pwsh
# 1. Prijava i dobijanje žetona
TOKEN=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H 'content-type: application/json' \
  -d '{"username":"tara","password":"tara123"}' | jq -r .token)

# 2. Brisanje naloga
curl -i -X DELETE http://localhost:8080/api/auth/account -H "Authorization: Bearer $TOKEN"
# -> HTTP/1.1 204

# 3. Stari žeton više ne radi
curl -i http://localhost:8080/api/auth/me -H "Authorization: Bearer $TOKEN"
# -> HTTP/1.1 401

# 4. Prijava obrisanim kredencijalima je odbijena
curl -i -X POST http://localhost:8080/api/auth/login \
  -H 'content-type: application/json' \
  -d '{"username":"tara","password":"tara123"}'
# -> HTTP/1.1 401 {"code":"invalid_credentials",...}

# 5. Prijave korisnika su nestale sa liderboarda
curl -s http://localhost:8080/api/games/1/leaderboard | jq '.[].name'
# -> nema 'tara'
```

Iste korake pokazuje i test `apps/server/test/server_integration_test.dart`
(grupa *account deletion*) i widget testovi
`apps/mobile/test/delete_account_test.dart`.

## Potpisivanje Android artefakata

Aplikacija se za release potpisuje keystore-om koji se **nikada ne commituje**.
CI (`.github/workflows/release.yml`) ga restoruje iz GitHub Secrets:

| Secret | Sadržaj |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 release.jks` |
| `ANDROID_STORE_PASSWORD` | lozinka keystore-a |
| `ANDROID_KEY_ALIAS` | alias ključa |
| `ANDROID_KEY_PASSWORD` | lozinka ključa |

Lokalno, `apps/mobile/android/key.properties` (takođe u `.gitignore`)
pokazuje na fajl ključa; bez njega release build pada na debug potpis.

SHA-256 fingerprint potpisnog sertifikata (izdacite i upišite nakon prvog
release builda, jer se ključevi ne čuvaju u repozitorijumu):

```pwsh
keytool -list -v -keystore release.jks -alias <ANDROID_KEY_ALIAS> |
  Select-String 'SHA256:'
# ili za gotov AAB:
# apksigner verify --print-certs app-release.aab
```

| Sertifikat | SHA-256 fingerprint |
|---|---|
| Release (CI) | *popuniti nakon prvog release builda — ključ živi samo u GitHub Secrets* |
| Debug (lokalni razvoj) | generiše se na svakoj mašini (`~/.android/debug.keystore`), view: `keytool -list -v` |

## Testovi

```pwsh
dart pub get

# Deljeni paketi (Dart VM)
dart test src/shared src/domain src/api src/api_client

# Deljeni paketi na JavaScript i WebAssembly (potreban Chrome/Edge)
dart test -p chrome src/shared src/domain
dart test -p chrome -c dart2wasm src/shared src/domain
# (bez Chrome-a: CHROME_EXECUTABLE=/path/to/msedge dart test -p chrome ...)

# Server: integracioni testovi sa pravim (ugrađeni PostgreSQL)
dart test apps/server

# Javni sajt (server-renderovan HTML, 404, SEO, tema)
dart test apps/public_web

# Flutter aplikacije
cd apps/mobile && flutter test
cd apps/backoffice && flutter test
```

### Poslovna pravila (zahtev: tri pravila)

`src/domain/test/business_rules_test.dart` pokriva opseg rezultata,
kapacitet liderboarda i mašinu stanja prijave (vidi tabelu iznad).

### Bloc testovi (uspeh i greška)

`src/domain/test/domain_test.dart` i `src/domain/test/submit_score_bloc_test.dart`
pokrivaju `AuthBloc` (login/logout/restore/**brisanje naloga** — uspeh i
greška), `GamesBloc`, `LeaderboardBloc` i `SubmitScoreBloc` (uspeh,
greška pravila, greška servera).

### Testovi platformski zavisnih ponašanja

`apps/mobile/test/platform_specific_test.dart` forsira ciljne platforme
(Android/iOS/Windows) i proverava haptic feedback put kroz method channel.

### Integracioni (end-to-end) test mobilne aplikacije

`apps/mobile/integration_test/user_journey_test.dart` pokriva glavno
korisničko putovanje: prijava → pretraga igre → liderboard → slanje
rezultata → čekanje odobrenja u *My submissions* → povlačenje. Test čeka
**stvarne ishode** (pojavu vidžeta, dolazak podataka sa servera) umesto
fiksnih pauza.

Pokretanje na emulatoru/uređaju uz pokrenut `docker compose up`:

```pwsh
cd apps/mobile
flutter test integration_test --dart-define=SERVER_URL=http://10.0.2.2:8080
```

## CI/CD (GitHub Actions)

- **CI** (`.github/workflows/ci.yml`) na svaki push/PR:
  - `dart test` (VM) za sve deljene pakete, server i javni sajt,
  - `dart test -p chrome` i `-c dart2wasm` za deljene pakete (JS i WASM),
  - `flutter test` za mobile i backoffice, `dart analyze`,
  - kompajliranje servera javnog sajta.
- **Release** (`.github/workflows/release.yml`) na push u `main` i na
  tagove `v*`:
  - Android **AAB** (potpisan preko GitHub Secrets),
  - web backoffice,
  - Windows backoffice **MSIX** (Windows SDK `makeappx`, skripta `apps/backoffice/tool/package_msix.ps1`),
  - javni sajt (server-rendered executable),
  - **Docker** slika servera (kao GH Actions artifact; `docker save` tar),
  - na tagovima `v*` sve artifacte izdaje na **GitHub Release**.

Verzija se izvodi iz taga (`v1.2.3` → `--build-name=1.2.3`), a
`--build-number` iz broja pokretanja workflow-a.

## Okruženje i tajne

| Varijabla | Gde | značenje |
|---|---|---|
| `POSTGRES_USER/PASSWORD/DB` | `.env` / compose | kredencijali baze |
| `SERVER_PORT` | `.env` / compose | port API-ja (8080) |
| `PUBLIC_WEB_PORT` | `.env` / compose | port javnog sajta (8082) |
| `SESSION_TTL_HOURS` | compose/server | TTL sesija |
| `DATABASE_URL`, `PORT` | server container | konfiguracija servera |
| `API_BASE_URL`, `PORT` | public_web container | adresa API-ja i port sajta |
| `SERVER_URL` | `--dart-define` Flutter app | adresa API-ja za klijente |
| `ANDROID_*` secrets | GitHub | potpisni materijali (nikad u repou) |
| `SERVER_URL` (repo vars) | GitHub | javno dostupan URL API-ja za release buildove |

## Rad bez mreže (mobilna aplikacija)

Mobilna aplikacija je offline klijent:

- **Lokalna SQLite baza (Drift)** čuva keširane igrice, liderboard-e,
  rezultate i metapodatke sinhronizacije. Pregled igrica i ekran sa
  liderboard-om čitaju **isključivo** iz lokalne baze i osvežavaju se
  reaktivnim Stream-ovima čim keš dobije nove podatke.
- **Offline pokretanje**: poslednja uspešna prijava (korisnik i žeton) čuva
  se u sigurnosnoj memoriji uređaja (secure storage), pa se aplikacija može
  pokrenuti bez mreže sa ranije prijavljenim korisnikom i keširanim
  podacima. Obrisani nalog se nikad ne može vratiti iz keša.
- **Status veze**: traka u zaglavlju prikazuje da li je uređaj povezan,
  vreme poslednje uspešne sinhronizacije i broj operacija koje čekaju
  slanje.
- **Odjava** briše sve korisničke podatke iz keša, ali čuva red operacija
  za sinhronizaciju; svaka operacija nosi ID korisnika koji ju je kreirao i
  sinhronizuje se samo kada se taj korisnik ponovo prijavi.
- **Backoffice** i **javni sajt** ostaju online-only: backoffice prikazuje
  obaveštenje da je server nedostupan; javni sajt prikazuje keširanu
  (fallback) sliku podataka uz jasno obaveštenje.

## Sinhronizacija i idempotentnost

- Slanje novog rezultata i povlačenje (`withdraw`) dostupni su i offline.
  Operacija se odmah primeni lokalno (UI se osvežava) i upisuje u **trajni
  red operacija** u SQLite bazi; novo slanje se prikazuje pod privremenom
  (negativnom) lokalnom oznakom dok se ne sinhronizuje.
- Svaka operacija dobija **jedinstveni idempotency key** (UUID) koji se
  šalje kao `Idempotency-Key` zaglavlje uz
  `POST /api/games/:gameId/scores`, `POST /api/scores/:id/withdraw`.
- Server pamti ključ vezan za korisnika i hash tela zahteva:
  - ponovljen zahtev sa **istim ključem i istim telom** vraća prvobitni
    odgovor bez ponovnog efekta;
  - isti ključ sa **različitim telom** (ili od drugog korisnika) se odbija
    sa `409 conflict`.
- `SyncEngine` automatski prazni red kada se veza ponovo uspostavi —
  uključujući i nakon restarta aplikacije, jer red živi u SQLite bazi.
  Operacije sa mrežnom greškom se automatski ponovo pokušavaju; pravila
  (opseg rezultata, kapacitet liderboard-a) i dalje proverava server, a
  odbijene operacije se označavaju kao neuspešne i ne blokiraju red.
  Red obrisanih korisnika se nikad ne šalje.

### Pravila sukoba i oporavka

Server prihvata prvu važeću prijavu na čekanju za korisnika i igru. Druga
se odbija dok prva čeka odluku. Povlačenje i administratorska odluka
zaključavaju zapis. Ako je prijava već povučena, administrator je ne može
odobriti ili odbiti. Ako je odobrena, povlačenje je i dalje dozvoljeno
prema pravilima stanja. Ponovljeno isto odobravanje ili odbijanje uspeva
bez dodatne promene. Suprotna odluka za završenu prijavu se odbija.

Red čuva ključ i korisnika. Posle mrežne greške pokušava ponovo pri povratku
veze ili periodično, a odbijanje servera označava kao neuspešno i prestaje
sa slanjem te operacije. Razlog ostaje u lokalnoj bazi do potvrde korisnika.
Osvežavanje preuzima serversko stanje. Odjava čuva red, uklanja keš i
operacije se šalju tek kada je njihov korisnik prijavljen.

### Provera offline scenario

U korenu kloniranog repozitorijuma pokrenuti `flutter pub get`, zatim
`docker compose up -d --build`. Proveriti `docker compose ps` i
`http://localhost:8080/api/health`. Za Android emulator otvoriti
`apps/mobile` i pokrenuti
`flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080`.

Za proveru isključiti mrežu emulatora, ponovo otvoriti aplikaciju i dodati
rezultat za igru bez prijave na čekanju. Ugasiti aplikaciju, ponovo je
otvoriti i vratiti mrežu. Proveriti da je rezultat poslat jednom.
Za sukob, dok je emulator offline, poslati drugi rezultat za istog korisnika
i igru preko API-ja. Posle povezivanja proveriti poruku odbijanja i stanje
na oba klijenta. Za oporavak pokrenuti `docker compose stop server`, dodati
prijavu na telefonu, zatim `docker compose start server` i sačekati red.
Za odjavu sa redom prijaviti drugog korisnika i proveriti da se prethodni
red šalje tek po povratku prvog korisnika.

Provera idempotentnosti i konflikata nalazi se u
`apps/server/test/server_integration_test.dart`. Ključ se čuva na serveru
bez automatskog isteka. Klijent proverava dostupnost na 5 sekundi, pokušava
slanje pri pokretanju, novoj operaciji i povratku veze, kao i na 30
sekundi. Mrežna greška i privremena serverska greška ostavljaju operaciju u
redu. Kod isteka prijave red čeka novu prijavu vlasnika. Poslovno odbijanje
zaustavlja ponavljanje i čuva razlog do potvrde. Osvežavanje kataloga se
dodatno pokreće na dva minuta.