# Sraz Lhot a Lehot 2027 – mobilní aplikace

**Plán projektu** · verze 1 · 14. 9. 2026

## 1. Kontext a cíl

| | |
|---|---|
| Akce | Sraz Lhot a Lehot, **Tvarožná Lhota**, **1.–4. 7. 2027** |
| Účel appky | Program, plánek areálu, aktuality s push notifikacemi – vše dostupné offline |
| Životnost | Jednorázová – jen pro ročník 2027, po akci se stáhne z obchodů |
| Platformy | Android + iOS (Flutter), build na Macu |
| Kdo | Petr, sólo, hobby tempo (víkendy). Provozovatel = fyzická osoba |
| Vizuál | Ladí s vizuálem obce Tvarožná Lhota (web tvaroznalhota.cz) |

Řídicí princip: **nejmenší použitelná verze (MVP)**, nic navíc. Aplikace bude žít 3 měsíce, každá hodina navíc musí mít důvod.

## 2. Rozsah

### V MVP

| Funkce | Poznámka |
|---|---|
| Program po dnech | Jeden lineární seznam pro celý areál, nepřekrývá se. Položka: název, začátek (bez konce – „právě hraje“ = do začátku další položky), **místo** (text – „pódium“, „hřiště“…), volitelně umělec, krátký popis |
| Detail umělce | Název, foto, krátký popis, **seznam odkazů** (Spotify, Bandzone, YouTube, Instagram, web) – otevírá se z položky programu |
| „Právě hraje / následuje“ | Na úvodní obrazovce, čistě z programu a času v telefonu |
| Plánek areálu | **Jeden obrázek** s piny a popisky zakreslenými přímo v něm, jen zoom/pan. Žádná interakce |
| Aktuality | Seznam + detail, čtou se živě z API (ne z bundlu) |
| Push notifikace | FCM topic `all`; organizátor odešle z adminu zaškrtnutím u aktuality |
| Info stránky | Doprava/parkování, kemp, kontakty, první pomoc, pravidla… – nadpis + markdown |
| Offline | Celý obsah (kromě aktualit) v jednom **bundlu** uloženém v telefonu; snapshot bundlu i v assetech appky, aby první spuštění fungovalo bez signálu |
| Admin (web) | Editace všeho výše, upload obrázků, tlačítko **Publikovat**, správa adminů |
| Crash reporting | Firebase Crashlytics |
| `minAppVersion` | V bundlu; stará appka zobrazí „aktualizuj si mě“ místo pádu |
| Po akci | Bundle nese datum konce → na úvodní obrazovce místo „právě hraje“ jen banner „Ročník skončil, děkujeme“. **Program, umělci, plánek i info zůstávají plně přístupné**, ať se uživatel může zpětně podívat, na čem byl |

### Mimo MVP (jen pokud zbude čas / někdo si řekne)

Oblíbené + lokální připomínka (čistě v appce, bez změny API), import programu z Excelu, seznam všech umělců jako samostatná obrazovka, skutečná mapa s navigací, ankety, galerie, sponzoři, více jazyků, vstupenky, indikátor „naposledy aktualizováno“.

## 3. Architektura

```
┌────────────────── VPS (docker compose) ──────────────────┐
│  caddy      HTTPS (Let's Encrypt), reverse proxy,        │
│             statické /media z volume                     │
│    └─► api  ASP.NET Core (.NET 10 LTS), jeden proces:    │
│           /api/v1/*   veřejné, read-only, ETag           │
│           /admin/*    Blazor Server + cookie login       │
│           /privacy    statická stránka                   │
│           EF Core ──► postgres:17 (volume ./data/pg)     │
│           FirebaseAdmin ──► FCM topic "all"              │
│  backup     denní pg_dump → ./data/backups (+ rclone)    │
└──────────────────────────────────────────────────────────┘
          ▲ GET /api/v1/bundle (If-None-Match → 304)
          ▲ GET /api/v1/news
          ▲ GET /media/{soubor}
┌─────────┴──────────┐        ┌──────────────┐
│ Flutter app        │◄───────│ Firebase     │ FCM push, Crashlytics
│ Android + iOS      │        │ (jen tyto 2) │ (bez Firestore, bez Auth)
└────────────────────┘        └──────────────┘
```

