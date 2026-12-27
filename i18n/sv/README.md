<div align="center">

<img src="../../assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

**20 AI-testare på 20 olika telefoner, parallellt, på GitHubs gratis runners.**

[![Tests](https://github.com/youneselhafili/mobile-agent-testers/actions/workflows/tests.yml/badge.svg)](https://github.com/youneselhafili/mobile-agent-testers/actions/workflows/tests.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../../LICENSE)
![iOS + Android](https://img.shields.io/badge/platforms-iOS%20%2B%20Android-blue)
![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-orange)

**[Exempel](docs/examples.md)** · **[Jämförelse](../../docs/compare.md)** · **[FAQ](docs/faq.md)** · **[Personer](../../personas.json)** · **[Bidra](../../CONTRIBUTING.md)**

<sub>[English](../../README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [Español](../es/README.md) · [Português](../pt-BR/README.md) · [Tiếng Việt](../vi/README.md) · [Türkçe](../tr/README.md) · [Deutsch](../de/README.md) · [हिन्दी](../hi/README.md) · [한국어](../ko/README.md) · [العربية](../ar/README.md) · [Русский](../ru/README.md) · [Bahasa Indonesia](../id/README.md) · [Italiano](../it/README.md) · Svenska · [Polski](../pl/README.md) · [Shqip](../sq/README.md) · [繁體中文](../zh-TW/README.md) · [मराठी](../mr/README.md)</sub>

</div>

<p align="center"><a href="../../assets/launch-video.mp4"><img src="../../assets/launch-video.gif" alt="Lanseringsvideo, 26 sekunder. Först riktiga skärminspelningar av 20 AI-testare som använder LocalSend samtidigt: 10 Android-emulatorer och 10 iOS-simulatorer på 14 språk, varje telefon visar hur många problem den rapporterade, 103 totalt. Sedan dashboardens karta över demoappen: varje skärm, en färgad bana per testare, en bugg förvandlad till ett test, och en väg uppspelad utan modell. Öppnar videon med ljud." width="100%"></a><br>

**Kort sagt.** Varje testare är en Claude Code-agent med sin egen Android-emulator eller iOS-simulator på GitHub Actions. Den spelar en person (iPhone SE på svenska vid största textstorlek, Pixel 7 vid 200%, iPad på tyska, arabiska höger till vänster...), använder din app som en ny användare eller följer funktionen du pekar ut, och skriver en bugg rapport med skärmbilder. Den hittar det ingen tänkt på att testa. Flutter, React Native, Expo, native Kotlin och Swift, Kotlin Multiplatform, Capacitor och .NET MAUI.

**Vad det inte är.** Ingen ersättning för E2E-testerna för betalningar, inloggning eller dataintegritet: agentkörningar är inte deterministiska och ett fynd kan vara fel, så håll dem icke-blockerande. Ingen garanti för täckning, inget prestanda- eller säkerhetstest av din app, och inte underhållsfri: briefs och sparade spår följer din app. [docs/scope.md](../../docs/scope.md)

## Snabbstart

```bash
gh repo clone youneselhafili/mobile-agent-testers my-testers
cd my-testers && ./setup.sh           # nyckelpar + secrets + Claude-token (Windows: .\setup.ps1)
gh workflow run agent-testers.yml     # demo: 2 Android- + 2 iOS-testare, ~20 min
bash scripts/collect.sh <run id>      # dekrypterar rapporter, skriver runs/<id>/SUMMARY.md
```

Sedan på din egen app:

```bash
gh workflow run agent-testers.yml -f source_repo=you/app -f app_id=com.you.app \
  -f android_personas=anna,malik -f ios_personas=clara,jonas
```

Eller låt Claude ställa in allt åt dig: `/plugin marketplace add youneselhafili/mobile-agent-testers`, sedan `/plugin install mobile-agent-testers@mobile-agent-testers`.

Varje input (byggningar, briefs, buggrapporter, billigare modeller, byggargument, video) och de ramverk som stöds: [docs/configuration.md](docs/configuration.md).

<details>
<summary>Vad demo-körningen hittar</summary>

Demoappen har [11 avsiktliga buggar](../../demo-app/BUGS.md). I [en körning](../../docs/runs/) hittade de 4 demo-testarna 9 av dem (2 till 7 minuter per agent, cirka 21 minuter för hela körningen, byggningar inräknade), plus riktiga problem som ingen planterat (en knapp under Androids navigationsfält, ingen data sparad efter omstart). Modellanvändning: $0,87 för de 4.

</details>

## Kostnad, tid och gränser

Mätt på de 30 Sonnet-agenterna i de två största publicerade körningarna ([LocalSend](../../docs/runs/localsend-20.md), [AnkiDroid](../../docs/runs/ankidroid-10.md)), med varje agent räknad:

- **Modellanvändning per telefon:** median $0,27, 90:e percentilen $0,48, högst $0,56. Sedan cache- och verktygsminskningarna i december kostar samma LocalSend-agenter $0,14 var ([kostsida](../../docs/runs/cost-2026-12.md)). Med en Claude-prenumeration räknas det mot din plan i stället.
- **Agenttid per telefon:** median 4 minuter, 90:e percentilen 8 minuter, plus byggningen och starten av varje enhet. GitHubs runners är gratis för publika repon; i ett privat repo räknas macOS-minuter tio gånger.
- **Stoppregler:** högst 3 $ och 400 varv per agent, inga fler skärmbilder efter 12 i rad utan något nytt, 120 minuter per jobb, värdar du listar i `block_hosts` blockeras inne i telefonen. En körning varnar bara, om du inte väljer vad som gör den röd ([docs/ci.md](../../docs/ci.md)).
- **Upprepade körningar:** samma 10 personer körda två gånger kostade $2,19 och $2,08; sparade vägar uppspelade på en oförändrad byggning gav det de spelat in 137 gånger av 140; rapporter som kom från testuppsättningen, inte appen: 4 av 103 på LocalSend, 17 av 83 på AnkiDroid. Om två körningar hittar samma buggar är inte mätt än. Varje siffra med sin körning: [tillförlitlighetsregistret](../../docs/reliability.md).

Vad som oftast går fel, och hur varje fall syns på körningens sida i stället för att passera tyst: [docs/failure-modes.md](../../docs/failure-modes.md). Uppspelning av en agents väg är experimentell: 4 av 10 spelades upp första gången på LocalSend, 0 av 10 på AnkiDroid, där en skärm som bara visas vid första starten stoppar dem.

## Säkerhet och data

Appen under test behandlas som otillförlitlig. Varje agent kan bara använda verktygen i sin brief (`adb` på sin egen engångsemulator, ett skärmbildsskript, ett skrivskript) och skriva under `results/`. Rapporter, skärmbilder och spår krypteras på runnern med din publika nyckel; den publika loggen visar bara antal och status. Det finns ingen server och inget läggs till i din app. Komponenter och förtroendegränser: [docs/architecture.md](../../docs/architecture.md). Rapportera en sårbarhet: [SECURITY.md](../../SECURITY.md).

Verktyget testar sig självt: 587 offline-tester på Python 3.9 och 3.13 vid varje push, cirka 90 av dem om dessa gränser (symlänkar och `..` i arkiv, XML-entiteter, hemligheter som aldrig hamnar på kommandoraden, agenternas tillåtna verktyg). [docs/self-tests.md](../../docs/self-tests.md)

## Att införa det

1. **Skugga:** kör det manuellt eller på schema på en release-byggning, utanför din pipeline. Läs rapporterna och avgör om de är värda kostnaden.
2. **Triage:** behåll personerna som hittade riktiga problem, skriv en brief för dina nyckelfunktioner och förvandla bekräftade fynd till issues ([scripts/draft_issues.py](../../scripts/draft_issues.py)).
3. **Kompilera och spela upp** (Android, experimentellt): en bugg värd att behålla blir ett [Maestro](https://maestro.dev)-flöde som spelas upp utan modell ([docs/replay.md](../../docs/replay.md)).

Versioner som stöds (Python, emulator-API-nivåer, iOS, Xcode, Maestro, Playwright, Claude Code) och hur du uppdaterar: [docs/support.md](../../docs/support.md). För att ta bort det, radera repot och dess secrets; rapporter, fynd och kompilerade flöden förblir läsbara utan det ([kostnad för att avsluta](../../docs/support.md#exit-cost)).

## Vad den gör

Varje person utforskar din app som en ny användare och rapporterar vad som står i vägen, med numrerade skärmbilder. En körning kan också följa en funktion från början till slut, återskapa en buggrapport, skriva en förbättringsrapport, jämföra två versioner eller testa en webbplats på telefoner. En användning per körning, vald med inputen ovan.

<details>
<summary>De sex användningarna, en i taget</summary>

| Användning | Vad du får |
|---|---|
| **Utforska som nya användare** (standard) | Varje person försöker nå sitt mål och rapporterar vad som står i vägen, med numrerade skärmbilder. |
| **Kör en funktion från början till slut** | Din brief skickar varje agent genom en hel mekanik: tryck, svep, skrivning, omstarter, djuplänkar. [AnkiDroids brief](../../briefs/ankidroid.md) hittade fältet Back på ett nytt kort gömt bakom tangentbordet. |
| **Återskapa en buggrapport** | Varje telefon svarar ja, nej eller oklart, med skärmbilder ([brief](../../briefs/reproduce.md)). |
| **Få en förbättringsrapport** | Var varje person tveksam, vad de förväntade sig, vad som ska ändras först ([brief](../../briefs/improve.md)). |
| **Jämföra två versioner** | Samma personer på två grenar eller byggningar, sedan en tabell med mål, poäng och problem ([hur](../../docs/compare-versions.md)). |
| **Testa en webbplats på telefoner** | Samma personer i en telefons webbläsare, på vilken sida eller webbapp som helst. Går på gratis Linux-runners ([konfiguration](docs/configuration.md)). |

</details>

Alla modeller kompatibla med Anthropic fungerar, från Claude Haiku till OpenRouter, DeepSeek, Kimi, GLM, MiniMax eller Qwen; fynden är bara så bra som modellens läsning av skärmbilderna ([docs/cheaper-models.md](../../docs/cheaper-models.md)). Maestro eller Appium kör testerna du skriver; dessa agenter letar efter det ingen tänkt på att testa ([hur det jämförs](../../docs/compare.md)).

## Se varje skärm på en karta

<img src="../../assets/dashboard.png" alt="Kartan över LocalSend: varje skärm som ett kort, läst vänster till höger från starten, en färgad linje per testare, streckade linjer där bara roboten varit, en översikt till höger" width="100%">

Varje skärm som testerna nådde, med varje testares väg i sin egen färg och en värmekarta över var de tryckte. Välj en enhet i Device-menyn för att se skärmarna i dess form (telefon eller surfplatta) och dess egen värmekarta. Kommentera en skärm, eller förvandla det som är fel på den till en kontroll.

På din egen körning: `python3 scripts/dashboard.py runs/<id>`. Den körs på din maskin och resultaten lämnar den aldrig ([docs/dashboard.md](../../docs/dashboard.md)).

## Varje bugg blir ett test

En testare som hittar en bugg tog en väg som inget skript hade skrivit. Varje Android-testare sparar den vägen som ett spår, med varje tryck uppkallat efter elementet under fingret. Med `-f replay_path=true` spelas vägen upp på samma telefon direkt efter agenten, utan modell. En kontroll tillagd på kartan gör buggen till en del av testet: uppspelningen säger `bug` medan den finns och `fixed` när den är borta ([docs/replay.md](../../docs/replay.md)).

## Riktiga körningar

Appar med öppen källkod, utan något planterat. På [LocalSend](https://github.com/localsend/localsend) (Flutter, 100 tusen stjärnor) hittade 20 telefoner på 14 språk 46 olika buggar på 69 minuter, för $4,62 i modellanvändning. En är blockerande: på en iPhone SE på svenska vid största textstorleken kan du inte skicka ett textmeddelande alls.

<details>
<summary>De tre körningarna: LocalSend, AnkiDroid, Flutters animeringsexempel</summary>

| App | Telefoner | Vad agenterna hittade | Tid, modellanvändning |
|---|---|---|---|
| [LocalSend](https://github.com/localsend/localsend) (Flutter, 100 tusen stjärnor) | 20: 10 Android, 10 iOS, 14 språk | 46 olika buggar, 1 blockerande: på en iPhone SE på svenska vid största textstorleken kan du inte skicka ett textmeddelande alls | 69 min, $4,62 |
| [AnkiDroid](https://github.com/ankidroid/Anki-Android) (Kotlin, 12 tusen stjärnor, release-APK) | 10 Android | 43 olika problem, bland dem svarsknappar avskurna på mitten vid 200% typsnitt och "Get started" kvar på engelska på tre språk | under 10 min, $4,69 |
| [Flutters animeringsexempel](https://github.com/flutter/packages/tree/main/packages/animations/example) | 1 Android, 1 iOS | Samma stavfel, rapporterat av båda agenterna var för sig, och en app som ignorerar mörkt läge | 19 min, $0,47 |

</details>

34 av LocalSends 46 buggar hade inget med textstorlek eller tillgänglighet att göra: brutna flöden, tysta fel, saknade översättningar, surfplattelayout. Skärmbilder, varje fynd och kommandona för att köra dem igen: [docs/examples.md](docs/examples.md).

## Bidra

[CONTRIBUTING.md](../../CONTRIBUTING.md)

## Tack

[Claude Code](https://docs.claude.com/en/docs/claude-code) ·
[AXe](https://github.com/cameroncooke/axe) ·
[android-emulator-runner](https://github.com/ReactiveCircus/android-emulator-runner)
