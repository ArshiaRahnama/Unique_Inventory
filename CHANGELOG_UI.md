# تغییرات UI (Unique_inventory)
- فایل جدید `ui/assets/theme.css` (بعد از style.css لود می‌شود؛ در `ui/index.html` لینک شده).
- تم «Obsidian & Gold»: پالت مشکی گرم + طلایی شامپاینی، حذف glow روی همه‌ی متن‌ها (متن فارسی کوچک تار می‌شد)، اعداد tabular.
- پنل‌ها: بلور، لبه‌ی طلایی باریک بالا، سایه‌ی عمیق‌تر؛ اسلات‌ها: hover با بالا آمدن + قاب طلایی، اسلات خالی خط‌چین، بج تعداد خوانا، اسم آیتم بزرگ‌تر.
- تب‌ها، دکمه‌ها، چیپ‌های پایین، تولتیپ، تست‌ها، سرچ، دکمه‌ی استفاده، دایره‌های راهنما یکدست شدند.
- دسترس‌پذیری: focus ring واضح روی همه‌ی کنترل‌ها، scrollbar باریک، `prefers-reduced-motion`.
- باگ چیدمان: ردیف آخر پنل‌ها بریده می‌شد؛ ارتفاع پنل‌ها اصلاح و حداکثر به ارتفاع صفحه محدود شد.
- نکته: چون UI فقط به‌صورت bundle فشرده (minified) در پروژه بود، بازطراحی به‌صورت لایه‌ی CSS انجام شد؛ برای تغییر ساختار (چیدمان/کامپوننت) به سورس React نیاز است.

## نسخه ۳ (پولیش حرفه‌ای)
- وینیت سینمایی پشت پنل‌ها، حلقه‌ی گرادیانی طلایی دور پنل‌ها، براق‌شدن هنگام باز شدن.
- اسلات‌ها: نور پشت آیکن، خط رنگی کمیابی (rarity) پایین، آیکن با سایه و بزرگ‌شدن روی hover، جاروی نور.
- نوار وزن: بخش‌های درخشان با رنگ وضعیت؛ سرچ‌بار بزرگ‌تر با حلقه‌ی فوکوس طلایی؛ دکمه‌ی استفاده و توست‌ها با خط طلایی.

## نسخه ۴ (ریدیزاین HUD تاکتیکال)
- هویت بصری جدید: براکت‌های طلایی چهارگوشه‌ی پنل‌ها، شبکه‌ی بلوپرینت محو، خط اسکن هنگام باز شدن پنل، گوشه‌های تیزتر.
- اسلات‌ها: علامت‌های فنی گوشه (پررنگ‌تر روی hover)، اسلات خالی نقطه‌چین، بج تعداد طلایی (متن تیره، کنتراست بالا).
- تب‌ها به سبک خط‌زیر؛ اعداد (وزن/تعداد) با فونت monospace؛ متن فارسی بدون letter-spacing تا حروف نچسبند.
- رعایت دسترس‌پذیری: focus ring، کنتراست ۴.۵:۱، و `prefers-reduced-motion`.

## v5 — Language switch
- `ui/assets/i18n.js`: runtime translation layer (English default). Settings now has a Language row (English / فارسی); choice saved in localStorage `uinv.lang`; page direction flips LTR/RTL automatically.
- Default theme tokens in the bundle changed to Obsidian & Gold (settings swatches no longer blue); clothing manager purple → accent.
- Not translated: server-side notifications in Lua (~145 Persian lines) and item labels coming from the database.

## v6
- Config.Framework (`auto` / `legacy` / `esx` / `qb`) with adapters in `bridge/`.
- AGPL-3.0-or-later license added.
- All Lua comments removed.
- Hero image text: "FiveM / VMP".