### Klíčové vzory

- **Bundle místo REST per entita.** Jeden JSON s programem, umělci, plánkem, info stránkami a nastavením. Appka ho uloží na disk a zobrazuje z něj. Refresh při startu a při návratu do popředí přes `If-None-Match` → `304` = žádný přenos. Tisíce telefonů na akci = nulová zátěž.
- **Draft → Publish.** Admin edituje pracovní stav v DB. Veřejné API čte **jen** z tabulky `PublishedBundle`. Tlačítko *Publikovat* vygeneruje nový JSON a zvedne `version`. Uživatelé nikdy nevidí rozeditovaný program.
- **Push přes topic, ne přes tokeny.** Appka se sama přihlásí k topicu `all`. Backend neukládá žádné identifikátory zařízení → žádné osobní údaje na VPS.
- **Aktuality mimo bundle.** Mění se často a rostou; čtou se živě z `/api/v1/news`, appka si cachuje poslední odpověď.

## 4. Backend (C# / .NET 10)

### Struktura

```
backend/
  SrazLhot.sln
  src/SrazLhot.Web/
    Program.cs
    Api/            minimal API endpointy (bundle, news, health)
    Admin/          Blazor Server komponenty (Pages, Layout, Login)
    Data/           AppDbContext, entity, migrace
    Services/       BundleBuilder, PushService, MediaService
    wwwroot/        privacy.html, css
  docker-compose.yml
  Caddyfile
  .env.example
```

Jeden projekt, jeden kontejner. Admin a API sdílejí `DbContext` a entity.

### Datový model

| Entita | Pole |
|---|---|
| `Artist` | Id, Name, Description, PhotoFile, Links (JSON: `[{type, url}]`), SortOrder |
| `ProgramItem` | Id, Title, StartsAt, Place, ArtistId?, Description |
| `NewsItem` | Id, Title, Body (markdown), PublishedAt, PushSentAt? |
| `InfoPage` | Id, Title, Body (markdown), SortOrder |
| `Settings` (1 řádek) | EventName, EventStart, EventEnd, MapImageFile, MinAppVersion, ContactEmail |
| `PublishedBundle` | Id, Version, Json, PublishedAt |
| `AdminUser` | Id, Username, PasswordHash |

Časy: v DB **místní čas akce Europe/Prague** bez zóny (`timestamp without time zone`) – organizátor zadá „pátek 20:00“ a přesně to je v DB. Na offset se převádí až při generování bundlu na jednom místě (`EventTime`): ISO 8601 s offsetem (`2027-07-02T20:00:00+02:00`). Appka zobrazuje v čase akce, ne v čase telefonu.

### Veřejné API

| Endpoint | Chování |
|---|---|
| `GET /api/v1/bundle` | Poslední `PublishedBundle.Json`. `ETag: "{version}"`, `Cache-Control: public, max-age=300`, `If-None-Match` → `304`. Bez autentizace |
| `GET /api/v1/news` | Posledních 50 aktualit, živě z DB, `max-age=60` |
| `GET /media/{file}` | Servíruje Caddy přímo z volume, dlouhá cache (soubory mají unikátní názvy) |
| `GET /health` | Pro uptime monitor |

Formát bundlu (náčrt):

