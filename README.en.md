<div align="center">

<img src="assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

[العربية](README.md) · **English**

**Younes Elhafili's AI testers**

Improved and developed further by Younes Elhafili.

[<img src="assets/testers-20-en.gif" alt="20 phones test the same app, and each tester writes down the mistakes it finds" width="800">](assets/testers-20-en.mp4)

[Watch the video with sound, 32 seconds](assets/testers-20-en.mp4). The app and the mistakes in it are a made-up example. A run starts with two testers, and [you can raise that](#what-a-run-costs).

</div>

## How to install

You need:

- **A GitHub account.** The phones run there.
- **Access to Claude:** a paid Claude plan with [Claude Code](https://claude.com/claude-code), or an API key from the [Claude Console](https://platform.claude.com).
- **An Android app** whose code is on GitHub. Flutter, React Native, Expo and Kotlin apps are built automatically, and [others need a build command](docs/configuration.md).
- **On your computer:** [Git](https://git-scm.com), [GitHub CLI](https://cli.github.com) and [Python](https://www.python.org).

On Windows, PowerShell can install the last three. Open a new window after it:

```powershell
winget install --id Git.Git
winget install --id GitHub.cli
winget install --id Python.Python.3.13
```

**1. Sign in to GitHub.** Choose HTTPS when it asks:

```bash
gh auth login
```

**2. Make your own private copy**, called `my-testers` here:

```bash
git clone https://github.com/youneselhafili/mobile-agent-testers.git my-testers
cd my-testers
git remote remove origin
gh repo create my-testers --private --source . --push
```

**3. Name your app.** Open `apps/myapp/app.json` in a text editor and change these two lines. `app_id` is the Android package of your app:

```json
"source_repo": "your-name/your-app",
"app_id": "com.example.yourapp",
```

**4. Run the setup.** On Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

On Mac or Linux:

```bash
./setup.sh
```

It asks for your Claude access. With a plan, run `claude setup-token` in a second window and paste what it gives you. If your app's repository is private, it also asks for a GitHub token that can only read that repository, and shows you how to make one. Both go straight to GitHub Secrets.

> [!WARNING]
> Paste a token or key only where the setup asks for it. Never put one in a file, an issue or a chat.

**5. Start two testers**, and follow them until they finish:

```bash
gh workflow run agent-testers.yml
gh run watch
```

**6. Open the report.** On Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\rapport.ps1
```

On Mac or Linux:

```bash
bash scripts/collect.sh $(gh run list --workflow agent-testers.yml -L 1 --json databaseId -q '.[0].databaseId')
```

The results are in `runs/`, in a folder with the number of the run: `SUMMARY.md` in English, and `RAPPORT.html` in Moroccan Arabic with the screenshots. Look at a problem's screenshot before you fix it, because AI can be wrong.

## What it is

Each tester is Claude on a virtual Android phone on GitHub. It plays one person, uses your app, and writes down the problems it finds, with screenshots. You then get one report, with the worst problem first.

- **salma:** phone in Arabic with large text, Android 14, held upright.
- **mehdi:** small phone in French, Android 10, always on its side.

Other people and languages are in [personas.json](personas.json). Put the ones you want in `android_personas`, in your `app.json`.

## What a run costs

- **Claude:** each tester uses your plan or key and stops at `$1` of usage, so two testers use about `$2` at most. To change that: `gh variable set MAX_BUDGET_USD --body 2`
- **Number of testers:** two a run. If you ask for more, the run stops before it starts. To change that: `gh variable set MAX_TESTERS --body 4`
- **GitHub:** a private copy uses the Actions minutes of your account: the build of your app, plus about 20 minutes for each phone. In a public copy these minutes are free, but anyone can read the run's log. The app, screenshots and reports are encrypted there, and only your computer has the key.
- **iPhone:** off, because Mac minutes are expensive.

## More than one app

Copy the folder `apps/myapp` to a new one, such as `apps/shop`, and change its `app.json`. Run the setup again with that name, `.\setup.ps1 -App shop` or `./setup.sh shop`. If the setup already has a token for a private app, [add the new repository to it](https://github.com/settings/personal-access-tokens). Then:

```bash
gh workflow run agent-testers.yml -f app=shop
```

## What changed from the original

- Moroccan testers, in Arabic and French.
- A cap on the number of testers, a smaller usage cap, and iPhone off.
- Settings for each app in `apps/`.
- A report in Moroccan Arabic: `scripts/rapport.py` and `rapport.ps1`.
- An app can have a companion program, started beside the phone.
- Testers can also handle apps that draw their own screen.

The full documentation is in [docs](docs/configuration.md).

## License

MIT. The copyright lines are in [LICENSE](LICENSE).
