/* Unique Inventory — runtime i18n layer (English default, Persian optional)
 * The compiled UI bundle contains Persian text only. This script translates the rendered
 * DOM on the fly (text nodes + placeholder/title/aria-label) and adds a language switch
 * to the Settings dialog. The choice is stored in localStorage ("uinv.lang": "en" | "fa").
 * To add/fix a translation: edit DICT / PATTERNS below. Server-supplied item names are not
 * translated here (they come from the database).
 */
(function () {
  'use strict';
  var KEY = 'uinv.lang';
  function getLang() { try { var v = window.localStorage.getItem(KEY); return v === 'fa' ? 'fa' : 'en'; } catch (e) { return 'en'; } }
  function saveLang(v) { try { window.localStorage.setItem(KEY, v); } catch (e) { /* ignore */ } }
  var lang = getLang();

  var DICT = {
    // --- common / buttons ---
    'آماده': 'Ready', 'آماده ✓': 'Ready ✓', 'باشه': 'OK', 'تأیید': 'Confirm', 'لغو': 'Cancel', 'بستن': 'Close',
    'بعدی': 'Next', 'قبلی': 'Back', 'تمام': 'Done', 'رد کردن': 'Skip', 'بازگشت': 'Back', 'حذف': 'Delete',
    'پاک کردن': 'Clear', 'مشاهده': 'View', 'اتصال دوباره': 'Reconnect', 'کپی شد': 'Copied', 'کپی سریال': 'Copy serial',
    'لغو انتخاب': 'Deselect', 'انتخاب همه': 'Select all', 'همه (': 'All (', 'نمایش همه': 'Show all',
    // --- inventory ---
    'اینونتوری': 'Inventory', 'اینونتوری دوم': 'Second inventory', 'جیب': 'Pockets', 'جیب شما': 'Your pockets',
    'وزن': 'Weight', 'وزن جیب': 'Pocket weight', 'آیتم': 'Items', 'آیتم‌ها': 'Items', 'آیتم‌های ': 'Items ', 'آیتم‌های شما': 'Your items',
    ' آیتم انتخاب شد': ' items selected', 'اسلحه': 'Weapons', 'اسلحه‌ها': 'Weapons', 'لباس': 'Clothes', 'لباس‌ها': 'Clothes',
    'ماکت': 'Replica', 'انبار': 'Stash', 'انبار کناری': 'Nearby stash', 'صندوق': 'Chest', 'صندوق (پیش‌نمایش)': 'Chest (preview)',
    'صندوق ماشین': 'Vehicle trunk', 'کمد لباس': 'Wardrobe', 'کیف': 'Bag', 'رهگذر': 'Passer-by',
    'جستجو': 'Search', 'جستجو در آیتم‌ها…': 'Search items…', 'جستجوی سریع': 'Quick search',
    'آیتمی نیست': 'No items', 'اسلحه‌ای نیست': 'No weapons', 'نتیجه‌ای نیست': 'No results', 'نتیجه‌ای پیدا نشد': 'No results found',
    'چیزی برای نمایش نیست': 'Nothing to show', 'چیزی برای انتقال نمانده': 'Nothing left to transfer',
    'آیتمی برای این بخش نداری': "You don't have any items for this section",
    'اسلحه‌ای با این ضمائم نیست': 'No weapon with these attachments',
    'آیتم رو از اینونتوری بکش اینجا': 'Drag an item from your inventory here',
    'اسلحه سبک': 'Light weapon', 'اسلحه ماکت': 'Replica weapon', 'جای اسلحه‌ها': 'Weapon slots', 'خانه‌های ماکت': 'Replica slots',
    'انتقال': 'Transfer', 'انتقال گروهی': 'Bulk transfer', 'تعداد انتقال': 'Transfer amount', 'تعداد': 'Quantity',
    'در حال انتقال…': 'Transferring…', 'جابه‌جایی سریع': 'Quick move', 'استفاده': 'Use', 'استفاده از آیتم': 'Use item',
    'استفاده فوری': 'Instant use', 'جدا کردن': 'Detach', 'حذف آیتم': 'Delete item', 'حذف از لیست': 'Remove from list',
    'تحویل آیتم': 'Hand over item', 'جزئیات آیتم': 'Item details', 'توضیح': 'Description', 'ضمائم': 'Attachments',
    'ضمائم:': 'Attachments:', 'بدون ضمیمه': 'No attachments', 'سریال': 'Serial', 'مهمات': 'Ammo', 'انقضا': 'Expiry',
    'انقضا:': 'Expires:', 'منقضی شده': 'Expired', 'نامحدود': 'Unlimited', 'هرگز': 'Never', 'محدودیت': 'Limit',
    'سلامت': 'Condition', 'سلامت:': 'Condition:', 'قابل تفتیش': 'Searchable', 'غیرقابل حذف': 'Cannot be deleted',
    'این بخش فقط قابل درآوردن است': 'This section can only be taken off',
    'توضیحات این آیتم اینجا نمایش داده می‌شود.': 'This item’s description is shown here.',
    'از ': 'of ', 'ا': 'a',
    // --- sort ---
    'سالم‌ترین': 'Healthiest', 'خراب‌ترین': 'Most worn', 'زودتر منقضی': 'Expires soonest', 'دیرتر منقضی': 'Expires latest',
    'کمیابی آیتم': 'Item rarity', 'عادی': 'Common', 'کمیاب': 'Rare', 'خیلی کمیاب': 'Very rare', 'افسانه‌ای': 'Legendary',
    'دسته': 'Category', 'خانه آیتم': 'Item slot', 'پس‌زمینه پنل': 'Panel background', 'پس‌زمینه و خانه‌ها': 'Background & slots',
    // --- trade ---
    'معامله': 'Trade', 'شروع معامله': 'Start trade', 'منوی ترید': 'Trade menu', 'طرف مقابل': 'Other party',
    'پول شما': 'Your money', 'پول طرف مقابل': "Other party's money", 'پیام…': 'Message…',
    // --- clothes ---
    'مدیریت لباس': 'Clothing manager', 'مرد': 'Male', 'زن': 'Female', 'درآوردن': 'Take off', 'درآوردن همه': 'Take off all',
    'در حال درآوردن…': 'Taking off…', 'در حال پوشیدن…': 'Putting on…', 'در حال پوشیدن ست…': 'Putting on outfit…',
    'در حال ساخت ست…': 'Creating outfit…', 'پوشیدن این ست': 'Wear this outfit', 'ست‌ها': 'Outfits', 'ست‌های من': 'My outfits',
    'ساخت ست جدید': 'Create new outfit', 'ساخت': 'Create', 'هنوز ستی نساختی': "You haven't created an outfit yet",
    'محتوای این ست خالی است': 'This outfit is empty', 'برای ساخت ست حداقل ۲ لباس بپوش': 'Wear at least 2 clothing items to create an outfit',
    'جای کافی در جیب برای این ست نیست': 'Not enough pocket space for this outfit',
    'اسم ست را وارد کن (فقط حروف انگلیسی و عدد)': 'Enter an outfit name (English letters and numbers only)',
    'در این حالت نمی‌توانید از منوی لباس استفاده کنید': "You can't use the clothing menu right now",
    'بالاتنه': 'Torso', 'تیشرت': 'T-shirt', 'شلوار': 'Pants', 'کفش': 'Shoes', 'کلاه': 'Hat', 'ماسک': 'Mask', 'عینک': 'Glasses',
    'جلیقه': 'Vest', 'گردنبند': 'Necklace', 'ساعت': 'Watch', 'دستبند': 'Bracelet', 'گوشواره': 'Earring', 'دستکش': 'Gloves', 'نشان': 'Badge',
    // --- settings ---
    'تنظیمات': 'Settings', 'اندازه رابط کاربری': 'UI size', 'تم رابط کاربری': 'UI theme', 'پیشفرض': 'Default',
    'سایبرپانک': 'Cyberpunk', 'رترو': 'Retro', 'سینث‌ویو': 'Synthwave', 'سلطنتی': 'Royal', 'هولوگرام': 'Hologram',
    'کلید جزئیات آیتم': 'Item details key', 'کلیک وسط': 'Middle click', 'کلیک راست': 'Right click', 'کلیک چپ': 'Left click',
    'تغییر دکمه': 'Change button', 'تنظیم چینش': 'Edit layout', 'بازنشانی چینش': 'Reset layout', 'پخش دوباره راهنما': 'Replay tutorial',
    'رنگ‌های سفارشی': 'Custom colors', 'رنگ‌های اصلی': 'Main colors', 'رنگ تاکیدی': 'Accent color', 'رنگ دوم': 'Secondary color',
    'متن': 'Text', 'رنگ متن': 'Text color', 'رنگ': 'Color', 'بازنشانی رنگ‌ها': 'Reset colors', 'بازنشانی همه تنظیمات': 'Reset all settings',
    'نمایش نشان خودم': 'Show my own badge', 'دیگران بتونن بهت آیتم بدن': 'Let others give me items', 'باز شدن خودکار کیف': 'Auto-open bag',
    'نمایش لِوِل': 'Show level', 'نمایش اطلاعات': 'Show info', 'سکوت بوم‌باکس': 'Mute boomboxes', 'صداها': 'Sounds',
    'افقی / عمودی': 'Horizontal / Vertical', 'نمای ساده': 'Simple view', 'نمای سه‌قسمته': 'Three-section view',
    'تغییر اندازه': 'Resize', 'دکمه‌ها': 'Buttons', 'دکمه کناری ۱': 'Side button 1', 'دکمه کناری ۲': 'Side button 2',
    'برای تنظیم میانبر کلیک کنید': 'Click to set a shortcut', 'میانبرهای آیتم': 'Item shortcuts', 'میانبر: ': 'Shortcut: ',
    'حذف میانبر': 'Remove shortcut', 'دکمه مورد نظرت رو بزن…  (Esc = لغو)': 'Press the key you want…  (Esc = cancel)',
    'یک عدد (۰ تا ۹) را بزن…': 'Press a number (0–9)…',
    'هنوز میانبری تنظیم نشده — جزئیات یک آیتم رو باز کن (': 'No shortcut set yet — open an item’s details (',
    ') و Alt + یک عدد (۰ تا ۹) بزن.': ') and press Alt + a number (0–9).',
    // setting hints
    'نشان و اسم بالای سر خودت رو برای خودت هم نمایش میده.': 'Also shows the badge and name above your own head to you.',
    'به بازیکن‌های دیگه اجازه میده بهت آیتم بدن. اگه خاموش باشه، کسی نمی‌تونه بهت چیزی بده.': 'Lets other players give you items. When off, nobody can give you anything.',
    'اگر کیف داشته باشی، خودکار باز میشه.': 'If you have a bag, it opens automatically.',
    'لِوِلت بالای سرت به بقیه نشون داده میشه.': 'Your level is shown above your head to others.',
    'اطلاعات و تعامل روی شخصیتت فعال میشه. خاموش باشه، برای بقیه مخفی می‌مونی.': 'Info and interaction are enabled on your character. When off, you stay hidden from others.',
    'صدای بوم‌باکس‌های اطراف برات پخش نمیشه.': 'Nearby boomboxes will not play for you.',
    'صدای کلیک و افکت‌های صوتی رابط کاربری. خاموش باشه، همه‌چی بی‌صدا میشه.': 'UI click and sound effects. When off, everything is silent.',
    'روشن باشه، با کلیک راست روی آیتم فوراً استفاده میشه. خاموش باشه، برای استفاده باید آیتم رو روی باکس «استفاده» بکشی.': 'When on, right-clicking an item uses it instantly. When off, drag the item onto the “Use” box to use it.',
    // --- tutorial ---
    'راهنمای سریع': 'Quick guide',
    'بذار در چند قدم کوتاه بخش‌های اصلی رابط رو نشونت بدیم.': "Let's walk through the main parts of the interface in a few short steps.",
    'همه‌ی آیتم‌هات اینجا نگه‌داری میشه. برای جابه‌جایی، آیتم‌ها رو بکش و رها کن.': 'All your items are kept here. Drag and drop items to move them.',
    'اسم آیتم رو تایپ کن تا فوری بین وسایلت پیداش کنی.': 'Type an item name to find it among your things instantly.',
    'اسلحه‌هات رو توی این خانه‌ها بذار تا قابل استفاده باشن.': 'Put your weapons in these slots to make them usable.',
    'اسلحه‌های ماکت و بزرگ جای مخصوص خودشون رو اینجا دارن.': 'Replica and large weapons have their own dedicated slots here.',
    'برای مدیریت و تعویض لباس‌ها این دکمه رو بزن.': 'Press this button to manage and change your clothes.',
    'اندازه، تم و چینش رابط رو از اینجا تنظیم کن. هر وقت خواستی می‌تونی همین راهنما رو دوباره ببینی.': 'Adjust the interface size, theme and layout here. You can replay this guide any time.',
    'برای مصرف یک آیتم روش راست‌کلیک کن، یا بکشش روی این دکمه‌ی «استفاده».': 'Right-click an item to use it, or drag it onto this “Use” button.',
    'با این دکمه می‌تونی چیدمان جیب رو بین حالت ساده و نمای سه‌قسمته (آیتم‌ها، اسلحه‌ها و لباس‌ها جدا) عوض کنی.': 'Use this button to switch the pocket layout between simple view and three-section view (items, weapons and clothes separate).',
    'صندوق ماشین، کیف، جعبه و انبارهای دیگه اینجا باز میشن. آیتم‌ها رو بین جیبت و این انبار جابه‌جا کن.': 'Vehicle trunks, bags, boxes and other stashes open here. Move items between your pockets and this stash.',
    'راست‌کلیک یا Shift+کلیک روی یک آیتم، فوری اون رو بین جیب و انبار جابه‌جا می‌کنه.': 'Right-click or Shift+click an item to instantly move it between your pockets and the stash.',
    'با نگه‌داشتن Ctrl روی چند آیتم کلیک کن تا انتخاب بشن، بعد دکمه‌ی «انتقال» رو بزن تا همه رو یکجا منتقل کنی. الان یه نمونه‌ رو نشونت می‌دیم…': 'Hold Ctrl and click several items to select them, then press “Transfer” to move them all at once. Here’s a quick demo…',
    'با کلیک وسط موس (اسکرول) روی هر آیتم، جزئیاتش رو ببین و می‌تونی براش میانبر سریع هم بذاری. الان نشونت می‌دیم…': 'Middle-click (scroll wheel) any item to see its details and set a quick shortcut for it. Here’s a demo…',
    // --- dialogs / misc ---
    'مطمئنی می‌خوای قفل‌شکن رو باز کنی؟': 'Are you sure you want to open the lockpick?',
    'عناصر رو بکش تا جابجا بشن · گوشه رو بکش تا سایز/ستون‌ها عوض بشه': 'Drag elements to move them · drag a corner to resize / change columns',
    'خط سوم برای تست چندخطی.': 'Third line for multi-line test.', 'انرژی شما را پر می‌کند.': 'Restores your energy.',
    // --- mock / sample item names ---
    'نان': 'Bread', 'آب': 'Water', 'برگر': 'Burger', 'ساندویچ': 'Sandwich', 'بطری آب': 'Water bottle', 'سیگار': 'Cigarette',
    'موبایل': 'Mobile', 'رادیو': 'Radio', 'دوربین': 'Camera', 'فندک': 'Lighter', 'چاقو': 'Knife', 'چراغ‌قوه': 'Flashlight',
    'پول نقد': 'Cash', 'کارت شناسایی': 'ID card', 'قفل‌شکن': 'Lockpick', 'باند زخم': 'Bandage', 'خشاب': 'Magazine',
    'خشاب بلند': 'Extended magazine', 'صداخفه‌کن': 'Suppressor', 'صدا‌خفه‌کن': 'Suppressor', 'تک‌تیرانداز': 'Sniper', 'شات‌گان': 'Shotgun',
    'تفنگ شکاری': 'Hunting rifle', 'کلت جنگی': 'Combat pistol', 'کلت کمری': 'Handgun', 'کلت ۵۰': '.50 pistol', 'سی‌فور': 'C4',
    'شمش طلا': 'Gold bar', 'الماس': 'Diamond', 'گوشی هوشمند برای تماس و پیام.': 'Smartphone for calls and messages.',
    'بی‌سیم برای ارتباط با هم‌تیمی‌ها.': 'Radio for talking to teammates.', 'برای باز کردن قفل‌ها.': 'Used to open locks.',
    'برای باز کردن قفل‌ها به کارت میاد.': 'A card that comes in handy for opening locks.', 'ممکن است حین استفاده بشکند.': 'May break while in use.',
    'برای درمان زخم‌های سطحی و بند آوردن خونریزی.': 'Treats minor wounds and stops bleeding.', 'باند زخم برای درمان جراحت‌های سطحی.': 'A bandage for treating minor injuries.',
    'نون تازه؛ گرسنگیت رو کم می‌کنه.': 'Fresh bread; reduces your hunger.', 'یک نان تازه و گرم.': 'A fresh, warm loaf of bread.',
    'یه برگر چرب و چیل؛ کلی انرژی می‌ده.': 'A juicy burger; gives lots of energy.', 'یه بطری آب خنک برای رفع تشنگی.': 'A cold bottle of water to quench your thirst.',
    'یک بطری آب خنک و گوارا.': 'A cold, refreshing bottle of water.', 'خشاب پر؛ رو اسلحه بندازش تا مهمات پر شه.': 'A full magazine; load it onto a weapon to refill its ammo.',
    'نمونه اسلحه': 'Sample weapon', 'ماکت کلت': 'Replica pistol', 'ماکت مینی‌گان': 'Replica minigun', 'ماکت تک‌تیرانداز': 'Replica sniper', 'ماکت یوزی کوچک': 'Replica micro SMG',
    'اسلحه سبک ': 'Light weapon ', 'دسته کلید': 'Key ring', 'کلاش': 'AK rifle', 'کوله‌پشتی': 'Backpack', 'کیف دوشی': 'Shoulder bag',
    'گردنبند طلا': 'Gold necklace', 'ساعت اسپرت': 'Sport watch', 'ساعت مچی': 'Wristwatch', 'دستکش چرم': 'Leather gloves',
    'عینک آفتابی': 'Sunglasses', 'عینک طبی': 'Prescription glasses', 'ماسک اسکی': 'Ski mask', 'ماسک پزشکی': 'Medical mask',
    'کلاه بیسبال': 'Baseball cap', 'کلاه کاسکت': 'Flat cap', 'کاپشن چرم': 'Leather jacket', 'کت چرم مشکی': 'Black leather coat',
    'هودی خاکستری': 'Grey hoodie', 'ژاکت بافت': 'Knit sweater', 'پیراهن رسمی': 'Formal shirt', 'پیراهن مشکی': 'Black shirt',
    'تیشرت سفید': 'White T-shirt', 'تیشرت طرح‌دار': 'Printed T-shirt', 'تیشرت مشکی': 'Black T-shirt', 'شلوار جین': 'Jeans',
    'شلوار جین آبی': 'Blue jeans', 'شلوار کارگو': 'Cargo pants', 'شلوار کتان': 'Linen pants', 'کفش رسمی': 'Formal shoes',
    'کفش ورزشی': 'Sneakers', 'کفش کتانی': 'Canvas shoes', 'بوت چرم': 'Leather boots', 'مشکی': 'Black',
    'ست اسپرت': 'Sport outfit', 'ست رسمی': 'Formal outfit', 'ست شب': 'Night outfit', 'جیب رضا (ID 42)': "Reza's pockets (ID 42)",
    // single-letter / glyph fragments used as icons in the mock
    'ه': 'h', 'ی': 'y', 'ک': 'k'
  };

  // dynamic strings: regex on the Persian text → English replacement
  var PATTERNS = [
    [/^(\d+) روز و (\d+) ساعت$/, '$1d $2h'],
    [/^(\d+) دقیقه$/, '$1 min'],
    [/^(\d+) ساعت و (\d+) دقیقه$/, '$1h $2m'],
    [/^می‌خوای «(.+)» رو استفاده کنی؟$/, 'Use “$1”?'],
    [/^می‌خوای «(.+)» رو حذف کنی؟$/, 'Delete “$1”?'],
    [/^چند تا از «(.+)» حذف بشه؟$/, 'How many “$1” to delete?'],
    [/^با فیلتر «(.+)» چیزی برای نمایش نیست$/, 'Nothing to show for filter “$1”'],
    [/^دکمه (.+)$/, 'Button $1'],
    [/^جیب (.+) \(ID (\d+)\)$/, '$1’s pockets (ID $2)'],
    [/^(\d+) آیتم$/, '$1 items'],
    [/^(\d+) اسلحه$/, '$1 weapons'],
    [/^(\d+) لباس$/, '$1 clothes']
  ];

  var FA_DIGITS = /[۰-۹٠-٩]/g;
  var HAS_FA = /[؀-ۿ]/;
  function digits(s) { return s.replace(FA_DIGITS, function (d) { var c = d.charCodeAt(0); return String(c >= 0x06F0 ? c - 0x06F0 : c - 0x0660); }); }

  var cache = Object.create(null);
  function translate(raw) {
    if (!HAS_FA.test(raw)) return raw;
    if (raw in cache) return cache[raw];
    var out;
    if (Object.prototype.hasOwnProperty.call(DICT, raw)) out = DICT[raw];
    else {
      var lead = raw.match(/^\s*/)[0], trail = raw.match(/\s*$/)[0], core = raw.trim();
      if (Object.prototype.hasOwnProperty.call(DICT, core)) out = lead + DICT[core] + trail;
      else {
        out = null;
        for (var i = 0; i < PATTERNS.length; i++) {
          if (PATTERNS[i][0].test(core)) { out = lead + core.replace(PATTERNS[i][0], PATTERNS[i][1]) + trail; break; }
        }
        // translate inner pieces: split on the Persian comma / separators and look each up
        if (out === null) out = raw;
      }
    }
    out = digits(out);
    cache[raw] = out; return out;
  }

  var orig = new WeakMap();      // text node / element-attr -> original Persian
  var last = new WeakMap();      // node -> last value we wrote
  var ATTRS = ['placeholder', 'title', 'aria-label', 'alt'];

  function applyText(node) {
    var cur = node.nodeValue;
    if (last.get(node) !== cur) orig.set(node, cur);          // React wrote a new value
    var o = orig.get(node); if (o === undefined) return;
    var next = lang === 'en' ? translate(o) : o;
    if (next !== cur) { node.nodeValue = next; }
    last.set(node, next);
  }
  function applyAttr(el, a) {
    var key = a, store = orig.get(el) || {}, lastS = last.get(el) || {};
    var cur = el.getAttribute(a); if (cur == null) return;
    if (lastS[key] !== cur) store[key] = cur;
    var o = store[key]; if (o === undefined) return;
    var next = lang === 'en' ? translate(o) : o;
    if (next !== cur) el.setAttribute(a, next);
    lastS[key] = next; orig.set(el, store); last.set(el, lastS);
  }
  function walk(root) {
    if (!root) return;
    if (root.nodeType === 3) { applyText(root); return; }
    if (root.nodeType !== 1) return;
    if (root.closest && root.closest('[data-i18n-skip]')) return;
    var tw = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
    var n; while ((n = tw.nextNode())) { if (!(n.parentNode && n.parentNode.closest && n.parentNode.closest('[data-i18n-skip]'))) applyText(n); }
    var els = root.querySelectorAll ? root.querySelectorAll('[placeholder],[title],[aria-label],[alt]') : [];
    for (var i = 0; i < els.length; i++) for (var j = 0; j < ATTRS.length; j++) applyAttr(els[i], ATTRS[j]);
    for (var k = 0; k < ATTRS.length; k++) if (root.hasAttribute && root.hasAttribute(ATTRS[k])) applyAttr(root, ATTRS[k]);
  }

  function setDocDir() {
    var h = document.documentElement;
    h.setAttribute('lang', lang); h.setAttribute('dir', lang === 'en' ? 'ltr' : 'rtl');
    h.setAttribute('data-lang', lang);
  }

  var scheduled = false, pending = [], lastSwitchCheck = 0;
  function schedule(n) { pending.push(n); if (scheduled) return; scheduled = true; requestAnimationFrame(flush); }
  function flush() {
    scheduled = false; var list = pending; pending = [];
    for (var i = 0; i < list.length; i++) { try { walk(list[i]); } catch (e) { /* ignore */ } }
    var now = Date.now(); if (now - lastSwitchCheck > 250) { lastSwitchCheck = now; ensureSwitch(); }
  }

  /* ---------- language switch inside the Settings dialog ---------- */
  var SETTINGS_TITLES = ['تنظیمات', 'Settings'];
  var SIZE_TITLES = ['اندازه رابط کاربری', 'UI size'];
  function ensureSwitch() {
    var existing = document.getElementById('uinv-lang');
    // locate the "UI size" title element (exists only while the settings dialog is open)
    var title = null, tw = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT, null), n;
    while ((n = tw.nextNode())) {
      var t = (orig.get(n) || n.nodeValue || '').trim();
      if (SIZE_TITLES.indexOf(t) !== -1 && n.parentElement) { title = n.parentElement; break; }
    }
    if (!title) { if (existing) existing.remove(); return; }
    var block = title.parentElement; if (!block || !block.parentElement) return;
    if (existing && existing.parentElement === block.parentElement) { syncSwitch(existing); return; }
    if (existing) existing.remove();
    var box = document.createElement('div'); box.id = 'uinv-lang'; box.setAttribute('data-i18n-skip', '');
    box.innerHTML =
      '<div class="uinv-lang-title">Language <span>· زبان</span></div>' +
      '<div class="uinv-lang-opts" role="radiogroup" aria-label="Language">' +
      '<button type="button" role="radio" data-l="en">English</button>' +
      '<button type="button" role="radio" data-l="fa">فارسی</button></div>';
    box.addEventListener('click', function (e) {
      var b = e.target.closest && e.target.closest('button[data-l]'); if (!b) return;
      setLang(b.getAttribute('data-l'));
    });
    block.parentElement.insertBefore(box, block);
    syncSwitch(box);
  }
  function syncSwitch(box) {
    var bs = box.querySelectorAll('button[data-l]');
    for (var i = 0; i < bs.length; i++) {
      var on = bs[i].getAttribute('data-l') === lang;
      bs[i].setAttribute('aria-checked', on ? 'true' : 'false'); bs[i].classList.toggle('on', on);
    }
  }

  function setLang(v) {
    lang = v === 'fa' ? 'fa' : 'en'; saveLang(lang); setDocDir();
    walk(document.body); ensureSwitch();
    try { window.dispatchEvent(new Event('resize')); } catch (e) { /* ignore */ }
  }
  window.uinvSetLang = setLang;
  window.uinvLang = function () { return lang; };

  function boot() {
    setDocDir();
    walk(document.body);
    var mo = new MutationObserver(function (muts) {
      for (var i = 0; i < muts.length; i++) {
        var m = muts[i];
        if (m.type === 'characterData') schedule(m.target);
        else if (m.type === 'attributes') schedule(m.target);
        else for (var j = 0; j < m.addedNodes.length; j++) schedule(m.addedNodes[j]);
      }
    });
    mo.observe(document.body, { subtree: true, childList: true, characterData: true, attributes: true, attributeFilter: ATTRS });
  }
  setDocDir();
  if (document.body) boot(); else document.addEventListener('DOMContentLoaded', boot);
})();
