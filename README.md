# tim-15

## Članovi tima

| Ime i prezime | Broj indeksa | GitHub nalog |
|---|---|---|
| Lav Andrić | 61/24 SI | landric04 |
| Anja Varga | 88/24 SI | avarga04 |

## Opis sistema

Scoreboard Management System je multiplatformski softverski sistem koji omogućava korisnicima da pretražuju igrice, pregledaju liderboarde za izabranu igricu i, ukoliko žele, prijave se i dodaju sebe na odgovarajući liderboard. Administratori imaju posebna ovlašćenja za upravljanje korisnicima — mogu da dodaju, uklanjaju i menjaju korisničke naloge i njihove rezultate.

Sistem se sastoji od četiri dela koji dele isti domenski kod napisan u Dartu: mobilna aplikacija za korisnike, backoffice aplikacija za administratore, server koji čuva podatke i sprovodi pravila, i javni veb sajt koji prikazuje sadržaj dostupan pretraživačima.

## Zahtevi

### Uloge

Sistem ima najmanje dve uloge sa različitim ovlašćenjima: korisnik (gost) i administrator. Korisnik može da pretražuje igrice, pregleda liderboarde i prijavi sebe na liderboard, dok administrator može da upravlja korisnicima (dodaje, uklanja, menja naloge) i kontroliše sadržaj liderboarda.

### Stanja

Glavni pojam sistema — prijava na liderboard — prolazi kroz najmanje četiri stanja: na čekanju (korisnik je poslao prijavu), odobrena (administrator je potvrdio prijavu), odbijena (administrator je odbio prijavu) i arhivirana (prijava je završena ili povučena).

### Pravila

Korisnik može imati samo jedan upis na istom liderboardu, a svoj postojeći rezultat može ažurirati bez kreiranja duplog upisa. Svaki rezultat mora biti u dozvoljenom opsegu za datu igricu i validira se na serveru. Maksimalni rezultat i broj mesta u liderboardu predstavljaju odvojena podešavanja. Administrator može da deaktivira korisnika, pri čemu se njegovi prethodni rezultati i istorija prijava čuvaju. Administrator može da odobri ili odbije samo prijave koje su na čekanju. Ukoliko je liderboard ograničen na određeni broj učesnika, novi rezultat mora biti dovoljno dobar da se plasira među dozvoljeni broj najboljih rezultata, u suprotnom, upis se odbija.

### Rad bez mreže

Korisnik može da povuče svoju prijavu sa liderboarda ili da sačuva izmenu svog rezultata dok je offline; izmena se čuva lokalno i sinhronizuje sa serverom kada se veza ponovo uspostavi.

### Posao za osoblje

Administratori rade sa većim brojem zapisa, što zahteva veći ekran. Backoffice aplikacija omogućava pregled svih korisnika, svih igrica i svih prijava na liderboardima, sa mogućnošću filtriranja, pretrage i masovnih izmena — sve to u interfejsu prilagođenom desktop ekranima.

### Javni sadržaj

Deo podataka dostupan je svima, bez prijave, i ima smisla za pretraživače. Javni veb sajt prikazuje listu igrica, liderboarde i osnovne statistike (npr. top 10 igrača za svaku igricu), što omogućava pretraživačima da indeksiraju sadržaj i korisnicima da ga pronađu bez registracije.

## Tehnologije

- **Dart** — domenski kod koji dele sva četiri dela sistema
- **Flutter** — mobilna aplikacija i backoffice aplikacija
- **Server** — čuva podatke i proverava pravila (Relic + PostgreSQL)
- **Drift** — lokalna SQLite baza mobilne aplikacije (offline mód)
- **Javni veb** — prikazuje sadržaj dostupan pretraživačima

## Pokretanje

Sve package-e objedinjuje Dart workspace (`pubspec.yaml` u korenu), pa je
dovoljno pokrenuti `dart pub get` (odnosno `flutter pub get`) iz korena
repozitorijuma.

### Preduslovi

