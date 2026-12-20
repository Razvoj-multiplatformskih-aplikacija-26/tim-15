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

Korisnik može da povuče svoju prijavu dok je offline. Mobilna aplikacija čuva operaciju lokalno i sinhronizuje je kada se veza ponovo uspostavi. Može i da pošalje novu prijavu.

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

- Slanje novog rezultata i povlačenje (`withdraw`) dostupni su i offline. Operacija se odmah primeni lokalno (UI
  se osvežava) i upisuje u **trajni red operacija** u SQLite bazi; novo
  slanje se prikazuje pod privremenom (negativnom) lokalnom oznakom dok se
  ne sinhronizuje.
- Svaka operacija dobija **jedinstveni idempotency key** (UUID) koji se šalje
  kao `Idempotency-Key` zaglavlje uz `POST /api/games/:gameId/scores`,
  `POST /api/scores/:id/withdraw`.
- Server pamti ključ vezan za korisnika i hash tela zahteva:
  - ponovljen zahtev sa **istim ključem i istim telom** vraća prvobitni
    odgovor bez ponovnog efekta;
  - isti ključ sa **različitim telom** (ili od drugog korisnika) se odbija
    sa `409 conflict`.
- `SyncEngine` automatski prazni red kada se veza ponovo uspostavi —
  uključujući i nakon restarta aplikacije, jer red živi u SQLite bazi.
  Operacije sa mrežnom greškom se automatski ponovo pokušavaju; pravila (opseg
  rezultata, kapacitet liderboard-a) i dalje proverava server, a odbijene
  operacije se označavaju kao neuspešne i ne blokiraju red.


### Pravila sukoba i oporavka

Mobilna je izabrana jer igrač može biti van mreže dok želi da pošalje ili
povuče prijavu. Backoffice koristi administratoru za pregled i odlučivanje
nad aktuelnim stanjem i zahteva vezu sa serverom. Offline se prikazuju
poslednji sačuvani podaci i promene čekaju u SQLite redu.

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


U korenu kloniranog repozitorijuma pokrenuti `flutter pub get`, zatim
`docker compose up -d --build`. Proveriti `docker compose ps` i
`http://localhost:8080/api/health`. Za Android emulator otvoriti
`apps/mobile` i pokrenuti
`flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080`.
Za web backoffice iz `apps/backoffice` pokrenuti
`flutter run -d chrome --dart-define=SERVER_URL=http://localhost:8080`.

U temi više igrača može menjati svoje prijave sa više uređaja. Za istog korisnika i igru server prihvata najviše jednu prijavu na čekanju.

Demo nalozi su `filip / filip123`, `tara / tara123` i
`admin / admin123`. Prvo se prijaviti dok server radi.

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
slanje pri pokretanju, novoj operaciji i povratku veze, kao i na 30 sekundi.
Mrežna greška i privremena serverska greška ostavljaju operaciju u redu.
Kod isteka prijave red čeka novu prijavu vlasnika. Poslovno odbijanje
zaustavlja ponavljanje i čuva razlog do potvrde. Osvežavanje kataloga
se dodatno pokreće na dva minuta.
