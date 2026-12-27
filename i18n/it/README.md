<div align="center">

<img src="../../assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

**20 tester IA su 20 telefoni diversi, in parallelo, sui runner gratuiti di GitHub.**

[![Tests](https://github.com/youneselhafili/mobile-agent-testers/actions/workflows/tests.yml/badge.svg)](https://github.com/youneselhafili/mobile-agent-testers/actions/workflows/tests.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](../../LICENSE)
![iOS + Android](https://img.shields.io/badge/platforms-iOS%20%2B%20Android-blue)
![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-orange)

**[Esempi](docs/examples.md)** · **[Confronto](../../docs/compare.md)** · **[FAQ](docs/faq.md)** · **[Personas](../../personas.json)** · **[Contribuire](../../CONTRIBUTING.md)**

<sub>[English](../../README.md) · [简体中文](../zh-CN/README.md) · [日本語](../ja/README.md) · [Español](../es/README.md) · [Português](../pt-BR/README.md) · [Tiếng Việt](../vi/README.md) · [Türkçe](../tr/README.md) · [Deutsch](../de/README.md) · [हिन्दी](../hi/README.md) · [한국어](../ko/README.md) · [العربية](../ar/README.md) · [Русский](../ru/README.md) · [Bahasa Indonesia](../id/README.md) · Italiano · [Svenska](../sv/README.md) · [Polski](../pl/README.md) · [Shqip](../sq/README.md) · [繁體中文](../zh-TW/README.md) · [मराठी](../mr/README.md)</sub>

<sub>Questa pagina è tradotta dall'inglese e può essere leggermente indietro; la fonte autorevole è [README.md](../../README.md).</sub>

</div>

<p align="center"><a href="../../assets/launch-video.mp4"><img src="../../assets/launch-video.gif" alt="Video di lancio, 26 secondi. Prima, registrazioni schermo reali di 20 tester IA che usano LocalSend allo stesso tempo: 10 emulatori Android e 10 Simulatori iOS in 14 lingue, ogni telefono mostra quanti problemi ha segnalato, 103 in totale. Poi la mappa dell'app demo nel dashboard: ogni schermata, una corsia colorata per tester, un bug trasformato in un test, e un percorso riprodotto senza modello. Apre il video con audio." width="100%"></a><br>
<sub>I telefoni sono registrazioni schermo reali della run di LocalSend; la mappa è il dashboard sulla <a href="../../demo-app/">app demo</a>. <a href="../../assets/launch-video.mp4">Video con audio (MP4)</a> · <a href="../../assets/localsend-20.mp4">I 20 telefoni, registrazione completa</a> · <a href="../../docs/runs/localsend-20.md">La run, dispositivo per dispositivo</a></sub></p>

**In breve.** Nessuno script di test da scrivere. Ogni tester è un agente Claude Code con il proprio Simulatore
iOS o emulatore Android su GitHub Actions. Interpreta una persona (iPhone SE in
svedese alla dimensione del testo più grande, Pixel 7 al 200%, iPad in tedesco, arabo
da destra a sinistra...), usa la tua app come un nuovo utente (o percorre la funzione
che gli indichi) e scrive un bug report con screenshot. Flutter, React Native, Expo, Kotlin e Swift nativi, Kotlin
Multiplatform, Capacitor e .NET MAUI.

**Cosa non è.** Non sostituisce i test E2E di pagamenti, login o integrità dei dati: le esecuzioni degli agenti non sono deterministiche e un risultato può essere sbagliato, quindi tienile non bloccanti. Non garantisce la copertura, non è un test di prestazioni o di sicurezza della tua app e richiede manutenzione: i brief e le tracce salvate seguono la tua app. [docs/scope.md](../../docs/scope.md)

## Avvio rapido

```bash
gh repo clone youneselhafili/mobile-agent-testers my-testers
cd my-testers && ./setup.sh           # coppia di chiavi + secret + token Claude (Windows: .\setup.ps1)
gh workflow run agent-testers.yml     # demo: 2 tester Android + 2 iOS, ~20 min
bash scripts/collect.sh <run id>      # decifra i report, scrive runs/<id>/SUMMARY.md
```

Poi sulla tua app:

```bash
gh workflow run agent-testers.yml -f source_repo=you/app -f app_id=com.you.app \
  -f android_personas=anna,malik -f ios_personas=clara,jonas
```

Oppure lascia che sia Claude a configurare tutto: `/plugin marketplace add youneselhafili/mobile-agent-testers`, poi `/plugin install mobile-agent-testers@mobile-agent-testers`.

Ogni input (build, brief, bug report, modelli più economici, argomenti di build, video) e i framework supportati: [docs/configuration.md](docs/configuration.md).

<details>
<summary>Cosa trova la run demo</summary>

L'app demo ha [11 bug deliberati](../../demo-app/BUGS.md). In [una run](../../docs/runs/), i 4 tester demo ne hanno trovati 9 (da 2 a 7 minuti per agente, circa 21 minuti per l'intera run, build incluse), più problemi reali che nessuno aveva piantato (un pulsante sotto la barra di navigazione Android, nessun dato conservato dopo un riavvio). Uso del modello: 0,87 $ per i 4.

</details>

## Costi, tempi e limiti

Misurato sui 30 agenti Sonnet delle due più grandi esecuzioni pubblicate ([LocalSend](../../docs/runs/localsend-20.md), [AnkiDroid](../../docs/runs/ankidroid-10.md)), contando ogni agente:

- **Uso del modello per telefono:** mediana 0,27 $, 90° percentile 0,48 $, massimo 0,56 $. Dai tagli di cache e strumenti di dicembre, gli stessi agenti di LocalSend costano 0,14 $ ciascuno ([pagina dei costi](../../docs/runs/cost-2026-12.md)). Con un abbonamento Claude conta invece sull'uso del tuo piano.
- **Tempo dell'agente per telefono:** mediana 4 minuti, 90° percentile 8 minuti, più la build e l'avvio di ogni dispositivo. I runner di GitHub sono gratuiti per i repo pubblici; in un repo privato i minuti macOS contano dieci volte.
- **Regole di arresto:** al massimo 3 $ e 400 turni per agente, niente altri screenshot dopo 12 di fila senza novità, 120 minuti per job, e gli host di `block_hosts` bloccati dentro il telefono. Un'esecuzione avvisa soltanto, a meno che tu scelga che cosa la rende rossa ([docs/ci.md](../../docs/ci.md)).
- **Esecuzioni ripetute:** le stesse 10 persona, lanciate due volte, sono costate 2,19 $ e 2,08 $; i percorsi salvati, rieseguiti su una build invariata, hanno dato ciò che avevano registrato 137 volte su 140; segnalazioni venute dalla configurazione del test e non dall'app: 4 su 103 su LocalSend, 17 su 83 su AnkiDroid. Se due esecuzioni trovano gli stessi bug non è ancora misurato. Ogni numero con la sua esecuzione: [il registro di affidabilità](../../docs/reliability.md) (in inglese).

Cosa si rompe più spesso, e come ogni caso compare nella pagina dell'esecuzione invece di passare in silenzio: [docs/failure-modes.md](../../docs/failure-modes.md). Rieseguire il percorso di un agente è sperimentale: 4 su 10 sono passati al primo colpo su LocalSend, 0 su 10 su AnkiDroid, dove li ferma una schermata mostrata solo al primo avvio.

## Sicurezza e dati

L'app sotto test è considerata non affidabile. Ogni agente può usare solo gli strumenti del suo brief (`adb` sul proprio emulatore usa e getta, uno script per gli screenshot, uno per la digitazione) e scrivere solo in `results/`. Report, screenshot e tracce sono cifrati sul runner con la tua chiave pubblica; il log pubblico mostra solo conteggi e stati. Non c'è nessun server e alla tua app non viene aggiunto nulla. Componenti e confini di fiducia: [docs/architecture.md](../../docs/architecture.md). Segnalare una vulnerabilità: [SECURITY.md](../../SECURITY.md).

Lo strumento testa se stesso: 587 test offline su Python 3.9 e 3.13 a ogni push, circa 90 su questi confini (symlink e `..` negli archivi, entità XML, segreti mai sulla riga di comando, gli strumenti consentiti agli agenti). [docs/self-tests.md](../../docs/self-tests.md)

## Adottarlo

1. **In ombra:** lancialo a mano o su pianificazione su una build di release, fuori dalla tua pipeline. Leggi i report e decidi se valgono il costo.
2. **Smistamento:** tieni le persona che hanno trovato problemi reali, scrivi un brief per le funzioni chiave e trasforma i risultati confermati in issue ([scripts/draft_issues.py](../../scripts/draft_issues.py)).
3. **Compilare e rieseguire** (Android, sperimentale): un bug da tenere diventa un flusso [Maestro](https://maestro.dev) che si riesegue senza modello ([docs/replay.md](../../docs/replay.md)).

Versioni supportate (Python, livelli API dell'emulatore, iOS, Xcode, Maestro, Playwright, Claude Code) e come aggiornare: [docs/support.md](../../docs/support.md). Per rimuoverlo, cancella il repo e i suoi segreti; report, risultati e flussi compilati restano leggibili senza lo strumento ([costo di uscita](../../docs/support.md#exit-cost)).

## Cosa fa

Ogni persona esplora la tua app come un nuovo utente e segnala cosa si mette in mezzo, con screenshot numerati. Una run può anche seguire una funzione dall'inizio alla fine, riprodurre un bug report, scrivere un report di miglioramento, confrontare due versioni o testare un sito web su telefoni. Un uso per run, impostato con gli input sopra.

<details>
<summary>I sei usi, uno per uno</summary>

| Uso | Cosa ottieni |
|---|---|
| **Esplorare come nuovi utenti** (predefinito) | Ogni persona cerca di raggiungere il proprio obiettivo e segnala cosa si mette in mezzo, con screenshot numerati. |
| **Percorrere una funzione dall'inizio alla fine** | Il tuo brief manda ogni agente attraverso un intero meccanismo: tocchi, swipe, digitazione, riavvii, deep link. Il [brief di AnkiDroid](../../briefs/ankidroid.md) ha trovato il campo Retro di una nuova carta nascosto dietro la tastiera. |
| **Riprodurre un bug report** | Ogni telefono risponde sì, no o non chiaro, con screenshot ([brief](../../briefs/reproduce.md)). |
| **Ottenere un report di miglioramento** | Dove ogni persona ha esitato, cosa si aspettava, cosa cambiare per primo ([brief](../../briefs/improve.md)). |
| **Confrontare due versioni** | Le stesse persona su due branch o build, poi una tabella di obiettivi, punteggi e problemi ([come](../../docs/compare-versions.md)). |
| **Testare un sito web su telefoni** | Le stesse persona nel browser di un telefono, su qualsiasi sito o web app. Gira su runner Linux gratuiti ([configurazione](docs/configuration.md)). |

</details>

Funziona qualsiasi modello compatibile con Anthropic, da Claude Haiku a OpenRouter, DeepSeek, Kimi, GLM, MiniMax o Qwen; i risultati valgono quanto la lettura degli screenshot da parte del modello ([docs/cheaper-models.md](../../docs/cheaper-models.md)). Maestro o Appium eseguono i test che scrivi tu; questi agenti cercano ciò a cui nessuno aveva pensato di testare ([confronto](../../docs/compare.md)).

## Ogni schermata su un'unica mappa

<img src="../../assets/dashboard.png" alt="La mappa di LocalSend: ogni schermata come una card, letta da sinistra a destra a partire dal lancio, una linea colorata per ogni tester, linee tratteggiate dove è passato solo il robot, una panoramica a destra" width="100%">

Ogni schermata raggiunta dai tester, con il percorso di ciascuno nel proprio colore e una mappa di calore di dove hanno toccato. Scegli un dispositivo nel menu Device per vedere le schermate nella sua forma (telefono o tablet) e con la sua mappa di calore. Commenta una schermata, o trasforma ciò che non va in un controllo.

Sulla tua run: `python3 scripts/dashboard.py runs/<id>`. Gira sul tuo computer e i risultati non lo lasciano mai ([docs/dashboard.md](../../docs/dashboard.md)).

## Ogni bug diventa un test

Un tester che trova un bug ha percorso una strada che nessuno script avrebbe scritto. Ogni tester Android conserva quel percorso come trace, con ogni tocco nominato in base all'elemento sotto il dito. Con `-f replay_path=true`, il percorso viene riprodotto sullo stesso telefono subito dopo l'agente, senza modello. Un controllo aggiunto sulla mappa rende il bug parte del test: il replay dice `bug` finché è presente e `fixed` quando sparisce ([docs/replay.md](../../docs/replay.md)).

## Run reali

App open source, senza nulla piantato. Su [LocalSend](https://github.com/localsend/localsend) (Flutter, 100 mila stelle), 20 telefoni in 14 lingue hanno trovato 46 bug distinti in 69 minuti, per 4,62 $ di uso del modello. Uno è un bloccante: su un iPhone SE in svedese alla dimensione del testo più grande, non puoi inviare un messaggio di testo per niente.

<details>
<summary>Le tre run: LocalSend, AnkiDroid, l'esempio di animazioni di Flutter</summary>

| App | Telefoni | Cosa hanno trovato gli agenti | Tempo, uso del modello |
|---|---|---|---|
| [LocalSend](https://github.com/localsend/localsend) (Flutter, 100 mila stelle) | 20: 10 Android, 10 iOS, 14 lingue | 46 bug distinti, 1 bloccante: su un iPhone SE in svedese alla dimensione del testo più grande, non puoi inviare un messaggio di testo per niente | 69 min, 4,62 $ |
| [AnkiDroid](https://github.com/ankidroid/Anki-Android) (Kotlin, 12 mila stelle, APK della release) | 10 Android | 43 problemi distinti, tra cui pulsanti di risposta tagliati a metà al 200% del font e "Get started" rimasto in inglese in tre lingue | meno di 10 min, 4,69 $ |
| [Esempio di animazioni di Flutter](https://github.com/flutter/packages/tree/main/packages/animations/example) | 1 Android, 1 iOS | Lo stesso refuso, segnalato da entrambi gli agenti indipendentemente, e un'app che ignora la modalità scura | 19 min, 0,47 $ |

</details>

34 dei 46 bug di LocalSend non avevano nulla a che fare con la dimensione del testo o l'accessibilità: flussi interrotti, errori silenziosi, traduzioni mancanti, layout per tablet. Screenshot, ogni scoperta e i comandi per rieseguirli: [docs/examples.md](docs/examples.md).

## Contribuire

[CONTRIBUTING.md](../../CONTRIBUTING.md)

## Ringraziamenti

[Claude Code](https://docs.claude.com/en/docs/claude-code) ·
[AXe](https://github.com/cameroncooke/axe) ·
[android-emulator-runner](https://github.com/ReactiveCircus/android-emulator-runner)