- Dart SDK `^3.13` / Flutter `3.30+`
- PostgreSQL za server (lokalni ili Docker-compose: `docker compose up -d`)
- Za server je potreban PostgreSQL (lokalni ili Docker Compose).
- Testovi mobilne aplikacije koriste pravi SQLite: `sqlite3` Dart paket
  automatski preuzima nativnu biblioteku (`sqlite3.dll` na Windowsu) pri
  `dart pub get`, pa nije potrebna dodatna konfiguracija.

### Server

```pwsh
dart pub get
dart run --enable-vm-service apps/server/bin/server.dart
# ili: docker compose up
```

Integracioni testovi servera pokreću ugrađeni PostgreSQL, bez dodatne
konfiguracije: `dart test apps/server`.

### Mobilna aplikacija i backoffice

```pwsh
flutter run -d <device> --dart-define=SERVER_URL=http://<server>:8080   # mobile
flutter run -d chrome --dart-define=SERVER_URL=http://<server>:8080     # backoffice
```

URL servera se podešava preko `SERVER_URL` `--dart-define` parametra
(podrazumevana vrednost: `http://localhost:8080`).

### Testovi

```pwsh
dart test src/api src/api_client src/domain   # deljeni paketi
dart test apps/server                          # integracioni testovi servera
flutter test                                  # iz apps/mobile i apps/backoffice
```

## Rad bez mreže (mobilna aplikacija)

Mobilna aplikacija je offline klijent:

- **Lokalna SQLite baza (Drift)** čuva keširane igrice, liderboard-e,
  rezultate i metapodatke sinhronizacije. Pregled igrica i ekran sa liderboard-om
  čitaju **isključivo** iz lokalne baze i osvežavaju se reaktivnim
  Stream-ovima čim keš dobije nove podatke.
- **Offline pokretanje**: poslednja uspešna prijava (korisnik i žeton) čuva
  se u sigurnosnoj memoriji uređaja (secure storage), pa se aplikacija može
  покrenuti bez mreže sa runsim korisnikom i keširanim podacima.
- **Status veze**: traka u zaglavlju prikazuje da li je uređaj povezan,
  vreme poslednje uspešne sinhronizacije i broj operacija koje čekaju
  slanje.
- **Odjava** briše sve korisničke podatke iz keša, ali čuva red operacija
  za sinhronizaciju; svaka operacija nosi ID korisnika koji ju je kreirao
  i sinhronizuje se samo kada se taj korisnik ponovo prijavi.
- **Backoffice** ostaje online-only: kada veza zakaže, prikazuje se
  obaveštenje da je server nedostupan.

## Sinhronizacija i idempotentnost

- Slanje novog rezultata, povlačenje (`withdraw`) i izmena rezultata
  (`modify`) dostupni su i offline. Operacija se odmah primeni lokalno (UI
  se osvežava) i upisuje u **trajni red operacija** u SQLite bazi; novo
  slanje se prikazuje pod privremenom (negativnom) lokalnom oznakom dok se
  ne sinhronizuje.
- Svaka operacija dobija **jedinstveni idempotency key** (UUID) koji se šalje
  kao `Idempotency-Key` zaglavlje uz `POST /api/games/:gameId/scores`,
  `POST /api/scores/:id/withdraw` i `POST /api/scores/:id/modify`.
- Server pamti ključ vezan za korisnika i hash tela zahteva:
  - ponovljen zahtev sa **istim ključem i istim telom** vraća prvobitni
    odgovor bez ponovnog efekta;
  - isti ključ sa **različitim telom** (ili od drugog korisnika) se odbija
    sa `409 conflict`.
- `SyncEngine` automatski prazni red kada se veza ponovo uspostavi —
  uključujući i nakon restarta aplikacije, jer red živi u SQLite bazi.
  Neuspešne operacije se automatski ponovo pokušavaju; pravila (opseg
  rezultata, kapacitet liderboard-a) i dalje proverava server, a odbijene
  operacije se označavaju kao neuspešne i ne blokiraju red.
- Izmena rezultata menja postojeći upis na licu mesta — ne kreira duplikat
  upisa, u skladu sa pravilima sistema.
