/* Hakora – English for the text that does not come from i18n.js.
 *
 * i18n.js translates every element that has data-i18n="key". But some Arabic text is NOT written in the
 * page: it comes from the database (category names, units, cities), from Java (order statuses, flash and
 * validation messages) or from the buyer / seller dashboard pages. This script translates that text.
 *
 *   English  -> finds Arabic text on the page and shows the English version from the lists below.
 *   Arabic   -> puts the original text back.
 *
 * It runs on every page that includes site-head.jsp, each time the language changes.
 *
 * To translate a new sentence or word, add one line to PHRASES (the whole text) – or to PATTERNS when the
 * text contains a number or a name, e.g. "طلب #12".
 * Text that no list knows (seller names, product names, descriptions) is never touched.
 * Add data-no-tr to any element that must never be translated.
 */
(function () {
  const AR = /[\u0600-\u06FF]/;
  const has = (o, k) => Object.prototype.hasOwnProperty.call(o, k);

  /* ---- cities (the 12 of the address form + a few more) ---- */
  const CITIES = {
    'رام الله': 'Ramallah',
    'البيرة': 'Al-Bireh',
    'نابلس': 'Nablus',
    'الخليل': 'Hebron',
    'بيت لحم': 'Bethlehem',
    'جنين': 'Jenin',
    'طولكرم': 'Tulkarm',
    'قلقيلية': 'Qalqilya',
    'أريحا': 'Jericho',
    'سلفيت': 'Salfit',
    'طوباس': 'Tubas',
    'القدس': 'Jerusalem',
    'غزة': 'Gaza',
    'رفح': 'Rafah',
    'خان يونس': 'Khan Younis',
    'دير البلح': 'Deir al-Balah',
    'بيت جالا': 'Beit Jala',
    'يطا': 'Yatta',
    'دورا': 'Dura',
  };

  /* ============ 1. PHRASES: the whole text of an element (Arabic -> English) ============ */
  const PHRASES = Object.assign({}, CITIES, {
    /* ---- brand, titles ---- */
    'حاكورة': 'Hakoura',
    'لوحة التحكم': 'Dashboard',
    'لوحة البائع': 'Seller dashboard',
    'تعديل العنوان': 'Edit address',
    'عنوان جديد': 'New address',
    'تجديد 24 ساعة': 'Renew 24 hours',
    /* ---- units ---- */
    'كغ': 'kg', 'كيلو': 'kg', 'غرام': 'g', 'غم': 'g', 'مرطبان': 'jar', 'صندوق': 'box', 'علبة': 'pack',
    'حبة': 'piece', 'قطعة': 'piece', 'لتر': 'liter', 'زجاجة': 'bottle', 'كيس': 'bag', 'حزمة': 'bunch', 'دزينة': 'dozen',

    /* ---- categories (same English names as the home page) ---- */
    'الخضار': 'Vegetables', 'الفواكه': 'Fruits', 'زيت الزيتون': 'Olive Oil', 'المخللات والمونة': 'Pickles & Pantry',
    'الأكلات البيتية': 'Homemade Food', 'المنتجات الموسمية': 'Seasonal Products',
    'خضار طازجة': 'Fresh Vegetables', 'فواكه طازجة': 'Fresh Fruits', 'مخللات بيتية': 'Homemade Pickles',
    'مربى بيتي': 'Homemade Jams', 'منتجات موسمية': 'Seasonal Products', 'مخللات': 'Pickles', 'مربيات': 'Jams',

    /* ---- seller types ---- */
    'مزارع': 'Farmer', 'منتج منزلي': 'Home Producer', 'بائع': 'Seller',

    /* ---- order statuses and labels (OrderStatus.java, Order.java) ---- */
    'بانتظار التأكيد': 'Awaiting confirmation', 'مقبول': 'Accepted', 'قيد التحضير': 'Preparing',
    'جاهز للاستلام': 'Ready for pickup', 'جاهز للتوصيل': 'Ready for delivery', 'في الطريق': 'On the way',
    'تم التسليم': 'Delivered', 'تم الاستلام': 'Picked up', 'مرفوض': 'Rejected', 'ملغي': 'Cancelled',
    'مدير الموقع': 'Site admin',                         // the admin account's name (AdminSeeder)
    'جاهز': 'Ready',                                     // admin status chart (READY, delivery or pickup)
    'باقي ساعة': '1 hour left', 'باقي ساعتين': '2 hours left',   // admin: hours left of a product
    'استلام من البائع': 'Pickup from the seller', 'توصيل': 'Delivery',
    'الدفع نقداً عند الاستلام': 'Cash on pickup', 'الدفع نقداً عند التوصيل': 'Cash on delivery',

    /* ---- buyer menu ---- */
    'لوحة تحكم المشتري': 'Buyer dashboard', 'حساب مشترٍ': 'Buyer account', 'أقسام لوحة التحكم': 'Dashboard sections',
    'نظرة عامة': 'Overview', 'طلباتي': 'My orders', 'عناويني': 'My addresses', 'حسابي': 'My account',
    'تسجيل الخروج': 'Logout',
    /* seller buying from other sellers: menu title + the server's refusal (CartService.OWN_PRODUCT_ERROR) */
    'مشترياتي': 'My purchases', 'ما بتقدر تشتري منتجك.': "You can't buy your own product.",

    /* ---- buyer: overview ---- */
    'من هنا تتابع طلباتك وعناوينك وبيانات حسابك.': 'Follow your orders, addresses and account details from here.',
    'الطلبات النشطة': 'Active orders', 'الطلبات المكتملة': 'Completed orders', 'آخر الطلبات': 'Latest orders',
    'عرض كل الطلبات': 'View all orders',
    'لم تطلب أي شيء بعد. ابدأ بتصفح منتجات المزارعين والأسر المنتجة.': 'You haven’t ordered anything yet. Start by browsing products from farmers and home producers.',
    'تصفح المنتجات': 'Browse products', 'بيانات الحساب': 'Account details', 'تعديل الحساب': 'Edit account',

    /* ---- buyer: orders ---- */
    'كل طلب يخص بائعاً واحداً. افتح الطلب لترى منتجاته ومراحله.': 'Each order belongs to one seller. Open an order to see its products and stages.',
    'تصفية الطلبات حسب الحالة': 'Filter orders by status',
    'الكل': 'All', 'نشطة': 'Active', 'مكتملة': 'Completed', 'ملغاة': 'Cancelled',
    'لا توجد طلبات بعد': 'No orders yet',
    'عندما تطلب من أحد البائعين ستظهر طلباتك هنا.': 'When you order from a seller, your orders will appear here.',
    'لا توجد طلبات بهذه الحالة.': 'No orders with this status.',
    'منتج واحد': 'One product', 'منتجان': 'Two products', 'عرض التفاصيل': 'View details',

    /* ---- buyer: order details ---- */
    'العودة إلى طلباتي': 'Back to my orders', 'المنتجات': 'Products', 'المجموع': 'Total',
    'الاستلام من البائع': 'Pickup from the seller', 'هاتف البائع:': 'Seller phone:',
    'عنوان التوصيل': 'Delivery address', 'تعليمات التوصيل:': 'Delivery instructions:',
    'لا توجد تعليمات.': 'No instructions.',
    'هذا العنوان محفوظ كما كان وقت الطلب.': 'This address is saved as it was when the order was placed.',
    'الدفع': 'Payment', 'غير مدفوع بعد': 'Not paid yet', 'مراحل الطلب': 'Order progress',
    'رفض البائع هذا الطلب.': 'The seller rejected this order.',
    'تم إلغاء هذا الطلب، ولن يُجهَّز.': 'This order was cancelled and will not be prepared.',
    'تمّت': 'Done', 'الحالة الحالية': 'Current status',
    'يمكنك إلغاء الطلب ما دام بانتظار تأكيد البائع.': 'You can cancel the order while it is waiting for the seller’s confirmation.',
    'إلغاء الطلب': 'Cancel order', 'نعم، ألغِ الطلب': 'Yes, cancel the order', 'تراجع': 'Go back',
    'سيصل الإلغاء إلى البائع فوراً، ولا يمكن التراجع عنه.': 'The seller will be told right away, and this cannot be undone.',

    /* ---- buyer: addresses ---- */
    'العناوين التي تختار منها عند طلب التوصيل.': 'The addresses you choose from when you order delivery.',
    'إضافة عنوان': 'Add address', 'لم تضف أي عنوان بعد': 'You haven’t added an address yet',
    'أضف عنواناً واحداً على الأقل لتطلب التوصيل إلى بيتك.': 'Add at least one address to order delivery to your home.',
    'تعديل': 'Edit', 'حذف': 'Delete', 'حذف هذا العنوان؟ الطلبات السابقة لن تتأثر.': 'Delete this address? Past orders will not be affected.',
    'نعم، احذف': 'Yes, delete',
    'اكتب العنوان بوضوح حتى يصل البائع إليك بسهولة.': 'Write the address clearly so the seller can reach you easily.',
    'المدينة': 'City', 'الشارع': 'Street', 'تفاصيل العنوان': 'Address details',
    'الحي، رقم العمارة، الطابق، ومعلم قريب (10 أحرف على الأقل).': 'Neighbourhood, building number, floor and a nearby landmark (at least 10 characters).',
    'اسم المستلم ورقم هاتفه يؤخذان من حسابك:': 'The recipient’s name and phone number are taken from your account:',
    'حفظ العنوان': 'Save address', 'إلغاء': 'Cancel',

    /* ---- buyer: profile / shared form words ---- */
    'يظهر اسمك ورقم هاتفك للبائع مع كل طلب.': 'Your name and phone number are shown to the seller with every order.',
    'الاسم الكامل': 'Full name', 'البريد الإلكتروني': 'Email', 'لا يمكن تغيير البريد الإلكتروني.': 'The email cannot be changed.',
    'رقم الهاتف': 'Phone number', 'حفظ التغييرات': 'Save changes',

    'التقط صورة بالكاميرا': 'Take a photo with the camera',
    'صوّر المنتج الآن بكاميرا جهازك. بدون صورة تظهر أيقونة بدلاً منها.': 'Take a photo of the product now with your device’s camera. Without a photo, an icon is shown instead.',
    'التقاط الصورة': 'Take the photo',
    'لم يُحفظ المنتج بسبب الأخطاء أعلاه، لذلك يرجى التقاط الصورة مرة أخرى.': 'The product was not saved because of the errors above, so please take the photo again.',
    'لم يتم السماح باستخدام الكاميرا. اسمح بالوصول للكاميرا من إعدادات المتصفح ثم حاول مرة أخرى.': 'Camera access was not allowed. Allow the camera in your browser settings and try again.',
    'لم نجد كاميرا في هذا الجهاز.': 'No camera was found on this device.',
    'الكاميرا مستخدمة من تطبيق آخر. أغلقه ثم حاول مرة أخرى.': 'The camera is being used by another app. Close it and try again.',
    'تعذّر تشغيل الكاميرا. حاول مرة أخرى.': 'The camera could not be started. Try again.',
    'تعذّر التقاط الصورة. حاول مرة أخرى.': 'The photo could not be taken. Try again.',
    /* ---- messages from Java (flash, validation) ---- */
    'لم نجد هذا الطلب.': 'We couldn’t find this order.',
    'لا يمكن إلغاء هذا الطلب، فقد بدأ البائع بمعالجته.': 'This order can’t be cancelled; the seller has started processing it.',
    'تمت إضافة العنوان.': 'Address added.', 'تم حفظ تعديلات العنوان.': 'Address changes saved.',
    'تم حذف العنوان.': 'Address deleted.', 'تم حفظ بيانات حسابك.': 'Your account details were saved.',
    'اختر المدينة.': 'Choose the city.', 'اكتب اسم الشارع.': 'Enter the street name.',
    'اسم الشارع طويل جداً.': 'The street name is too long.', 'اكتب تفاصيل العنوان.': 'Enter the address details.',
    'اكتب 10 أحرف على الأقل: الحي، رقم العمارة، الطابق أو معلماً قريباً.': 'Write at least 10 characters: neighbourhood, building number, floor or a nearby landmark.',
    'اكتب اسمك الكامل.': 'Enter your full name.', 'الاسم يجب أن يكون بين 3 و100 حرف.': 'The name must be between 3 and 100 characters.',
    'أدخل رقم الهاتف.': 'Enter your phone number.', 'اختر مدينة من القائمة.': 'Choose a city from the list.',
    'أدخل رقم هاتف صحيحاً، مثل 0599123456.': 'Enter a valid phone number, like 0599123456.',

    /* ---- seller: menu and titles ---- */
    'لوحة تحكم البائع': 'Seller dashboard', 'أقسام لوحة البائع': 'Seller dashboard sections',
    'منتجاتي': 'My products', 'إضافة منتج': 'Add product', 'الطلبات': 'Orders', 'ملف المتجر': 'Store profile',
    'ملفي الشخصي': 'My profile', 'تعديل المنتج': 'Edit product',

    /* ---- seller: overview ---- */
    'هذا ملخص متجرك اليوم.': 'Here’s your store at a glance.', '+ إضافة منتج': '+ Add product',
    'راجع الطلبات': 'Review orders', 'إجمالي المنتجات': 'Total products', 'منتجات نشطة': 'Active products',
    'نفدت كميتها': 'Out of stock', 'طلبات جديدة': 'New orders', 'قيد التنفيذ': 'In progress', 'طلبات مكتملة': 'Completed orders',
    'أحدث الطلبات': 'Latest orders', 'كل الطلبات': 'All orders',
    'لم يصلك أي طلب بعد. عندما يطلب أحد منتجاتك ستظهر هنا.': 'You haven’t received any orders yet. When someone orders your products, they will appear here.',
    'التفاصيل': 'Details', 'أحدث المنتجات': 'Latest products', 'كل المنتجات': 'All products',
    'لم تضف أي منتج بعد.': 'You haven’t added any products yet.', 'أضف أول منتج': 'Add your first product',
    'مخفي': 'Hidden', 'نفدت الكمية': 'Out of stock', 'كمية قليلة': 'Low stock', 'نشط': 'Active',

    /* ---- seller: products list ---- */
    'ابحث في منتجاتك…': 'Search your products…', 'ابحث في منتجاتك': 'Search your products',
    'تصفية حسب الحالة': 'Filter by status', 'تصفية حسب الفئة': 'Filter by category',
    'كل الحالات': 'All statuses', 'مخفية': 'Hidden', 'كل الفئات': 'All categories', 'تصفية': 'Filter', 'مسح': 'Clear',
    'لم تضف أي منتج بعد': 'You haven’t added any products yet',
    'أضف منتجاتك ليراها المشترون ويطلبوها من متجرك.': 'Add your products so buyers can see them and order from your store.',
    'لا توجد منتجات تطابق البحث أو الفلتر.': 'No products match your search or filter.', 'عرض كل المنتجات': 'Show all products',
    'إخفاء من المتجر': 'Hide from shop', 'إظهار في المتجر': 'Show in shop',
    'إذا كان المنتج موجوداً في طلبات سابقة فلن يُحذف، وبإمكانك إخفاؤه من المتجر.': 'If the product is part of past orders it won’t be deleted, but you can hide it from the shop.',

    /* ---- seller: product form ---- */
    'إضافة منتج جديد': 'Add a new product', 'الحقول المعلّمة بـ': 'Fields marked with', 'مطلوبة.': 'are required.',
    'اسم المنتج': 'Product name', 'الوصف': 'Description', 'الفئة': 'Category', 'الوحدة': 'Unit', 'السعر (₪)': 'Price (₪)',
    'الكمية المتوفرة': 'Available quantity', 'تاريخ الإنتاج أو القطاف': 'Production or harvest date', '(اختياري)': '(optional)',
    'رابط صورة المنتج': 'Product image link',
    'الصق رابط صورة موجودة على الإنترنت. إذا تركته فارغاً تظهر أيقونة بدل الصورة.': 'Paste the link of an image that is already online. If you leave it empty, an icon is shown instead.',
    'متاح للبيع': 'Available for sale', 'عند إيقافه يختفي المنتج من المتجر دون حذفه.': 'When turned off, the product is hidden from the shop without being deleted.',
    'نشر المنتج': 'Publish product', 'حفظ التعديلات': 'Save changes',
    'مثال: مكدوس بيتي': 'e.g. Homemade makdous', 'صف المنتج: المكونات، الحجم أو الوزن، طريقة التحضير…': 'Describe the product: ingredients, size or weight, how it is made…',
    'اختر الفئة': 'Choose a category', 'اختر الوحدة': 'Choose a unit',
    'اكتب اسم المنتج.': 'Enter the product name.', 'اسم المنتج يجب أن يكون بين 2 و100 حرف.': 'The product name must be between 2 and 100 characters.',
    'اكتب وصف المنتج.': 'Enter the product description.', 'الوصف يجب أن يكون بين 10 و1000 حرف.': 'The description must be between 10 and 1000 characters.',
    'اختر فئة المنتج.': 'Choose the product category.', 'اختر وحدة البيع.': 'Choose the selling unit.', 'أدخل السعر.': 'Enter the price.',
    'أدخل سعراً أكبر من صفر.': 'Enter a price greater than zero.', 'السعر كبير جداً، تأكد منه.': 'The price is too high, please check it.',
    'أدخل الكمية المتوفرة.': 'Enter the available quantity.', 'الكمية لا يمكن أن تكون أقل من صفر.': 'The quantity cannot be less than zero.',
    'الكمية كبيرة جداً، تأكد منها.': 'The quantity is too large, please check it.', 'لا يمكن أن يكون التاريخ في المستقبل.': 'The date cannot be in the future.',
    'رابط الصورة طويل جداً.': 'The image link is too long.', 'اختر فئة من القائمة.': 'Choose a category from the list.',
    'اختر وحدة من القائمة.': 'Choose a unit from the list.', 'رابط الصورة يجب أن يبدأ بـ http:// أو https://': 'The image link must start with http:// or https://',

    /* ---- seller: orders ---- */
    'الطلبات التي تحتوي على منتجاتك فقط.': 'Only orders that contain your products.', 'تصفية الطلبات': 'Filter orders',
    'جديدة': 'New', 'ملغاة ومرفوضة': 'Cancelled & rejected',
    'عندما يطلب أحد المشترين من منتجاتك ستظهر طلباته هنا.': 'When a buyer orders your products, their orders will appear here.',
    'لا توجد طلبات هنا.': 'No orders here.', 'مجموع الطلب': 'Order total',

    /* ---- seller: order details ---- */
    'العودة إلى الطلبات': 'Back to orders',
    'راجع الطلب ثم اقبله أو ارفضه.': 'Review the order, then accept or reject it.', 'ابدأ التحضير عندما تكون جاهزاً.': 'Start preparing when you are ready.',
    'عند الانتهاء، علّم الطلب جاهزاً.': 'When finished, mark the order as ready.',
    'عندما يستلم المشتري الطلب منك، أكّد الاستلام.': 'When the buyer picks up the order, confirm the pickup.',
    'عند خروج الطلب للتوصيل، حدّث الحالة.': 'When the order leaves for delivery, update the status.',
    'عند وصول الطلب للمشتري، أكّد التسليم.': 'When the buyer receives the order, confirm the delivery.',
    'قبول الطلب': 'Accept order', 'رفض الطلب': 'Reject order', 'بدء التحضير': 'Start preparing',
    'تأكيد استلام المشتري': 'Confirm buyer pickup', 'خرج للتوصيل': 'Out for delivery',
    'هل تريد رفض هذا الطلب؟': 'Do you want to reject this order?', 'هل تريد إلغاء هذا الطلب؟': 'Do you want to cancel this order?',
    'سيرى المشتري ذلك فوراً، ولا يمكن التراجع عنه.': 'The buyer will see this right away, and it cannot be undone.',
    'نعم، ارفض الطلب': 'Yes, reject the order',
    'هذه حالة نهائية ولا يمكن تغييرها.': 'This is a final status and cannot be changed.',
    'منتجاتك في هذا الطلب': 'Your products in this order', 'المشتري': 'Buyer', 'هاتف:': 'Phone:',
    'الاستلام من متجرك': 'Pickup from your store', 'رفضت هذا الطلب. لا يمكن تغييره.': 'You rejected this order. It cannot be changed.',
    'هذا الطلب ملغى ولا يحتاج أي إجراء.': 'This order is cancelled and needs no action.',

    /* ---- seller: store profile ---- */
    'هذه المعلومات تظهر للمشترين في صفحات منتجاتك.': 'Buyers see this information on your product pages.',
    'اسم المتجر': 'Store name', 'نوع البائع': 'Seller type', 'العنوان': 'Address', '(مكان الاستلام)': '(pickup place)',
    'وصف المتجر': 'Store description', 'طرق الاستلام التي تقدّمها': 'How buyers can receive orders',
    'أوفّر التوصيل': 'I offer delivery', 'أوفّر الاستلام من عندي': 'I offer pickup from my place',
    'معلومات التواصل': 'Contact information', 'الهاتف:': 'Phone:', 'البريد:': 'Email:', 'تعديلها من ملفي الشخصي': 'Edit them in My profile',
    'اختر المدينة': 'Choose the city',
    'اكتب اسم المتجر.': 'Enter the store name.', 'اسم المتجر يجب أن يكون بين 3 و100 حرف.': 'The store name must be between 3 and 100 characters.',
    'اختر نوع البائع.': 'Choose the seller type.', 'العنوان طويل جداً.': 'The address is too long.',
    'الوصف طويل جداً (الحد الأقصى 1000 حرف).': 'The description is too long (maximum 1000 characters).',
    'اختر طريقة واحدة على الأقل: التوصيل أو الاستلام.': 'Choose at least one: delivery or pickup.', 'تم حفظ ملف المتجر.': 'Store profile saved.',
    // health certificate (CertificateService, SellerController, UploadErrorHandler)
    'حجم الملف كبير جداً. الحد الأقصى 5 ميغابايت.': 'The file is too large. The maximum is 5 MB.',
    'نوع الملف غير مدعوم. اختر ملف PDF أو صورة JPG أو PNG أو WEBP.': 'This file type is not supported. Choose a PDF file or a JPG, PNG or WEBP image.',
    'تاريخ الانتهاء يجب أن يكون في المستقبل.': 'The expiry date must be in the future.',
    'تعذّر حفظ الملف. حاول مرة أخرى.': 'The file could not be saved. Please try again.',
    'اكتب تاريخ انتهاء الشهادة.': 'Enter the certificate’s expiry date.',
    'الشهادة الصحية إجبارية للمنتج المنزلي. ارفع ملف الشهادة مع تاريخ انتهائها.': 'A health certificate is required for home producers. Upload the certificate file with its expiry date.',
    'شهادتك الصحية منتهية. يرجى رفع شهادة جديدة.': 'Your health certificate has expired. Please upload a new one.',

    /* ---- seller: profile and other flash messages ---- */
    'يظهر اسمك ورقم هاتفك للمشتري مع كل طلب.': 'Your name and phone number are shown to the buyer with every order.',
    'تم حفظ بياناتك.': 'Your details were saved.', 'تم حذف المنتج.': 'Product deleted.', 'لم نجد هذا المنتج.': 'We couldn’t find this product.',
  });

  /* ============ 2. months, used by the date pattern ============ */
  const MONTHS = {
    'يناير': 'January', 'فبراير': 'February', 'مارس': 'March', 'أبريل': 'April', 'مايو': 'May', 'يونيو': 'June',
    'يوليو': 'July', 'أغسطس': 'August', 'سبتمبر': 'September', 'أكتوبر': 'October', 'نوفمبر': 'November', 'ديسمبر': 'December',
    'كانون الثاني': 'January', 'شباط': 'February', 'آذار': 'March', 'نيسان': 'April', 'أيار': 'May', 'حزيران': 'June',
    'تموز': 'July', 'آب': 'August', 'أيلول': 'September', 'تشرين الأول': 'October', 'تشرين الثاني': 'November', 'كانون الأول': 'December',
  };
  const monthRe = Object.keys(MONTHS).sort((a, b) => b.length - a.length).join('|');
  const cityRe = Object.keys(CITIES).sort((a, b) => b.length - a.length).join('|');

  /* ============ 3. PATTERNS: text with a number or a name inside ============ */
  // [regular expression, English text]. In the English text $1, $2 … are the parts the expression found.
  // A function can be used instead, when a found part must be translated too (T = translate it).
  const T = (s) => { const r = translate(s); return r === null ? s : r; };
  const PATTERNS = [
    [new RegExp('^(\\d{1,2}) (' + monthRe + ') (\\d{4})$'), (m, d, mo, y) => d + ' ' + MONTHS[mo] + ' ' + y],
    [new RegExp('^(' + cityRe + ')، (.+)$'), (m, c, rest) => CITIES[c] + ', ' + rest],   // "نابلس، شارع الجامعة"
    [/^أهلاً، (.+)$/, 'Welcome, $1'],
    [/^(?:طلب|الطلب) #(\d+)$/, 'Order #$1'],
    [/^هل تريد إلغاء الطلب #(\d+)؟$/, 'Do you want to cancel order #$1?'],
    [/^تم إلغاء الطلب #(\d+)\.$/, 'Order #$1 was cancelled.'],
    [/^تم تحديث حالة الطلب #(\d+)\.$/, 'The status of order #$1 was updated.'],
    [/^(\d+) منتجات$/, '$1 products'],
    [/^(\d+) طلبات$/, '$1 orders'],                    // admin chart tooltip «3 طلبات · ₪45»
    [/^باقي (\d+) (?:ساعات|ساعة)$/, '$1 hours left'],    // admin: «باقي 5 ساعات», «باقي 12 ساعة»
    [/^(\d+) نشطة$/, '$1 active'],
    [/^لديك (\d+) طلبات جديدة بانتظار القبول أو الرفض\.$/, 'You have $1 new orders waiting for you to accept or reject.'],
    [/^المخزون: (\d+)(?: (.+))?$/, (m, n, u) => 'Stock: ' + n + (u ? ' ' + T(u) : '')],
    [/^(.*₪) \/ (.+)$/, (m, a, u) => a + ' / ' + T(u)],
    [/^\/ (.+)$/, (m, u) => '/ ' + T(u)],
    [/^سيُحذف المنتج بعد (\d+) ساعة$/, 'Will be deleted in $1 h'],
    [/^تم تجديد «(.+)» لمدة 24 ساعة\.$/, '“$1” was renewed for 24 hours.'],
    [/^\((.+)\)$/, (m, inner) => '(' + T(inner) + ')'],
    [/^حذف «(.+)» نهائياً؟$/, 'Delete “$1” permanently?'],
    [/^تم نشر «(.+)» في متجرك\.$/, '“$1” was added to your store.'],
    [/^تم حفظ تعديلات «(.+)»\.$/, 'Changes to “$1” were saved.'],
    [/^أصبح «(.+)» ظاهراً في المتجر\.$/, '“$1” is now visible in the shop.'],
    [/^تم إخفاء «(.+)» من المتجر\.$/, '“$1” is now hidden from the shop.'],
    [/^لا يمكن حذف «(.+)» لأنه موجود في طلبات سابقة\. يمكنك إخفاءه من المتجر بدلاً من ذلك\.$/, '“$1” can’t be deleted because it is part of past orders. You can hide it from the shop instead.'],
    [/^تغيّرت حالة الطلب #(\d+) قبل لحظات \(الحالة الآن: «(.+)»\)\.$/, (m, id, st) => 'The status of order #' + id + ' changed a moment ago (it is now: “' + T(st) + '”).'],
    [/^لا يمكن نقل الطلب من «(.+)» إلى هذه الحالة\.$/, (m, st) => 'The order can’t be moved from “' + T(st) + '” to this status.'],
  ];
  // Only for a piece of a list like "date · seller · delivery" (so normal sentences are never changed by them)
  const LIST_PATTERNS = [
    [/^من (.+)$/, 'from $1'],
  ];

  /* ============ the translating ============ */
  function whole(s, inList) {
    if (has(PHRASES, s)) return PHRASES[s];
    const lists = inList ? PATTERNS.concat(LIST_PATTERNS) : PATTERNS;
    for (let i = 0; i < lists.length; i++) {
      const m = s.match(lists[i][0]);
      if (m) {
        return typeof lists[i][1] === 'function' ? lists[i][1].apply(null, m) : s.replace(lists[i][0], lists[i][1]);
      }
    }
    return null;
  }

  /** English for an Arabic text, or null when there is nothing to translate. */
  function translate(raw) {
    const core = String(raw).replace(/\s+/g, ' ').trim();
    if (!AR.test(core)) return null;

    let out = whole(core, false);
    if (out === null && core.indexOf('·') !== -1) {      // "date · seller · delivery"
      let changed = false;
      const parts = core.split('·').map((p) => p.trim()).map((p) => {
        if (!p) return p;
        const r = whole(p, true);
        if (r === null) return p;
        changed = true;
        return r;
      });
      if (changed) out = parts.join(' · ').trim();
    }
    if (out === null) return null;
    return out.replace(/،/g, ',').replace(/؟/g, '?');
  }

  /* ============ the page ============ */
  const SKIP = 'script,style,noscript,textarea,[data-i18n],[data-no-tr]';
  const ATTRS = ['aria-label', 'placeholder', 'title'];
  const texts = new Map();   // text node -> its original Arabic text
  const attrs = [];          // [element, attribute, original value]
  const original = { title: document.title };

  const lang = () => (window.Hakora ? Hakora.lang : 'ar');

  function doText(node) {
    const parent = node.parentElement;
    if (!parent || parent.closest(SKIP)) return;
    const from = texts.has(node) ? texts.get(node) : node.nodeValue;
    if (!AR.test(from)) return;
    const out = translate(from);
    if (out === null) return;
    if (!texts.has(node)) texts.set(node, from);
    const lead = from.match(/^\s*/)[0];
    const trail = from.match(/\s*$/)[0];
    node.nodeValue = lead + out + trail;
  }

  function doAttrs(el) {
    ATTRS.forEach((name) => {
      if (!el.hasAttribute(name) || el.hasAttribute('data-i18n-' + (name === 'aria-label' ? 'aria' : name))) return;
      if (el.closest('[data-no-tr]')) return;
      const value = el.getAttribute(name);
      if (!AR.test(value)) return;
      const out = translate(value);
      if (out === null) return;
      attrs.push([el, name, value]);
      el.setAttribute(name, out);
    });
  }

  function translateTree(root) {
    if (root.nodeType === 3) { doText(root); return; }
    if (root.nodeType !== 1) return;
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
    let n;
    while ((n = walker.nextNode())) doText(n);
    if (root.matches && root.matches('[aria-label],[placeholder],[title]')) doAttrs(root);
    root.querySelectorAll('[aria-label],[placeholder],[title]').forEach(doAttrs);
  }

  function translateTitle() {
    const b = document.body;
    if (b.dataset.titleKey || b.dataset.productName) return; // those pages set their own title
    const t = original.title.split(' | ').map((p) => { const r = translate(p); return r === null ? p : r; });
    document.title = t.join(' | ');
  }

  function restore() {
    texts.forEach((orig, node) => { node.nodeValue = orig; });
    texts.clear();
    attrs.forEach((a) => a[0].setAttribute(a[1], a[2]));
    attrs.length = 0;
    const b = document.body;
    if (!b.dataset.titleKey && !b.dataset.productName) document.title = original.title;
  }

  function apply() {
    if (lang() === 'en') { translateTree(document.body); translateTitle(); } else { restore(); }
  }

  // Text added later by other scripts (e.g. the city list of the products page) is translated too.
  let pending = [];
  let queued = false;
  new MutationObserver((list) => {
    if (lang() !== 'en') return;
    list.forEach((m) => m.addedNodes.forEach((n) => pending.push(n)));
    if (queued) return;
    queued = true;
    requestAnimationFrame(() => {
      queued = false;
      const nodes = pending; pending = [];
      nodes.forEach((n) => { if (document.body.contains(n)) translateTree(n); });
    });
  }).observe(document.body, { childList: true, subtree: true });

  document.addEventListener('hakora:langchange', apply);
  apply();

  /** For other scripts: HakoraAuto.tr('كغ') -> 'kg' in English, the same text in Arabic. */
  window.HakoraAuto = { tr: (s) => { if (lang() !== 'en') return s; const r = translate(s); return r === null ? s : r; } };
})();