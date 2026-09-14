# Sraz Lhot a Lehot 2027 – mobilní aplikace

Jednorázová aplikace pro Sraz Lhot a Lehot v Tvarožné Lhotě, **1.–4. 7. 2027**: program, plánek areálu, aktuality s push notifikacemi, vše dostupné offline.

Kompletní zadání, architektura, harmonogram a rozhodnutí jsou v **[PLAN.md](PLAN.md)**.

## Struktura repozitáře

```
backend/   ASP.NET Core (.NET 10) – veřejné API + Blazor admin, docker compose pro VPS
app/       Flutter aplikace (Android + iOS)
PLAN.md    plán projektu – zdroj pravdy
```

## Stack ve zkratce

- **Backend:** .NET 10, minimal API + Blazor Server admin v jednom procesu, EF Core + PostgreSQL 17, Caddy, docker compose na vlastním VPS
- **Appka:** Flutter, Riverpod, go_router, offline přes jeden „bundle“ JSON uložený v telefonu
- **Firebase:** jen Cloud Messaging (push) a Crashlytics

## Tajemství

Do repozitáře nepatří: `.env`, Firebase service account JSON, podpisové klíče (`*.jks`, `*.p8`, `*.p12`), `google-services.json` / `GoogleService-Info.plist`. Vše je v `.gitignore`; vzor konfigurace bude v `backend/.env.example`.
