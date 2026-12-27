<div align="center">

<img src="assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

[العربية](README.md) · **English**

**Younes Elhafili's AI testers**

Built on [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) by Pierre Raffalli, under the [MIT](LICENSE) license.

[<img src="assets/testers-20-en.gif" alt="20 phones test the same app, and each tester writes down the mistakes it finds" width="800">](assets/testers-20-en.mp4)

[Watch the video with sound, 32 seconds](assets/testers-20-en.mp4). The app and the mistakes in it are a made-up example. A run starts with two testers, and [you can raise that](#what-it-uses).

</div>

## What it is

Each tester is Claude on a virtual Android phone on GitHub. It plays one person, uses your app, and writes down the problems it finds, with screenshots. You then get one report, with the worst problem first. The report itself is written in Moroccan Arabic (Darija).

- **salma:** phone in Arabic with large text, Android 14, held upright.
- **mehdi:** small phone in French, Android 10, always on its side.

All the original testers are still in [personas.json](personas.json).

## First time on Windows

You need [Git](https://git-scm.com), [GitHub CLI](https://cli.github.com), Python and Claude Code. Open PowerShell and run these one by one:

```powershell
gh auth login
gh repo clone mobile-agent-testers
cd mobile-agent-testers
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

The setup asks for two keys and stores them in GitHub Secrets. They don't show on the screen:

1. **Claude:** run `claude setup-token` in another PowerShell window and paste the token it gives you.
2. **The app's code:** a GitHub token that can only read the app's repository. The setup shows you how to create it.

Don't give these keys to anyone, and don't paste them into any chat.

## Each run

```powershell
gh workflow run agent-testers.yml
gh run watch
powershell -ExecutionPolicy Bypass -File .\rapport.ps1
```

The first line starts two testers on AnyLens, and the last one opens the report once they finish. Look at a problem's screenshot before you fix it, because AI can be wrong.

## What it uses

- **Claude:** each tester uses your plan and stops at `$1` of usage. To change that: `gh variable set MAX_BUDGET_USD --body 2`
- **Number of testers:** two a run. If you ask for more, the run stops before it starts. To change that: `gh variable set MAX_TESTERS --body 4`
- **GitHub:** in a private repository, the minutes count against your account's free allowance.
- **iPhone:** off, because Mac minutes are expensive.

## Testing another app

1. Copy the folder `apps/anylens` to a new one, such as `apps/myapp`, and keep only `app.json` in it.
2. In `app.json`, change the repository (`source_repo`) and the `app_id`, and remove `android_build` and `apk_path`. Flutter, React Native, Expo and Kotlin apps are built automatically.
3. Set `brief` to `AGENT_BRIEF.md`, or write a brief for your app in `briefs/`.
4. If the repository is private, add it to the token that reads the code.

```powershell
gh workflow run agent-testers.yml -f app=myapp
```

## What changed from the original

- Moroccan testers, in Arabic and French.
- A cap on the number of testers, a smaller usage cap, and iPhone off.
- Settings for each app in `apps/`.
- A report in Moroccan Arabic: `scripts/rapport.py` and `rapport.ps1`.
- AnyLens is tested together with its PC app, because most of its screens stay closed without it.
- Testers can also handle apps that draw their own screen.

The full documentation is in [docs](docs/configuration.md) and in the [original project](https://github.com/pierridotite/mobile-agent-testers).

## License

[MIT](LICENSE). Original project: Copyright (c) 2026 Pierre Raffalli. Changes: Copyright (c) 2026 Younes Elhafili.
