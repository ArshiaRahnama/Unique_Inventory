# Unique_inventory — بررسی و اصلاحات

## «کپی سانس» — وضعیت واقعی
- UI (`ui/assets/index.js` و `style.css`) **بایت‌به‌بایت همان** `sun-inventory-hud` سانس است؛ در `index.html` فقط `<title>` فرق دارد.
- ۱۱ فایل Lua کلاینت/ماژول عیناً همان سانس‌اند و ۷ تا با تغییرِ کم (اسم export‌ها، چند فیکس).
- سمت **سرور** سانس (`sunset_inventory`) در ریپو فقط یک fxmanifest خالی است؛ پس سرورِ Unique_inventory بازنویسیِ خودتان است و چیزی برای «کپی» نبود. باگ‌ها همان‌جا بودند.

## باگ‌های امنیتی که درست شد
1. **نشت کامل اینونتوری/پول/موقعیت همه‌ی بازیکن‌ها**: UI جستجو از `esx:getOtherPlayerData` (essentialmode) استفاده می‌کرد که هیچ چکی ندارد و `Unique_inventory:getSearchData` (که قوانین جاب/کاف/فاصله دارد) هرگز صدا زده نمی‌شد. حالا کلاینت از `getSearchData` استفاده می‌کند.
   ⚠️ خودِ callback در `[BASE]/essentialmode/server/main.lua` هنوز باز است (هر کلاینتِ دستکاری‌شده مستقیم صدایش می‌زند). من به BASE دست نزدم؛ پیشنهاد: اولش اضافه کن
   `if source ~= target and not exports['Unique_inventory']:CanSearchPlayer(source, target) then return cb({inventory={},loadout={},money=0,job={}}) end`
2. **برداشتن آیتم از فرد جستجوشده کار نمی‌کرد**: `core:confiscatePlayerItem` هیچ هندلری نداشت. حالا سرور آن را با همان قوانین (پلیس + کاف / گنگ + دست‌بالا / ادمین on-duty، فاصله، هم‌باکت، نظامی فقط توسط نظامی) اجرا می‌کند و سقف وزن/لیمیت را رعایت می‌کند.
3. **ظرفیت صندوق را کلاینت تعیین می‌کرد**: سرور هر `maxWeight` تا ۱۰۰۰ کیلو را می‌پذیرفت (موتور ۵ کیلویی هم ۱۰۰۰ کیلو جا می‌کرد). حالا سرور سقف را از `configTrunk` (مدل) و نوع وسیله حساب می‌کند. `set unique_inv_trunk_strict 0` رفتار قدیمی را برمی‌گرداند.
4. **آیتم‌های soulbound فقط سمت UI بلاک بودند** (`WEAPON_KATANA`، `customtoken`، ...): حالا سرور (فایل جدید `server/blocked.lua`) در give / drop / صندوق / لوت / آرموری هم رد می‌کند.
5. **دادن آیتم و باز کردن صندوق بین worldهای مختلف** (ایونت‌ها) ممکن بود → چک routing bucket.

## باگ‌های منطقی
6. `citizen:cuffstatus` با target نامعتبر خطا می‌داد.
7. کال‌بک‌هایی که کلاینت `Await` می‌کند ولی هیچ سروری نداشت (`inventory-bag:getInventory`، `inventory:getOfflinePlayerInventory`) → ترد کلاینت برای همیشه هنگ می‌کرد؛ حالا جواب خالی می‌دهند.
8. ردیف‌های `public-*` در `unique_stash` بعد از هر ری‌استارت یتیم می‌ماندند و جدول بزرگ می‌شد → ۱۵ ثانیه بعد از استارت پاک می‌شوند.
9. گنگ‌ها که با «دست بالا» جستجو می‌کردند: سرور نمی‌توانست آن را ببیند → `client/handsup_state.lua` وضعیت را در state bag می‌گذارد.

## هنوز پیاده‌سازی نشده (بررسی شد، دست نزدم)
- **سیستم کیف** (`kif_*`/`kool*`): سمت سرور ندارد (`inventory-bag:get/put/updateSlot`).
- **پنل ادمینِ آفلاین/آنلاین** (`inventory:admin:get/put`) و **trade** (`trade:*`): سرور ندارند / به `Unique_utils` وابسته‌اند.
- آرموری جاب/گنگ **چک فاصله ندارد** (مختصات لاکرها سمت سرور نیست)؛ فقط عضویت جاب/گنگ چک می‌شود.
- سایش اسلحه را کلاینت گزارش می‌دهد؛ کلاینت دستکاری‌شده می‌تواند گزارش ندهد.
- `unique_utils`، `Unique_jobs`، `Unique_robbery`، `Unique_animmenu` در ریپو نیستند و با stub (`client/00_compat.lua`) جایگزین شده‌اند.

## تست
۴۱ فایل Lua سینتکس‌چک شد؛ منطق Search/Confiscate با یک harness (نیتیوهای فیک) ۱۶ سناریو داشت و همه پاس شد. داخل سرور واقعی تست نشده.