```json
{
  "version": 42,
  "publishedAt": "2027-06-20T10:00:00+02:00",
  "minAppVersion": "1.0.0",
  "event": { "name": "Sraz Lhot a Lehot 2027", "start": "2027-07-01", "end": "2027-07-04",
             "mapImageUrl": "https://…/media/mapa-a1b2.jpg", "contactEmail": "…" },
  "program": [ { "id": 1, "title": "…", "startsAt": "…", "place": "pódium",
                 "artistId": 5, "description": "…" } ],
  "artists": [ { "id": 5, "name": "…", "description": "…", "photoUrl": "…",
                 "links": [ { "type": "spotify", "url": "…" } ] } ],
  "infoPages": [ { "id": 1, "title": "Doprava", "body": "…markdown…" } ]
}
```

### Admin (Blazor Server)

- `/admin` – cookie autentizace, uživatelé v `AdminUser`, hesla přes `PasswordHasher<T>` (jen hasher, **ne** celé ASP.NET Identity). První admin seedovaný z env proměnných.
- Komponenty: **MudBlazor** (datagrid, formuláře, dialogy) – neručně.
- Stránky: Program, Umělci, Aktuality (+ checkbox *Odeslat push*), Info stránky, Nastavení (vč. uploadu plánku), Uživatelé, **Publikovat** (ukáže aspoň datum poslední publikace a počet položek).
- Upload obrázků: `SixLabors.ImageSharp` – fotky umělců zmenšit na max 1200 px JPEG; plánek ponechat až 4000 px (kvůli zoomu). Uložit jako `{guid}.jpg` do `/data/media`.

### Push

- NuGet `FirebaseAdmin`, service-account JSON jako Docker secret / env.
- `PushService.SendNews(newsItem)` → `FirebaseMessaging.SendAsync` na topic `all`; notifikace title/body + data `{ "type": "news", "id": 12 }`, aby appka po kliknutí otevřela detail.
- Zapíše `PushSentAt`; tlačítko v adminu je po odeslání neaktivní (ochrana před dvojím odesláním).

### Deploy na VPS

```yaml
# docker-compose.yml – náčrt
services:
  caddy:    image: caddy:2 · ports 80/443 · volumes Caddyfile, ./data/media:/srv/media:ro, caddy_data
  api:      build ./src/SrazLhot.Web · env DB_CONN, FIREBASE_SA, ADMIN_SEED_* · volumes ./data/media:/app/media
  postgres: image: postgres:17 · volumes ./data/pg:/var/lib/postgresql/data
  backup:   image: prodrigestivill/postgres-backup-local · denně · volumes ./data/backups
```

```
# Caddyfile – náčrt
sraz.example.cz {
  handle_path /media/* { root * /srv/media  file_server  header Cache-Control "public, max-age=31536000, immutable" }
  handle { reverse_proxy api:8080 }
}
```

- EF Core migrace se aplikují při startu `api`.
- Zálohy: `./data/backups` + `./data/media` pravidelně `rclone` mimo VPS (nebo aspoň ruční stažení před akcí).
- Uptime monitor na `/health` (UptimeRobot, zdarma).
- Nasazení: `git pull && docker compose up -d --build`. GitHub Actions volitelně později.

## 5. Mobilní aplikace (Flutter)

### Struktura

```
app/
  lib/
    main.dart
    app/         router (go_router), theme, lokalizace cs
    core/        ApiClient, BundleRepository (disk + asset fallback), NewsRepository, models
    features/
      home/      právě hraje / následuje + poslední aktuality
      program/   seznam po dnech, detail položky
      artist/    detail umělce
      map/       plánek se zoomem
      news/      seznam, detail
      info/      seznam stránek, detail (markdown)
  assets/
    bundle.json  snapshot bundlu z doby releasu (fallback pro první spuštění offline)
```

Navigace: spodní lišta **Domů · Program · Mapa · Aktuality · Info**.

### Balíčky

