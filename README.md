<div align="center">

<img src="assets/logo.svg" alt="" width="96" height="96">

# mobile-agent-testers

**العربية** · [English](README.en.md)

**مختبِرو Younes Elhafili بالذكاء الاصطناعي**

تم تحسين المشروع وتطويره من طرف Younes Elhafili.

[<img src="assets/testers-20-ar.gif" alt="20 هاتفًا تختبر التطبيق نفسه، وكل مختبِر يكتب الأخطاء التي وجدها" width="800">](assets/testers-20-ar.mp4)

[شاهد الفيديو بالصوت، 32 ثانية](assets/testers-20-ar.mp4). التطبيق والأخطاء الظاهرة فيه مثال افتراضي. تبدأ كل تجربة بمختبِرَين، و[يمكنك زيادة العدد](#الاستهلاك).

</div>

<div dir="rtl">

## طريقة التثبيت

تحتاج إلى:

- **حساب على GitHub:** الهواتف تعمل هناك.
- **وصول إلى Claude:** اشتراك مدفوع مع [Claude Code](https://claude.com/claude-code)، أو مفتاح API من [Claude Console](https://platform.claude.com).
- **تطبيق Android** شيفرته على GitHub. تُبنى تطبيقات Flutter وReact Native وExpo وKotlin تلقائيًا، و[غيرها يحتاج إلى أمر بناء](docs/configuration.md).
- **على حاسوبك:** [Git](https://git-scm.com) و[GitHub CLI](https://cli.github.com) و[Python](https://www.python.org).

على Windows، يمكن تثبيت الثلاثة الأخيرة من PowerShell. افتح نافذة جديدة بعد التثبيت:

</div>

```powershell
winget install --id Git.Git
winget install --id GitHub.cli
winget install --id Python.Python.3.13
```

<div dir="rtl">

**1. سجّل الدخول إلى GitHub.** اختر HTTPS عندما يسألك:

</div>

```bash
gh auth login
```

<div dir="rtl">

**2. أنشئ نسختك الخاصة**، واسمها هنا `my-testers`:

</div>

```bash
git clone https://github.com/youneselhafili/mobile-agent-testers.git my-testers
cd my-testers
git remote remove origin
gh repo create my-testers --private --source . --push
```

<div dir="rtl">

**3. حدّد تطبيقك.** افتح الملف `apps/myapp/app.json` في محرر نصوص وغيّر هذين السطرين. `app_id` هو اسم حزمة Android لتطبيقك:

</div>

```json
"source_repo": "your-name/your-app",
"app_id": "com.example.yourapp",
```

<div dir="rtl">

**4. شغّل الإعداد.** على Windows:

</div>

```powershell
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

<div dir="rtl">

على Mac أو Linux:

</div>

```bash
./setup.sh
```

<div dir="rtl">

يطلب منك الوصول إلى Claude. إذا كان لديك اشتراك، فنفّذ `claude setup-token` في نافذة ثانية والصق ما تحصل عليه. وإذا كان مستودع تطبيقك خاصًا، فسيطلب أيضًا رمزًا من GitHub يقرأ ذلك المستودع فقط، ويشرح لك طريقة إنشائه. يُحفظ الاثنان مباشرة في GitHub Secrets.

> [!WARNING]
> الصق الرمز أو المفتاح في المكان الذي يطلبه الإعداد فقط. لا تضعه أبدًا في ملف أو issue أو محادثة.

**5. شغّل مختبِرَين**، وتابعهما حتى ينتهيا:

</div>

```bash
gh workflow run agent-testers.yml
gh run watch
```

<div dir="rtl">

**6. افتح التقرير.** على Windows:

</div>

```powershell
powershell -ExecutionPolicy Bypass -File .\rapport.ps1
```

<div dir="rtl">

على Mac أو Linux:

</div>

```bash
bash scripts/collect.sh $(gh run list --workflow agent-testers.yml -L 1 --json databaseId -q '.[0].databaseId')
```

<div dir="rtl">

تجد النتائج في `runs/`، داخل مجلد يحمل رقم التجربة: `RAPPORT.html` بالدارجة المغربية مع الصور، و`SUMMARY.md` بالإنجليزية. انظر إلى صورة كل مشكلة قبل إصلاحها، فقد يخطئ الذكاء الاصطناعي.

## ما هذا المشروع؟

كل مختبِر هو Claude على هاتف Android افتراضي في GitHub. يؤدي دور شخص معيّن، ويستعمل تطبيقك، ثم يكتب المشكلات التي وجدها مع صورها. بعد ذلك يصلك تقرير واحد، وأخطر مشكلة في أعلاه.

- **salma:** هاتف بالعربية وبخط كبير، Android 14، في الوضع العمودي.
- **mehdi:** هاتف صغير بالفرنسية، Android 10، في الوضع الأفقي دائمًا.

تجد أشخاصًا آخرين ولغات أخرى في [personas.json](personas.json). اكتب من تريد منهم في `android_personas` داخل الملف `app.json`.

## الاستهلاك

- **Claude:** يستعمل كل مختبِر اشتراكك أو مفتاحك، ويتوقف عند `$1` من الاستعمال، أي نحو `$2` كحد أقصى لمختبِرَين. لتغيير الحد: `gh variable set MAX_BUDGET_USD --body 2`
- **عدد المختبِرين:** اثنان في كل تجربة، وإن طلبت أكثر من ذلك تتوقف التجربة قبل أن تبدأ. لتغيير العدد: `gh variable set MAX_TESTERS --body 4`
- **GitHub:** النسخة الخاصة تستعمل دقائق Actions من حسابك: مدة بناء تطبيقك، ثم نحو 20 دقيقة لكل هاتف. في النسخة العمومية هذه الدقائق مجانية، لكن يمكن لأي شخص قراءة سجل التجربة. أما التطبيق والصور والتقارير فمشفّرة هناك، والمفتاح على حاسوبك وحده.
- **iPhone:** غير مفعّل، لأن دقائق أجهزة Mac مكلفة.

## أكثر من تطبيق

انسخ المجلد `apps/myapp` إلى مجلد جديد، مثل `apps/shop`، وغيّر الملف `app.json` الذي فيه. ثم شغّل الإعداد مرة أخرى بهذا الاسم: `.\setup.ps1 -App shop` أو `./setup.sh shop`. وإذا كان لدى الإعداد رمز سابق لتطبيق خاص، ف[أضف إليه المستودع الجديد](https://github.com/settings/personal-access-tokens). بعد ذلك:

</div>

```bash
gh workflow run agent-testers.yml -f app=shop
```

<div dir="rtl">

## ما الذي تغيّر عن المشروع الأصلي؟

- مختبِران مغربيان، بالعربية والفرنسية.
- حد لعدد المختبِرين، وحد أصغر للاستهلاك، وiPhone غير مفعّل.
- إعدادات لكل تطبيق في `apps/`.
- تقرير بالدارجة المغربية: `scripts/rapport.py` و`rapport.ps1`.
- يمكن تشغيل برنامج مرافق للتطبيق بجانب الهاتف.
- يفهم المختبِر أيضًا التطبيقات التي ترسم شاشتها بنفسها.

الشرح الكامل بالإنجليزية في [docs](docs/configuration.md).

## الرخصة

رخصة MIT. أسطر حقوق النشر في ملف [LICENSE](LICENSE).

</div>
