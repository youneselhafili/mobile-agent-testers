<div align="center">

<img src="assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

**العربية** · [English](README.en.md)

**مختبِرو Younes Elhafili بالذكاء الاصطناعي**

مبني على مشروع [mobile-agent-testers](https://github.com/pierridotite/mobile-agent-testers) لصاحبه Pierre Raffalli، برخصة [MIT](LICENSE).

[<img src="assets/testers-20-ar.gif" alt="20 هاتفًا تختبر التطبيق نفسه، وكل مختبِر يكتب الأخطاء التي وجدها" width="800">](assets/testers-20-ar.mp4)

[شاهد الفيديو بالصوت، 32 ثانية](assets/testers-20-ar.mp4). التطبيق والأخطاء الظاهرة فيه مثال افتراضي. تبدأ كل تجربة بمختبِرَين، و[يمكنك زيادة العدد](#الاستهلاك).

</div>

<div dir="rtl">

## ما هذا المشروع؟

كل مختبِر هو Claude على هاتف Android افتراضي في GitHub. يؤدي دور شخص معيّن، ويستعمل تطبيقك، ثم يكتب المشكلات التي وجدها مع صورها. بعد ذلك يصلك تقرير واحد، وأخطر مشكلة في أعلاه. نص التقرير مكتوب بالدارجة المغربية.

- **salma:** هاتف بالعربية وبخط كبير، Android 14، في الوضع العمودي.
- **mehdi:** هاتف صغير بالفرنسية، Android 10، في الوضع الأفقي دائمًا.

المختبِرون الأصليون ما زالوا جميعًا في [personas.json](personas.json).

## الإعداد الأول على Windows

تحتاج إلى [Git](https://git-scm.com) و[GitHub CLI](https://cli.github.com) وPython وClaude Code. افتح PowerShell ونفّذ هذه الأوامر واحدًا تلو الآخر:

</div>

```powershell
gh auth login
gh repo clone mobile-agent-testers
cd mobile-agent-testers
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

<div dir="rtl">

يطلب منك الإعداد مفتاحين ويحفظهما في GitHub Secrets، ولا يظهران على الشاشة:

1. **Claude:** نفّذ `claude setup-token` في نافذة PowerShell أخرى، ثم الصق الرمز الذي تحصل عليه.
2. **شيفرة التطبيق:** رمز من GitHub يقرأ مستودع التطبيق فقط. يشرح لك الإعداد طريقة إنشائه.

لا تعطِ هذين المفتاحين لأحد، ولا تلصقهما في أي محادثة.

## تشغيل تجربة

</div>

```powershell
gh workflow run agent-testers.yml
gh run watch
powershell -ExecutionPolicy Bypass -File .\rapport.ps1
```

<div dir="rtl">

يشغّل السطر الأول مختبِرَين على AnyLens، ويفتح السطر الأخير التقرير بعد انتهائهما. انظر إلى صورة كل مشكلة قبل إصلاحها، فقد يخطئ الذكاء الاصطناعي.

## الاستهلاك

- **Claude:** يستعمل كل مختبِر اشتراكك، ويتوقف عند `$1` من الاستعمال. لتغيير الحد: `gh variable set MAX_BUDGET_USD --body 2`
- **عدد المختبِرين:** اثنان في كل تجربة، وإن طلبت أكثر من ذلك تتوقف التجربة قبل أن تبدأ. لتغيير العدد: `gh variable set MAX_TESTERS --body 4`
- **GitHub:** في المستودع الخاص، تُحسب الدقائق من الحصة المجانية لحسابك.
- **iPhone:** غير مفعّل، لأن دقائق أجهزة Mac مكلفة.

## اختبار تطبيق آخر

1. انسخ المجلد `apps/anylens` إلى مجلد جديد، مثل `apps/myapp`، واترك فيه الملف `app.json` فقط.
2. غيّر في `app.json` المستودع (`source_repo`) و`app_id`، واحذف `android_build` و`apk_path`. تُبنى تطبيقات Flutter وReact Native وExpo وKotlin تلقائيًا.
3. اكتب في `brief` القيمة `AGENT_BRIEF.md`، أو اكتب شرحًا خاصًا بتطبيقك في `briefs/`.
4. إذا كان المستودع خاصًا، فأضفه إلى الرمز الذي يقرأ الشيفرة.

</div>

```powershell
gh workflow run agent-testers.yml -f app=myapp
```

<div dir="rtl">

## ما الذي تغيّر عن المشروع الأصلي؟

- مختبِران مغربيان، بالعربية والفرنسية.
- حد لعدد المختبِرين، وحد أصغر للاستهلاك، وiPhone غير مفعّل.
- إعدادات لكل تطبيق في `apps/`.
- تقرير بالدارجة المغربية: `scripts/rapport.py` و`rapport.ps1`.
- يُختبر AnyLens مع تطبيقه على الحاسوب، لأن أغلب شاشاته لا تُفتح من دونه.
- يفهم المختبِر أيضًا التطبيقات التي ترسم شاشتها بنفسها.

الشرح الكامل بالإنجليزية في [docs](docs/configuration.md) وفي [المشروع الأصلي](https://github.com/pierridotite/mobile-agent-testers).

## الرخصة

[MIT](LICENSE). المشروع الأصلي: Copyright (c) 2026 Pierre Raffalli. التعديلات: Copyright (c) 2026 Younes Elhafili.

</div>