| Účel | Balíček |
|---|---|
| Stav / DI | `flutter_riverpod` |
| Routing | `go_router` |
| HTTP | `dio` (ETag hlavičky, timeouty) |
| Modely | `freezed` + `json_serializable` |
| Úložiště bundlu | `path_provider` (JSON soubor na disku) |
| Obrázky | stažení přes `dio` do `path_provider` dokumentů, zobrazení `Image.file`; `cached_network_image` jen jako fallback, dokud není staženo |
| Plánek | `photo_view` (nebo `InteractiveViewer`) |
| Markdown | `flutter_markdown` |
| Odkazy | `url_launcher` |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` (zobrazení pushe v popředí na Androidu) |
| Crash | `firebase_crashlytics` |
| Verze | `package_info_plus` (porovnání s `minAppVersion`) |
| Datumy | `intl` (cs) |
| Písmo | `google_fonts` (Figtree) nebo TTF v assetech |

### Chování offline

1. Start: načti bundle z disku; když neexistuje, z `assets/bundle.json`. Zobraz okamžitě.
2. Na pozadí `GET /bundle` s `If-None-Match`. `200` → ulož, přepni data (Riverpod notifier). `304` / chyba → nic, ticho.
3. Totéž při návratu appky do popředí (max 1× za 5 min).
4. Aktuality: zobraz cache, pak obnov. Pull-to-refresh.
5. Obrázky: při stažení nového bundlu stáhnout plánek a fotky umělců **natrvalo** do dokumentů appky (ne jen do dočasné cache) – appka pak zůstane kompletní i po akci a po vypnutí VPS. Zobrazovat z lokálního souboru, síť jen jako fallback.

### Push

- Při startu: `FirebaseMessaging.subscribeToTopic('all')`, žádost o oprávnění (iOS + Android 13+).
- Klik na notifikaci → `/news/{id}`.
- iOS: APNs klíč `.p8` v Firebase konzoli, `aps-environment` v entitlements.

### Design

Odvozeno z webu obce (tvaroznalhota.cz):

| Role | Barva |
|---|---|
| Primární | zelená `#2a8444` |
| Primární tmavá (app bar, aktivní tab) | `#065a3b` |
| Akcent (push, „právě hraje“, CTA) | červená `#b73b3b` |
| Text | `#2f282a` |
| Pozadí | krémová `#fff8e9`, karty `#f4eee2`, zvýraznění `#ffe6b1` |
| Logo obce | limetková `#8dc63f` – silueta katastru s nápisem |

Písmo **Figtree** (Google Fonts, licence OFL). Tmavý režim v MVP neřešit (`themeMode: light`).

**Od obce vyžádat:** logo v křivkách/vysokém rozlišení + souhlas s použitím, případný vizuál/plakát akce, název appky.

## 6. Obchody a právní náležitosti

### Účty

| | Google Play | Apple App Store |
|---|---|---|
| Cena | 25 USD jednorázově | 99 USD / rok |
| Založit nejpozději | **duben 2027** | **duben 2027** |
| Pevná lhůta | Osobní účet: uzavřený test **12 testerů × 14 dní**, pak žádost o produkci (~1 týden) | Zápis 1–2 dny; review 1–3 dny, první podání často zamítnuto |
| Build | Windows stačí | **Mac** (k dispozici) |

### Privacy policy (`/privacy`)

Provozovatel: Petr (fyzická osoba). Zpracovává se: FCM token (drží Google, ne VPS), Crashlytics (model, OS, log pádu, instalační ID), IP adresa v logu serveru. Žádné účty, poloha, analytika. Předává se: Google Firebase. Kontakt: e‑mail.

### Checklist před publikací

- [ ] Doména + HTTPS (API i privacy policy)
- [ ] Název appky ověřen v obou obchodech, stejný na obou
- [ ] Ikona 512×512 (Play) a 1024×1024 bez alfa (Apple), feature graphic 1024×500
- [ ] Screenshoty: min. 2 pro Play, sada pro 6,7" iPhone
- [ ] Krátký (80 zn.) a dlouhý popis
- [ ] Play: Data safety formulář (Crashlytics: crash logy, diagnostika, ID zařízení), IARC dotazník, kontaktní e‑mail
- [ ] Apple: App Privacy labels (stejný obsah), `ITSAppUsesNonExemptEncryption = false`, APNs klíč ve Firebase
- [ ] Android `POST_NOTIFICATIONS` runtime žádost; targetSdk aktuální (Flutter stable)
- [ ] `assets/bundle.json` aktualizován na poslední publikovaný stav
- [ ] Offline test v letadlovém režimu na čisté instalaci

