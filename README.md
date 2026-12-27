<div align="center">

<img src="assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

**المختبرين AI ديال Younes Elhafili**

مبني على [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) ديال Pierre Raffalli، برخصة [MIT](LICENSE).

[<img src="assets/testers-20.gif" alt="20 تيليفون كيجربو نفس التطبيق، وكل مختبر كيكتب الأغلاط اللي لقا" width="800">](assets/testers-20.mp4)

[الفيديو بالصوت، 32 ثانية](assets/testers-20.mp4). التطبيق والأغلاط اللي فيه غير مثال مخترع. التجربة كتبدا بجوج مختبرين، و[كتقدر تزيد](#شحال-كيستهلك).

</div>

<div dir="rtl">

## شنو هو

كل مختبر هو Claude ف تيليفون Android وهمي على GitHub. كيلعب دور واحد من الناس، كيستعمل التطبيق ديالك، وكيكتب المشاكل اللي لقا بالتصاور. التقرير كيوصلك بالدارجة، وأخطر مشكل هو الأول.

- **salma:** تيليفون بالعربية وبخط كبير، Android 14، شاداه واقف.
- **mehdi:** تيليفون صغير بالفرنسية، Android 10، ديما على الجنب.

المختبرين الأصليين باقيين كاملين ف [personas.json](personas.json).

## أول مرة ف Windows

خاصك [Git](https://git-scm.com) و[GitHub CLI](https://cli.github.com) وPython وClaude Code. حل PowerShell ولصق هادو، واحد بواحد:

</div>

```powershell
gh auth login
gh repo clone mobile-agent-testers
cd mobile-agent-testers
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

<div dir="rtl">

الـ setup كيسولك على جوج مفاتيح، وكيحطهم ف الـ secrets ديال GitHub. ما كيبانوش ف الشاشة:

1. **Claude:** خدم `claude setup-token` ف PowerShell آخر، ولصق الـ token اللي عطاك.
2. **الكود ديال التطبيق:** token ديال GitHub كيقرا غير الـ repo ديال التطبيق. الـ setup كيوريك كيفاش تصاوبو.

ما تعطيش هاد المفاتيح لحتى واحد، وما تلصقهمش ف شي chat.

## كل تجربة

</div>

```powershell
gh workflow run agent-testers.yml
gh run watch
powershell -ExecutionPolicy Bypass -File .\rapport.ps1
```

<div dir="rtl">

السطر الأول كيشغل جوج مختبرين على AnyLens، والأخير كيفتح التقرير ملي يساليو. قبل ما تصلح شي مشكل، شوف التصويرة ديالو: AI كيقدر يغلط.

## شحال كيستهلك

- **Claude:** كل مختبر كيستعمل الاشتراك ديالك، وكيوقف ف `$1` ديال الاستعمال. باش تبدلها: `gh variable set MAX_BUDGET_USD --body 2`
- **عدد المختبرين:** جوج ف كل تجربة، وأكثر من هادشي كيوقف قبل ما يبدا. باش تبدلها: `gh variable set MAX_TESTERS --body 4`
- **GitHub:** ف repo private، الدقائق كيتحسبو من الحصة المجانية ديال الحساب ديالك.
- **iPhone:** طافي، حيت الدقائق ديال Mac غاليين.

## تطبيق آخر ديالك

1. نسخ الدوسي `apps/anylens` لدوسي جديد، مثلا `apps/myapp`، وخلي فيه غير `app.json`.
2. بدل ف `app.json` الـ repo (`source_repo`) والـ `app_id`، وحيد `android_build` و`apk_path`. Flutter وReact Native وExpo وKotlin كيتبناو بوحدهم.
3. ف `brief` دير `AGENT_BRIEF.md`، ولا كتب شرح خاص بالتطبيق ف `briefs/`.
4. إلا كان الـ repo private، زيدو للـ token اللي كيقرا الكود.

</div>

```powershell
gh workflow run agent-testers.yml -f app=myapp
```

<div dir="rtl">

## شنو تبدل على الأصل

- مختبرين مغاربة، بالعربية والفرنسية.
- حد ديال المختبرين وحد أصغر ديال الاستعمال، وiPhone طافي.
- إعداد لكل تطبيق ف `apps/`.
- التقرير بالدارجة: `scripts/rapport.py` و`rapport.ps1`.
- AnyLens كيتجرب مع تطبيق الـ PC ديالو، حيت بلا بيه أغلب الشاشات مسدودين.
- المختبر كيفهم حتى التطبيقات اللي كترسم الشاشة ديالها بوحدها.

الشرح الكامل بالإنجليزية ف [docs](docs/configuration.md) وف [المشروع الأصلي](https://github.com/pierridotite/mobile-agent-testers).

## الرخصة

[MIT](LICENSE). المشروع الأصلي: Copyright (c) 2026 Pierre Raffalli. التعديلات: Copyright (c) 2026 Younes Elhafili.

</div>