## 7. Harmonogram (zpětně od 1. 7. 2027)

| Kdy | Milník | Výstup |
|---|---|---|
| **zá 2026** | Rozhodnutí (hotovo). Repo, doména, Firebase projekt (Messaging + Crashlytics) | tento plán |
| **ří–lis 2026** | Backend: model, migrace, admin CRUD (MudBlazor), bundle + Publish, docker compose na VPS | admin běží na VPS, `/api/v1/bundle` vrací data |
| **pro 2026** | Push z adminu, upload obrázků, zálohy, uptime monitor. **Ukázat admin organizátorům** | backend hotov |
| **led–úno 2027** | Flutter: skeleton, theme, BundleRepository + offline, Program, Umělec, Plánek, Info | appka zobrazuje reálná data offline |
| **bře 2027** | Aktuality, push, Crashlytics, `minAppVersion`, „ročník skončil“. První buildy Android i iOS | interní beta |
| **dub 2027** | Založit Google Play + Apple účty. Store listingy, ikony, screenshoty, privacy policy. **Organizátoři začnou plnit obsah** | vše nahráno v obchodech jako draft |
| **kvě 2027** | Uzavřený test Play (12 testerů × 14 dní, začít **nejpozději 10. 5.**), TestFlight beta. Opravy | do **31. 5.** žádost o produkci Play, podání na App Review |
| **čer 2027** | Produkce v obou obchodech do **~15. 6.** Finální program publikován. Rezerva na zamítnutí / opravy | appka ke stažení |
| **1.–4. 7. 2027** | Akce. Sledovat Crashlytics a uptime, organizátoři posílají push | |
| **čec 2027** | Poslední publish (banner „ročník skončil“, program zůstává). Appku v obchodech nechat, dokud běží VPS; před vypnutím VPS poslední záloha a stažení z obchodů | |

Odhad práce (hobby, víkendy): backend ~6–8 víkendů, appka ~8–10 víkendů, publikace ~3 víkendy. Celkem ~4–5 měsíců čistého času, v harmonogramu je ~9 měsíců → rezerva cca 2×.

## 8. Rizika

| Riziko | Dopad | Opatření |
|---|---|---|
| Nedostatek 12 testerů pro Play | appka se nedostane do produkce | Organizátoři + rodina + přátelé; sehnat jména už v dubnu |
| Zamítnutí App Review | zpoždění týden+ | Podat do 31. 5., mít 2 týdny rezervy; checklist výše |
| Organizátoři dodají obsah pozdě | appka je v obchodech prázdná | Admin ukázat v prosinci, plnění zahájit v dubnu; Publish je až na nich |
| Slabý signál na louce | nefunkční appka | Offline-first design, asset snapshot, test v letadlovém režimu |
| Obrázek plánku moc velký | pomalé stažení, paměť | Limit 4000 px / ~1,5 MB, JPEG kvalita 80 |
| Ztráta dat na VPS | přijde se o program | denní pg_dump + rclone mimo VPS, ruční záloha před akcí |
| Změna formátu bundlu po vydání | staré appky padají | `minAppVersion` + tolerantní parser (neznámá pole ignorovat) |

## 9. Otevřené body

- [ ] Název appky v obchodech (např. „Sraz Lhot 2027“)
- [ ] Doména pro API (subdoména obce, nebo vlastní?)
- [ ] Logo obce a souhlas s použitím vizuálu
- [ ] Kontaktní e‑mail pro obchody a privacy policy
- [ ] Kdo z organizátorů bude mít admin účet (2–3 lidi)
- [ ] Existuje vizuál/plakát akce, ze kterého vyjít, nebo čistě obec?
