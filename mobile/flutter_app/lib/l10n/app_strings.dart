import 'package:flutter/widgets.dart';

const Map<String, String> _english = {
  'القائمة': 'Open navigation menu',
  'الإعدادات': 'Settings',
  'تحديث المشاريع': 'Refresh projects',
  'AI CREATOR STUDIO': 'AI CREATOR STUDIO',
  'الرئيسية': 'Home',
  'إنشاء': 'Create',
  'المهام': 'Projects',
  'المراجعة': 'Review',
  'الاستوديو': 'Studio',
  'مساحة العمل': 'WORKSPACE',
  'الأدوات': 'TOOLS',
  'تشخيص الجهاز': 'Device diagnostics',
  'مركز النماذج': 'Model center',
  'إعدادات CUTAWAN': 'CUTAWAN Settings',
  'أدوات التطبيق': 'App tools',
  'اللغة': 'Language',
  'حسب النظام': 'System default',
  'العربية': 'Arabic',
  'الإنجليزية': 'English',
  'المظهر وإمكانية الوصول': 'Appearance and accessibility',
  'وضع الألوان': 'Theme',
  'النظام': 'System',
  'فاتح': 'Light',
  'داكن': 'Dark',
  'اللون الأساسي': 'Primary colour',
  'الأحمر': 'Red',
  'الأزرق': 'Blue',
  'البرتقالي': 'Orange',
  'البنفسجي': 'Purple',
  'الأصفر': 'Yellow',
  'تقليل الحركة': 'Reduce motion',
  'تقليل الحركات والانتقالات داخل التطبيق.': 'Reduce animations and transitions throughout the app.',
  'تأكيد اللون الأساسي': 'Confirm primary colour',
  'هل تريد تطبيق اللون': 'Apply this colour',
  'تأكيد': 'Confirm',
  'إلغاء': 'Cancel',
  'تعذّر حفظ التفضيل على هذا الجهاز. لم يتغير الإعداد.': 'Could not save this preference on this device. The setting was not changed.',
  'الخصوصية والمعالجة': 'Privacy and processing',
  'المعالجة المحلية هي الوضع الافتراضي': 'Local processing is the default',
  'لا يغادر نص التفريغ الجهاز إلا عند اختيار الوضع السحابي وتفعيل الموافقة.': 'Transcript text stays on this device unless you choose cloud processing and explicitly enable consent.',
  'المعلومات القانونية': 'Legal information',
  'التراخيص والإشعارات': 'Licenses and notices',
  'مساحة عملك': 'Your workspace',
  'مرحباً بك في CUTAWAN': 'Welcome to CUTAWAN',
  'نظرة عامة': 'Overview',
  'المشاريع': 'Projects',
  'مكتملة': 'Completed',
  'قيد العمل': 'In progress',
  'تحتاج مراجعة': 'Needs review',
  'مسارات العمل': 'Workflows',
  'المهام والمشاريع': 'Jobs and projects',
  'تابع التقدم والأخطاء والمساحة المستخدمة': 'Track progress, errors, and storage usage.',
  'المراجعة والتحرير': 'Review and edit',
  'راجع التفريغ والاقتراحات وحرّر حدود المقاطع': 'Review the transcript and suggestions, then refine clip boundaries.',
  'المشاريع الأخيرة': 'Recent projects',
  'عرض الكل': 'View all',
  'مساحة تنزيلات CUTAWAN': 'CUTAWAN download storage',
  'حوّل الفيديو إلى قصة قصيرة متماسكة.': 'Turn a video into a coherent short story.',
  'استورد ملفك، ثم راجع التفريغ واللحظات المقترحة وعدّل المقاطع قبل التصدير.': 'Import a video, review its transcript and suggested moments, then refine clips before exporting.',
  'إنشاء مشروع جديد': 'Create a new project',
  'لا توجد مشاريع محفوظة بعد': 'No saved projects yet',
  'سيظهر سجل الفيديوهات هنا بعد استيراد أول مشروع.': 'Your video history will appear here after you import your first project.',
  'أضف الفيديو الأصلي': 'Add your source video',
  'ابدأ بملف واحد. بعد فحصه سننتقل إلى إعداد عدد المقاطع ومدتها ونسبة الإخراج.': 'Start with one file. After it is checked, set the number of clips, their duration, and the output aspect ratio.',
  'تنزيل الرابط': 'Download link',
  'اختيار فيديو': 'Choose video',
  'إلغاء التنزيل': 'Cancel download',
  'جارٍ اختيار الفيديو وفحص بياناته…': 'Selecting the video and checking its details…',
  'المصادر المتاحة: ملفات الجهاز وروابط HTTP/HTTPS المباشرة لملفات الفيديو. روابط YouTube وTwitch وVimeo والمنصات التي تتطلب تجاوز قيود الوصول غير مدعومة حاليًا.': 'Supported sources: files on this device and direct HTTP/HTTPS video-file URLs. YouTube, Twitch, Vimeo, and services that require bypassing access restrictions are not currently supported.',
  'المصدر المختار': 'Selected source',
  'متابعة إلى إعدادات المقاطع': 'Continue to clip settings',
  'اضبط المقاطع قبل الإنشاء': 'Configure clips before creating the project',
  'راجع الإعدادات قبل إنشاء المشروع. سيحتفظ المشروع بها لاستخدامها في مسار المعالجة.': 'Review these settings before creating the project. They will be saved with the project and used by the processing workflow.',
  'عدد المقاطع المطلوبة': 'Number of clips',
  'المدة المستهدفة': 'Target duration',
  'نسبة أبعاد الفيديو': 'Video aspect ratio',
  'جودة الإخراج': 'Output quality',
  'إنشاء الترجمة النصية': 'Generate captions',
  'تفريغ الكلام وتوليد توقيت الكلمات وتركيب الترجمة على المقاطع.': 'Transcribe speech, generate word timings, and burn captions into the clips.',
  'نمط الترجمة': 'Caption style',
  'حركة الكلمات': 'Word animation',
  'تحليل التأطير التلقائي': 'Automatic reframing analysis',
  'يحلل CUTAWAN الإطارات ويضع خطة للتأطير عند توفر دليل بصري كافٍ. تعمل هذه الخطوة تلقائيًا حاليًا، ولا تعني التعرّف المؤكد على المتحدث النشط.': 'CUTAWAN analyses frames and plans reframing when enough visual evidence is available. This step currently runs automatically and does not confirm who is speaking.',
  'ملخص المشروع': 'Project summary',
  'العودة للفيديو': 'Back to video',
  'بعد الحفظ ستنتقل إلى المراجعة لتشغيل التحليل ومتابعة المقاطع والتصدير.': 'After saving, you will move to Review to run analysis, inspect clips, and export.',
  'مشروع فيديو جديد': 'New video project',
  'من المصدر إلى مقاطع تستحق المشاهدة.': 'From source video to clips worth watching.',
  'الكل': 'All',
  'النشطة': 'Active',
  'تحتاج متابعة': 'Needs attention',
  'توقف بعد إغلاق التطبيق': 'Stopped after the app was closed',
  'إخراج المقاطع': 'Export clips',
  'المصدر مستورد': 'Source imported',
  'جاهز': 'Ready',
  'في قائمة الانتظار': 'Queued',
  'فحص مصدر الفيديو': 'Check video source',
  'تفريغ الكلام': 'Transcribe speech',
  'اكتشاف المقاطع': 'Detect clips',
  'تحليل التأطير': 'Reframing analysis',
  'إعداد الترجمة': 'Prepare captions',
  'إخراج الفيديو': 'Export video',
  'التحقق من الملفات': 'Verify files',
  'اكتملت المعالجة': 'Processing complete',
  'أوقفها المستخدم': 'Stopped by user',
  'مشروع محفوظ سابقاً': 'Previously saved project',
  'فتح المراجعة لبدء المعالجة': 'Open Review to start processing',
  'عرض المراجعة وحالة التنفيذ': 'View review and processing status',
  'عرض النتائج': 'View results',
  'فتح المراجعة للاستئناف': 'Open Review to resume',
  'حذف المشروع': 'Delete project',
  'سيُحذف المشروع ونسخة الفيديو التي نزّلها Cutawan من مساحة التطبيق. لا يمكن التراجع عن ذلك.': 'The project and the video copy downloaded by CUTAWAN will be deleted from app storage. This cannot be undone.',
  'سيُحذف سجل المشروع فقط. ملفك الأصلي في مزود الملفات لن يتغير.': 'Only the project record will be deleted. Your original file in the file provider will not be changed.',
  'حذف': 'Delete',
  'تم حذف سجل المشروع من الجهاز.': 'The project record was deleted from this device.',
  'قيد التنفيذ': 'In progress',
  'جاهزة': 'Ready',
  'تعذّر قراءة مساحة التخزين': 'Could not read storage usage',
  'جارٍ حساب المساحة…': 'Calculating storage…',
  'تحديث المشاريع والمساحة': 'Refresh projects and storage',
  'لم تبدأ المعالجة بعد': 'Processing has not started yet',
  'يتم تحديث الحالة مع تقدم المعالجة.': 'Status updates as processing progresses.',
  'احتفظ التطبيق بالمرحلة السابقة؛ افتح المراجعة لمحاولة الاستئناف.': 'The app preserved the previous stage. Open Review to try resuming.',
  'يمكن العودة إلى المراجعة وتشغيل خط المعالجة مجدداً.': 'Return to Review and run the processing workflow again.',
  'اكتملت المعالجة؛ افتح المراجعة لمشاهدة المقاطع المُخرجة.': 'Processing is complete. Open Review to view the exported clips.',
  'المشروع محفوظ وجاهز لبدء خط المعالجة من صفحة المراجعة.': 'The project is saved and ready to start processing from the Review page.',
  'مركز المهام': 'Project center',
  'متابعة المعالجة': 'Track processing',
  'راقب كل مشروع، وافهم المرحلة الحالية، ثم افتح المراجعة للبدء أو الاستئناف.': 'Monitor each project, understand its current stage, and open Review to start or resume.',
  'ابحث باسم المشروع أو ملف الفيديو': 'Search by project or video name',
  'مسح البحث': 'Clear search',
  'تحديث': 'Refresh',
  'لا توجد مهام بعد': 'No projects yet',
  'أنشئ مشروعاً من صفحة الإنشاء؛ سيظهر هنا وتتابع حالته وخطوات معالجته.': 'Create a project on the Create page. It will appear here with its status and processing steps.',
  'إنشاء مشروع': 'Create project',
  'لا توجد مشاريع تطابق عوامل التصفية الحالية.': 'No projects match the current filters.',
  'مسح البحث والتصفية': 'Clear search and filters',
  'حذف الفيديو المصدّر؟': 'Delete exported video?',
  'سيُحذف ملف MP4 من مساحة مخرجات CUTAWAN على الجهاز، كما سيُزال سجلّه من المشروع. لا يمكن التراجع عن هذا الإجراء.': 'The MP4 file will be deleted from CUTAWAN output storage and its record removed from the project. This cannot be undone.',
  'حذف الملف': 'Delete file',
  'تم حذف الفيديو وسجل التصدير.': 'The video and export record were deleted.',
  'فتح الفيديو': 'Open video',
  'مشاركة': 'Share',
  'تنظيف النسخ السابقة': 'Clean up previous exports',
  'فشل فحص مصدر الفيديو': 'Video source check failed',
  'إعادة تصدير المقطع؟': 'Re-export this clip?',
  'سيُنشأ ملف جديد ويُتحقق من فك ترميزه بالكامل. ستبقى النسخة الحالية متاحة حتى ينجح البديل؛ وأي نسخة قديمة يتعذر حذفها ستبقى ظاهرة للتنظيف.': 'A new file will be created and fully checked by decoding it. The current version stays available until the replacement succeeds. Any old copy that cannot be deleted will remain listed for cleanup.',
  'إعادة التصدير': 'Re-export',
  'فحص توفر الفيديو': 'Check video availability',
  'أدوات المراحل اليدوية': 'Manual stage tools',
  'إعادة تنفيذ خطوة محددة عند الحاجة': 'Re-run a specific step when needed',
  'إعادة التفريغ': 'Re-transcribe',
  'إعادة تحليل التأطير': 'Re-analyse framing',
  'إعادة اكتشاف المقاطع': 'Re-detect clips',
  'اكتشاف المقاطع متاح بعد وجود تفريغ بتوقيت كلمات موثوق.': 'Clip detection is available after a reliable word-timed transcript has been created.',
  'سيظهر النص هنا بعد إتمام التفريغ الصوتي.': 'The transcript will appear here after transcription is complete.',
  'خطة التأطير': 'Reframing plan',
  'سيظهر ملخص التأطير هنا بعد التحليل.': 'The reframing summary will appear here after analysis.',
  'التحليل البصري يتتبع موضع الوجه الأمامي فقط؛ لا يثبت هوية المتحدث النشط من الصوت والصورة.': 'Visual analysis tracks only the front-facing face position; it does not identify the active speaker from audio and video.',
  'المقاطع المكتشفة': 'Detected clips',
  'تحرير تسلسل المقاطع والمسارات': 'Edit clip sequence and tracks',
  'ستظهر المقاطع هنا بعد اكتمال التفريغ واكتشاف اللحظات المناسبة.': 'Clips will appear here after transcription and detection finish.',
  'لم يعثر التحليل على مقاطع مكتملة ضمن المدة المحددة. لم تتم إضافة مقاطع وهمية.': 'Analysis found no complete clips within the selected duration. No placeholder clips were added.',
  'فتح المحرر': 'Open editor',
  'الفيديوهات المصدّرة': 'Exported videos',
  'ستظهر هنا ملفات MP4 التي اجتازت فحص التحقق الكامل بعد التصدير.': 'MP4 files that pass full post-export verification will appear here.',
  'راجع النتائج قبل إخراجها': 'Review results before exporting',
  'تابع تقدم التحليل، افحص المقاطع المكتشفة، ثم افتح المحرر عند الحاجة.': 'Track analysis, inspect detected clips, and open the editor when needed.',
  'أنشئ مشروعاً أو اختر مشروعاً أولاً لحفظ الإعدادات.': 'Create or select a project before saving settings.',
  'لا يوجد تفريغ موثوق لهذا المشروع؛ ستُستخدم كلمات تجريبية في المعاينة فقط.': 'This project has no reliable transcript. Sample words will be used for preview only.',
  'المعاينة تعرض كلمات التفريغ المحفوظة. مزامنة العرض مع فيديو حي ليست جزءاً من هذه الصفحة.': 'The preview uses saved transcript words. Live video playback synchronisation is not part of this page.',
  'اختيار النمط يحمّل إعداداته الابتدائية، ويمكن تخصيص الخط والألوان والموضع بعد ذلك.': 'Selecting a style loads its initial settings. You can then customise the font, colours, and position.',
  'نص عريض': 'Bold text',
  'أحرف كبيرة للإنجليزية': 'Uppercase English',
  'إظهار إطار الأمان': 'Show safe frame',
  'مختبر الهوية النصية': 'Caption style lab',
  'اضبط شكل الكلمات وتوقيتها ثم احفظ الإعدادات داخل المشروع الذي تختاره.': 'Adjust the appearance and timing of words, then save settings to your selected project.',
  'إظهار الترجمة في تصدير الفيديو': 'Burn captions into exported video',
  'عند الإيقاف تبقى إعدادات النمط محفوظة دون حرق الكلمات داخل MP4.': 'When disabled, style settings are saved but captions are not burned into the MP4.',
  'اتجاه معاينة النص': 'Text preview direction',
  'العربية · من اليمين إلى اليسار': 'Arabic · right to left',
  'محرر المقطع': 'Clip editor',
  'تحرير المقطع المحدد': 'Edit selected clip',
  'الإعدادات النصية ونسبة الإخراج مشتركة على مستوى المشروع، أما القص ونقطة التركيز فمحفوظان لهذا المقطع وحده.': 'Caption settings and output ratio are shared by the project. Trimming and focus position are saved for this clip only.',
  'لا توجد توقيتات كلمات موثوقة لهذا المشروع؛ لن تُنشأ ترجمة متزامنة حتى يكتمل التفريغ المحلي.': 'This project has no reliable word timings. Synchronized captions will not be created until local transcription is complete.',
  'نطاق القص غير صالح.': 'The trim range is invalid.',
  'تعيين البداية هنا': 'Set start here',
  'تعيين النهاية هنا': 'Set end here',
  'يمكن ضبط كل تلاشي حتى 1.5 ثانية، ويُحفظ مع إعدادات هذا المقطع فقط.': 'Each fade can be set up to 1.5 seconds and is saved only with this clip.',
  'نسبة الإخراج': 'Output ratio',
  'طريقة التأطير': 'Framing mode',
  'مركز القص الأفقي': 'Horizontal crop center',
  'مركز القص العمودي': 'Vertical crop center',
  'إطارات التركيز': 'Focus keyframes',
  'يتم توليد الترجمة من توقيتات Whisper المحفوظة.': 'Captions are generated from saved Whisper timings.',
  'أنماط النص': 'Text styles',
  'لون النص': 'Text colour',
  'لون الكلمة النشطة': 'Active word colour',
  'مزامنة التوقيت': 'Timing offset',
  'النماذج المحلية': 'Local models',
  'طريقة المعالجة': 'Processing mode',
  'محلي': 'Local',
  'سحابي': 'Cloud',
  'السماح بإرسال نص التفريغ إلى مزوّد خارجي': 'Allow transcript text to be sent to an external provider',
  'يُرسل نص التفريغ فقط، دون ملف الفيديو أو مفتاح API.': 'Only transcript text is sent, not the video file or API key.',
  'المزوّد الخارجي': 'External provider',
  'المزوّد': 'Provider',
  'عنوان الخدمة': 'Service URL',
  'حفظ': 'Save',
  'حذف المفتاح': 'Delete key',
  'جلب النماذج': 'Fetch models',
  'اختبار الاتصال': 'Test connection',
  'تحديث حالة النماذج': 'Refresh model status',
  'إزالة': 'Remove',
  'نسخ التقرير': 'Copy report',
  'تعذّر جمع بيانات الجهاز': 'Could not collect device information',
  'إعادة المحاولة': 'Try again',
  'معلومات الجهاز': 'Device information',
  'البطارية والذاكرة': 'Battery and memory',
  'إعادة الفحص': 'Recheck',
  'غير متاح': 'Unavailable',
  'طبيعي': 'Normal',
  'خفيف': 'Light',
  'متوسط': 'Moderate',
  'مرتفع': 'High',
  'حرج': 'Critical',
  'طارئ': 'Emergency',
  'إيقاف حراري': 'Thermal shutdown',
  'الانتقال إلى نهاية المقطع': 'Seek to end of clip',
  'الانتقال إلى بداية المقطع': 'Seek to start of clip',
  'تلاشي الصورة': 'Video fade',
  'تلاشي الدخول': 'Fade in',
  'تلاشي الخروج': 'Fade out',
  'عمودي 9:16': 'Portrait 9:16',
  'مربع 1:1': 'Square 1:1',
  'أفقي 16:9': 'Landscape 16:9',
  'أصلية': 'Original',
  'الإطار كاملاً': 'Fit full frame',
  'تركيز يدوي': 'Manual focus',
  'تلقائي': 'Automatic',
  'تشغيل': 'Play',
  'إيقاف مؤقت': 'Pause',
  'تسلسل المقاطع والمسارات': 'Clip sequence and tracks',
  'حفظ التسلسل': 'Save sequence',
  'إضافة مسار': 'Add track',
  'فيديو': 'Video',
  'صوت': 'Audio',
  'طبقة': 'Overlay',
  'تصدير MP4 مركّب': 'Export combined MP4',
  'إلغاء التصدير': 'Cancel export',
};

const Map<String, String> _pageEnglish = {
  "مشروع فيديو جديد": "New video project",
  "من المصدر إلى مقاطع تستحق المشاهدة.": "From source video to clips worth watching.",
  "لا توجد مشاريع تطابق عوامل التصفية الحالية.": "No projects match the current filters.",
  "مسح البحث والتصفية": "Clear search and filters",
  "مساحة عملك": "Your workspace",
  "مرحباً بك في CUTAWAN": "Welcome to CUTAWAN",
  "عرض الكل": "View all",
  "مساحة تنزيلات Cutawan": "CUTAWAN download storage",
  "حوّل الفيديو إلى قصة قصيرة متماسكة.": "Turn your video into a coherent short story.",
  "استورد ملفك، ثم راجع التفريغ واللحظات المقترحة وعدّل المقاطع قبل التصدير.": "Import a video, review the transcript and suggested moments, then refine clips before exporting.",
  "لا توجد مشاريع محفوظة بعد": "No saved projects yet",
  "سيظهر سجل الفيديوهات هنا بعد استيراد أول مشروع.": "Your video history will appear here after you import your first project.",
  "أضف الفيديو الأصلي": "Add your source video",
  "ابدأ بملف واحد. بعد فحصه سننتقل إلى إعداد عدد المقاطع ومدتها ونسبة الإخراج.": "Start with one file. After it is checked, set the number of clips, their duration, and the output aspect ratio.",
  "تنزيل الرابط": "Download link",
  "اختيار فيديو": "Choose video",
  "إلغاء التنزيل": "Cancel download",
  "جارٍ اختيار الفيديو وفحص بياناته…": "Selecting the video and checking its details…",
  "المصادر المتاحة: ملفات الجهاز وروابط HTTP/HTTPS المباشرة لملفات الفيديو. روابط YouTube وTwitch وVimeo والمنصات التي تتطلب تجاوز قيود الوصول غير مدعومة حاليًا.": "Supported sources: files on this device and direct HTTP/HTTPS video-file URLs. YouTube, Twitch, Vimeo, and services that require bypassing access restrictions are not currently supported.",
  "المصدر المختار": "Selected source",
  "متابعة إلى إعدادات المقاطع": "Continue to clip settings",
  "اضبط المقاطع قبل الإنشاء": "Configure clips before creating the project",
  "راجع الإعدادات قبل إنشاء المشروع. سيحتفظ المشروع بها لاستخدامها في مسار المعالجة.": "Review these settings before creating the project. They will be saved with the project and used by the processing workflow.",
  "عدد المقاطع المطلوبة": "Number of clips",
  "المدة المستهدفة": "Target duration",
  "نسبة أبعاد الفيديو": "Video aspect ratio",
  "جودة الإخراج": "Output quality",
  "إنشاء الترجمة النصية": "Generate captions",
  "تفريغ الكلام وتوليد توقيت الكلمات وتركيب الترجمة على المقاطع.": "Transcribe speech, generate word timings, and burn captions into the clips.",
  "نمط الترجمة": "Caption style",
  "حركة الكلمات": "Word animation",
  "تحليل التأطير التلقائي": "Automatic reframing analysis",
  "يحلل CUTAWAN الإطارات ويضع خطة للتأطير عند توفر دليل بصري كافٍ. تعمل هذه الخطوة تلقائيًا حاليًا، ولا تعني التعرّف المؤكد على المتحدث النشط.": "CUTAWAN analyses frames and plans reframing when enough visual evidence is available. This step currently runs automatically and does not confirm who is speaking.",
  "ملخص المشروع": "Project summary",
  "العودة للفيديو": "Back to video",
  "بعد الحفظ ستنتقل إلى المراجعة لتشغيل التحليل ومتابعة المقاطع والتصدير.": "After saving, you will move to Review to run analysis, inspect clips, and export.",
  "الكل": "All",
  "النشطة": "Active",
  "حذف المشروع": "Delete project",
  "تم حذف سجل المشروع من الجهاز.": "The project record was deleted from this device.",
  "متابعة المعالجة": "Track processing",
  "راقب كل مشروع، وافهم المرحلة الحالية، ثم افتح المراجعة للبدء أو الاستئناف.": "Monitor each project, understand its current stage, and open Review to start or resume.",
  "تحديث": "Refresh",
  "حذف الفيديو المصدّر؟": "Delete exported video?",
  "سيُحذف ملف MP4 من مساحة مخرجات CUTAWAN على الجهاز، كما سيُزال سجلّه من المشروع. لا يمكن التراجع عن هذا الإجراء.": "The MP4 file will be deleted from CUTAWAN output storage and its record removed from the project. This cannot be undone.",
  "حذف الملف": "Delete file",
  "تم حذف الفيديو وسجل التصدير.": "The video and export record were deleted.",
  "فتح الفيديو": "Open video",
  "مشاركة": "Share",
  "تنظيف النسخ السابقة": "Clean up previous exports",
  "إعادة تصدير المقطع؟": "Re-export this clip?",
  "سيُنشأ ملف جديد ويُتحقق من فك ترميزه بالكامل. ستبقى النسخة الحالية متاحة حتى ينجح البديل؛ وأي نسخة قديمة يتعذر حذفها ستبقى ظاهرة للتنظيف.": "A new file will be created and fully checked by decoding it. The current version stays available until the replacement succeeds. Any old copy that cannot be deleted will remain listed for cleanup.",
  "إعادة التصدير": "Re-export",
  "فحص توفر الفيديو": "Check video availability",
  "أدوات المراحل اليدوية": "Manual stage tools",
  "إعادة تنفيذ خطوة محددة عند الحاجة": "Re-run a specific step when needed",
  "إعادة التفريغ": "Re-transcribe",
  "إعادة تحليل التأطير": "Re-analyse framing",
  "إعادة اكتشاف المقاطع": "Re-detect clips",
  "اكتشاف المقاطع متاح بعد وجود تفريغ بتوقيت كلمات موثوق.": "Clip detection is available after a reliable word-timed transcript has been created.",
  "سيظهر النص هنا بعد إتمام التفريغ الصوتي.": "The transcript will appear here after transcription is complete.",
  "خطة التأطير": "Reframing plan",
  "سيظهر ملخص التأطير هنا بعد التحليل.": "The reframing summary will appear here after analysis.",
  "التحليل البصري يتتبع موضع الوجه الأمامي فقط؛ لا يثبت هوية المتحدث النشط من الصوت والصورة.": "Visual analysis tracks only the front-facing face position; it does not identify the active speaker from audio and video.",
  "المقاطع المكتشفة": "Detected clips",
  "تحرير تسلسل المقاطع والمسارات": "Edit clip sequence and tracks",
  "ستظهر المقاطع هنا بعد اكتمال التفريغ واكتشاف اللحظات المناسبة.": "Clips will appear here after transcription and detection finish.",
  "لم يعثر التحليل على مقاطع مكتملة ضمن المدة المحددة. لم تتم إضافة مقاطع وهمية.": "Analysis found no complete clips within the selected duration. No placeholder clips were added.",
  "فتح المحرر": "Open editor",
  "الفيديوهات المصدّرة": "Exported videos",
  "ستظهر هنا ملفات MP4 التي اجتازت فحص التحقق الكامل بعد التصدير.": "MP4 files that pass full post-export verification will appear here.",
  "راجع النتائج قبل إخراجها": "Review results before exporting",
  "تابع تقدم التحليل، افحص المقاطع المكتشفة، ثم افتح المحرر عند الحاجة.": "Track analysis, inspect detected clips, and open the editor when needed.",
  "أنشئ مشروعاً أو اختر مشروعاً أولاً لحفظ الإعدادات.": "Create or select a project before saving settings.",
  "لا يوجد تفريغ موثوق لهذا المشروع؛ ستُستخدم كلمات تجريبية في المعاينة فقط.": "This project has no reliable transcript. Sample words will be used for preview only.",
  "المعاينة تعرض كلمات التفريغ المحفوظة. مزامنة العرض مع فيديو حي ليست جزءاً من هذه الصفحة.": "The preview uses saved transcript words. Live video playback synchronisation is not part of this page.",
  "اختيار النمط يحمّل إعداداته الابتدائية، ويمكن تخصيص الخط والألوان والموضع بعد ذلك.": "Selecting a style loads its initial settings. You can then customise the font, colours, and position.",
  "نص عريض": "Bold text",
  "أحرف كبيرة للإنجليزية": "Uppercase English",
  "إظهار إطار الأمان": "Show safe frame",
  "القيمة تحفظ داخل المشروع وتؤثر في توقيت الكلمات المُصدّرة. المعاينة التجريبية لا تستبدل تشغيل الفيديو.": "This value is saved with the project and affects exported word timing. The sample preview does not replace video playback.",
  "مختبر الهوية النصية": "Caption style lab",
  "اضبط شكل الكلمات وتوقيتها ثم احفظ الإعدادات داخل المشروع الذي تختاره.": "Adjust the appearance and timing of words, then save settings to your selected project.",
  "إظهار الترجمة في تصدير الفيديو": "Burn captions into exported video",
  "عند الإيقاف تبقى إعدادات النمط محفوظة دون حرق الكلمات داخل MP4.": "When disabled, style settings are saved but captions are not burned into the MP4.",
  "اتجاه معاينة النص": "Text preview direction",
  "نُسخ تقرير الجهاز": "Device report copied",
  "نسخ التقرير": "Copy report",
  "تعذّر جمع بيانات الجهاز": "Could not collect device information",
  "إعادة المحاولة": "Try again",
  "مركز النماذج": "Model center",
  "النماذج المحلية": "Local models",
  "طريقة المعالجة": "Processing mode",
  "محلي": "Local",
  "سحابي": "Cloud",
  "السماح بإرسال نص التفريغ إلى مزوّد خارجي": "Allow transcript text to be sent to an external provider",
  "يُرسل نص التفريغ فقط، دون ملف الفيديو أو مفتاح API.": "Only transcript text is sent, not the video file or API key.",
  "المزوّد الخارجي": "External provider",
  "حفظ": "Save",
  "حذف المفتاح": "Delete key",
  "جلب النماذج": "Fetch models",
  "اختبار الاتصال": "Test connection",
  "تحديث حالة النماذج": "Refresh model status",
  "إزالة": "Remove",
  "استخراج الإطارات": "Extract frames",
  "وصلت إلى الحد الأقصى وهو 120 إطار تركيز.": "You have reached the limit of 120 focus keyframes.",
  "نطاق القص غير صالح.": "The trim range is invalid.",
  "حُفظت تعديلات المقطع والتأطير والترجمة. أعد تشغيل المعالجة لتحديث ملف التصدير.": "Clip, framing, and caption edits were saved. Run processing again to update the export.",
  "تعيين البداية هنا": "Set start here",
  "تعيين النهاية هنا": "Set end here",
  "يمكن ضبط كل تلاشي حتى 1.5 ثانية، ويُحفظ مع إعدادات هذا المقطع فقط.": "Each fade can be set up to 1.5 seconds and is saved only with this clip.",
  "نسبة الإخراج": "Output ratio",
  "طريقة التأطير": "Framing mode",
  "إظهار الترجمة في التصدير": "Burn captions into export",
  "يتم توليد الترجمة من توقيتات Whisper المحفوظة.": "Captions are generated from saved Whisper timings.",
  "أنماط النص": "Text styles",
  "لون النص": "Text colour",
  "لون الكلمة النشطة": "Active word colour",
  "لا توجد توقيتات كلمات موثوقة لهذا المشروع؛ لن تُنشأ ترجمة متزامنة حتى يكتمل التفريغ المحلي.": "This project has no reliable word timings. Synchronized captions will not be created until local transcription is complete.",
  "محرر المقطع": "Clip editor",
  "تحرير المقطع المحدد": "Edit selected clip",
  "الإعدادات النصية ونسبة الإخراج مشتركة على مستوى المشروع، أما القص ونقطة التركيز فمحفوظان لهذا المقطع وحده.": "Caption settings and output ratio are shared by the project. Trimming and focus position are saved for this clip only.",
  "تعذّر فتح معاينة الفيديو": "Could not open video preview",
  "اختر مقطعاً من النتائج المحفوظة": "Choose a clip from saved results",
  "لا توجد مقاطع في هذا المسار بعد.": "This track has no clips yet.",
  "بدون انتقال": "No transition",
  "تعتيم 500 ms": "Fade to black · 500 ms",
  "تعتيم 800 ms": "Fade to black · 800 ms",
  "تعتيم 1200 ms": "Fade to black · 1200 ms",
  "تسلسل المقاطع والمسارات": "Clip sequence and tracks",
  "رتّب المقاطع على المسارات ثم صدّرها كفيديو واحد عبر Media3. يمكن إضافة تعتيم بصري إلى الأسود بين مقطعين متجاورين.": "Arrange clips on tracks, then export them as one video using Media3. You can add a visual fade to black between adjacent clips.",
  "انتقال التعتيم يعمل بصرياً بين المقاطع المتجاورة، ولا يغيّر مدة التسلسل. الصوت يبقى بقطع مباشر؛ لا تدعم Media3 حالياً Crossfade للصوت أو الصورة، ولا تتوفر معاينة متزامنة متعددة المسارات.": "The fade transition is visual between adjacent clips and does not change sequence duration. Audio remains hard-cut. Media3 does not currently support audio or video crossfades or synchronized multi-track preview.",
  "إضافة مسار": "Add track",
  "فيديو": "Video",
  "صوت": "Audio",
  "طبقة": "Overlay",
  "إلغاء التصدير": "Cancel export",
  "الشركة والطراز": "Manufacturer and model",
  "إصدار Android": "Android version",
  "أنوية المعالج": "CPU cores",
  "إصدار التطبيق": "App version",
  "إجمالي RAM": "Total RAM",
  "مستوى البطارية": "Battery level",
  "حرارة البطارية": "Battery temperature",
  "الحالة الحرارية": "Thermal state",
  "حالة الذاكرة المنخفضة": "Low-memory state",
  "نعم": "Yes",
  "حُفظت إعدادات المشروع. الحركة المختارة للمعاينة فقط؛ سيستخدم MP4 تأثير Static حتى يتوفر دعمها في التصدير.": "Project settings saved. The selected animation is preview-only; MP4 export will use the static effect until animation export is supported.",
  "تم حفظ إعدادات Caption Studio في المشروع المحدد.": "Caption Studio settings were saved to the selected project.",
  "المشروع المستهدف": "Target project",
  "لا يوجد مشروع محدد": "No project selected",
  "تحميل الإعدادات المحفوظة مجدداً": "Reload saved settings",
  "معاينة متزامنة مع الكلمات": "Word-synchronised preview",
  "الأنماط البصرية": "Visual styles",
  "الحركة ومعاينة الدخول": "Motion and entrance preview",
  "الخط والتنسيق": "Typography and formatting",
  "عائلة الخط": "Font family",
  "ألوان الترجمة": "Caption colours",
  "خلفية صندوق التمييز": "Highlight box background",
  "مزامنة الكلمات": "Word synchronisation",
  "لا توجد مشاريع بعد": "No projects yet",
  "يمكنك استكشاف المعاينة والأنماط الآن، ثم اختيار مشروع لحفظ إعدادات الترجمة داخله.": "Explore the preview and styles now, then select a project to save its caption settings.",
  "حفظ الإعدادات في المشروع المحدد": "Save settings to the selected project",
  "جارٍ الحفظ…": "Saving…",
  "إخفاء التوضيح": "Hide explanation",
  "عرض التوضيح": "Show explanation",
  "إطارات الخط الزمني": "Timeline frames",
  "صور مصغرة من الفيديو الأصلي؛ اضغط على أي إطار للانتقال إلى توقيته.": "Thumbnails from the source video. Tap a frame to seek to its timestamp.",
  "إعادة استخراج الإطارات": "Extract frames again",
  "معاينة المقطع": "Clip preview",
  "العودة إلى بداية المقطع": "Return to the clip start",
  "تحديد المدة": "Set duration",
  "اسحب نقطتي البداية والنهاية أو ثبّتهما من موضع التشغيل الحالي.": "Drag the start and end handles, or set them at the current playback position.",
  "تلاشي بصري تدريجي من الأسود عند البداية وإلى الأسود عند النهاية. لا يغيّر مستوى الصوت.": "A gradual visual fade from black at the start and back to black at the end. Audio volume is unchanged.",
  "التأطير ونقطة التركيز": "Framing and focus point",
  "تحكّم في طريقة ملاءمة المشهد داخل إطار الإخراج.": "Control how the scene fits inside the output frame.",
  "يستخدم التصدير مسار التأطير المحفوظ من تحليل المشهد. إذا غُيّرت النسبة فسيعاد التحليل عند تشغيل المعالجة.": "Export uses the framing path saved by scene analysis. Changing the aspect ratio triggers a new analysis when processing runs.",
  "يحافظ التصدير على المشهد كاملاً مع ملاءمته داخل النسبة المختارة.": "Export keeps the full scene visible and fits it inside the selected aspect ratio.",
  "الترجمة والمظهر": "Captions and appearance",
  "معاينة الكلمات بتوقيتها، ثم تخصيص الهوية والحركة.": "Preview the timed words, then customise their style and motion.",
  "حفظ التعديلات": "Save changes",
  "مشغل الفيديو غير متاح.": "Video player is unavailable.",
  "بيانات المقطع": "Clip details",
  "يُحفظ العنوان مع نتيجة هذا المقطع فقط.": "The title is saved only with this clip's result.",
  "اسم المقطع": "Clip name",
  "جارٍ حفظ التعديلات…": "Saving changes…",
  "حفظ والعودة إلى المراجعة": "Save and return to Review",
  "مقطع مقترح": "Suggested clip",
  "انتقال بصري إلى المقطع التالي": "Visual transition to the next clip",
  "تقديم 0.5 ثانية": "Advance 0.5 seconds",
  "تأخير 0.5 ثانية": "Go back 0.5 seconds",
  "إزالة المقطع من التسلسل": "Remove clip from sequence",
  "جارٍ تصدير المسارات…": "Exporting tracks…",
  "تحديث مساحة التخزين": "Refresh storage",
  "تغيير الفيديو": "Change video",
  "01 / مصدر الفيديو": "01 / Video source",
  "رابط ملف الفيديو المباشر": "Direct video file URL",
  "02 / إعداد المشروع": "02 / Project setup",
  "تلقائي حسب اكتمال اللحظة": "Automatic, based on moment boundaries",
  "15–30 ثانية": "15–30 seconds",
  "30–45 ثانية": "30–45 seconds",
  "30–60 ثانية": "30–60 seconds",
  "60–90 ثانية": "60–90 seconds",
  "أقل مدة (ثانية)": "Minimum duration (seconds)",
  "أقصى مدة (ثانية)": "Maximum duration (seconds)",
  "الأصلية": "Original",
  "عدد المقاطع": "Clip count",
  "المدة": "Duration",
  "نسبة الأبعاد": "Aspect ratio",
  "الترجمة النصية": "Captions",
  "مفعّلة": "Enabled",
  "متوقفة": "Off",
  "الحركة": "Motion",
  "إنشاء المشروع": "Create project",
  "تم حفظ الإيقاف وإرسال أمر إلغاء عامل الخلفية لهذا المشروع.": "The stop request was saved and a cancellation command was sent to this project's background worker.",
  "تم حفظ طلب الإيقاف؛ لم يتأكد الاتصال بعامل الخلفية، وستُراجع حالة المهمة عند العودة إلى التطبيق.": "The stop request was saved, but the background worker did not confirm it. The job status will be checked when you return to the app.",
  "جارٍ الإيقاف…": "Stopping…",
  "إيقاف المعالجة": "Stop processing",
  "تفاصيل معرّف المهمة": "Job ID details",
  "تغيير أداة التفريغ": "Change transcription tool",
  "تغيير أداة التعليق التحريري": "Change editorial annotation tool",
  "تأكيد التبديل": "Confirm change",
  "اختيار الأداة لكل مهمة": "Choose a tool for each task",
  "اختر الأداة المناسبة لكل وظيفة، أو اترك الوضع تلقائياً ليستخدم CUTAWAN أفضل خيار متاح مع احترام موافقات الخصوصية.": "Choose the right tool for each task, or leave it on Automatic so CUTAWAN selects the best available option while respecting privacy consent.",
  "أداة استخراج الكلمات والتوقيت": "Word and timing extraction tool",
  "تلقائي — الأفضل حسب الجهاز والاتصال": "Automatic — best for this device and connection",
  "Whisper — محلي على الجهاز": "Whisper — runs locally on this device",
  "Deepgram — سحابي": "Deepgram — cloud",
  "أداة التعليق واقتراح العناوين": "Annotation and title suggestion tool",
  "تلقائي — محلي أولاً ثم سحابي عند الحاجة": "Automatic — local first, then cloud when needed",
  "Qwen — محلي على الجهاز": "Qwen — runs locally on this device",
  "النموذج السحابي المحدد أدناه": "Cloud model selected below",
  "Deepgram — تفريغ صوتي بتوقيت الكلمات": "Deepgram — speech transcription with word-level timing",
  "الحصول على المفتاح": "Get API key",
  "لم تُمنح أذونات الإشعارات. سيستمر تنزيل النموذج في الخلفية، لكن قد لا يظهر إشعار التقدم.": "Notification permission was not granted. The model download will continue in the background, but its progress notification may not appear.",
  "إعدادات الإشعارات": "Notification settings",
  "أُرسل طلب إلغاء التنزيل.": "A download cancellation request was sent.",
  "تأكيد إضافة النموذج": "Confirm adding model",
  "هل تريد إضافة النموذج التالي إلى قائمة النماذج؟": "Do you want to add this model to your model list?",
  "المستودع موجود في Hugging Face Hub، لكن لم يؤكد Router وجود مزوّد محادثة مباشر له. يمكنك إضافته كمرشح، لكن يجب أن ينجح اختبار الاتصال قبل استخدامه.": "The repository exists on the Hugging Face Hub, but the Router did not confirm a live chat provider. You can add it as a candidate, but the connection test must pass before use.",
  "الإضافة تحفظ اختيارك فقط؛ اختبر الاتصال قبل استخدام النموذج في المعالجة.": "Adding only saves your selection; test the connection before using the model for processing.",
  "نموذج تم العثور عليه": "Model candidate found",
  "هذا النموذج مُدرج في Hugging Face Inference Providers. المزوّدون: ": "This model is listed by Hugging Face Inference Providers. Providers: ",
  "اختبر الاتصال قبل الاستخدام.": "Test the connection before use.",
  "تم التحقق من وجود المستودع في Hub، لكن لم يؤكد Router وجود مزوّد محادثة مباشر. يمكن إضافته كمرشح فقط، ولن تُفعّل المعالجة السحابية قبل نجاح اختبار الاتصال.": "The Hub repository was verified, but the Router did not confirm a live chat provider. You can add it as a candidate, but cloud processing stays disabled until the connection test succeeds.",
  "تم التحقق من معرّف النموذج لدى المزوّد. أضفه ثم اختبر الاتصال قبل الاستخدام.": "The provider verified the model ID. Add it, then test the connection before use.",
  "إضافة": "Add",
  "تم التحقق من الاتصال": "Connection verified",
  "أُضيف النموذج إلى القائمة. اختبر الاتصال قبل تشغيل المعالجة السحابية.": "The model was added to the list. Test the connection before enabling cloud processing.",
  "أُلغيت إضافة النموذج؛ لم يتم تغيير النموذج المحدد.": "Adding the model was cancelled; the selected model was not changed.",
  "تعذّرت إضافة النموذج: ": "Could not add model: ",
  "اختبر اتصال النموذج المحدد بنجاح قبل تفعيل المعالجة السحابية.": "Successfully test the selected model before enabling cloud processing.",
  "اختر نموذجاً من القائمة": "Select a model from the list",
  "لم يُعثر على مستودع بهذا المعرّف في Hugging Face Hub. تأكد من كتابة المعرّف ومن أن المستودع عام أو أن الرمز يملك صلاحية الوصول إليه.": "No Hub repository was found for this ID. Check the ID and make sure the repository is public or your token can access it.",
  "تأكيد إضافة النموذج": "Confirm adding model",
  "هل تريد إضافة النموذج التالي إلى قائمة النماذج؟": "Do you want to add this model to your model list?",
  "المستودع موجود في Hugging Face Hub، لكن لم يؤكد Router وجود مزوّد محادثة مباشر له. يمكنك إضافته كمرشح، لكن يجب أن ينجح اختبار الاتصال قبل استخدامه.": "The repository exists on the Hugging Face Hub, but the Router did not confirm a live chat provider. You can add it as a candidate, but the connection test must pass before use.",
  "الإضافة تحفظ اختيارك فقط؛ اختبر الاتصال قبل استخدام النموذج في المعالجة.": "Adding only saves your selection; test the connection before using the model for processing.",
  "نموذج تم العثور عليه": "Model found",
  "مُدرج عبر Hugging Face Inference Providers: ": "Listed by Hugging Face Inference Providers: ",
  "تم التحقق من وجود المستودع في Hub، لكن لم يؤكد Router وجود مزوّد محادثة مباشر. يمكن إضافته كمرشح فقط، ولن تُفعّل المعالجة السحابية قبل نجاح اختبار الاتصال.": "The Hub repository was verified, but the Router did not confirm a live chat provider. You can add it as a candidate, but cloud processing stays disabled until the connection test succeeds.",
  "تم التحقق من معرّف النموذج لدى المزوّد. أضفه ثم اختبر الاتصال قبل الاستخدام.": "The provider verified the model ID. Add it, then test the connection before use.",
  "تم العثور على النموذج": "Model found",
  "إضافة": "Add",
  "تم التحقق من الاتصال": "Connection verified",
  "أُضيف النموذج إلى القائمة. اختبر الاتصال قبل تشغيل المعالجة السحابية.": "The model was added to the list. Test the connection before enabling cloud processing.",
  "أُلغيت إضافة النموذج؛ لم يتم تغيير النموذج المحدد.": "Adding the model was cancelled; the selected model was not changed.",
  "تعذّرت إضافة النموذج: ": "Could not add model: ",
  "اختبر اتصال النموذج المحدد بنجاح قبل تفعيل المعالجة السحابية.": "Successfully test the selected model before enabling cloud processing.",
  "اختر نموذجاً من القائمة": "Select a model from the list",
  "لم يُعثر على مستودع بهذا المعرّف في Hugging Face Hub. تأكد من كتابة المعرّف ومن أن المستودع عام أو أن الرمز يملك صلاحية الوصول إليه.": "No Hub repository was found for this ID. Check the ID and make sure the repository is public or your token can access it.",
  "جارٍ البحث عن النموذج…": "Looking up model…",
  "انقر لطي الشرح": "Tap to collapse this explanation",
  "انقر لعرض الشرح كاملاً": "Tap to expand this explanation",
  "وجود المستودع في Hugging Face Hub لا يعني أن النموذج متاح للاستدلال؛ يجب أن يظهر عبر Inference Providers وأن يدعم واجهة المحادثة.": "A model repository on the Hugging Face Hub is not automatically available for inference; it must be listed by Inference Providers and support the chat API.",
  "مزوّد الخدمة المخصص لا يملك صفحة موحدة للمفاتيح؛ استخدم لوحة تحكم الجهة التي تستضيف عنوان الخدمة.": "A custom endpoint has no universal key page. Use the dashboard of the service hosting that endpoint.",
  "رفض المزوّد الطلب. تحقق من صحة المفتاح وصلاحياته وإمكانية الوصول إلى النموذج.": "The provider rejected the request. Check the key, its permissions, and your access to the model.",
  "لم يُعثر على هذا المعرّف ضمن نماذج المحادثة المتاحة عبر Hugging Face Inference Providers. وجود مستودع في Hub وحده لا يعني أن Router يقدّم له خدمة استدلال.": "This ID was not found among chat models available through Hugging Face Inference Providers. A Hub repository alone does not mean the Router serves it for inference.",
  "لم يعثر المزوّد على هذا النموذج ضمن النماذج المتاحة لمفتاحك أو مشروعك.": "The provider did not find this model among those available to your key or project.",
  "تجاوزت حد الطلبات أو الحصة المتاحة لدى المزوّد. راجع حدود الاستخدام ثم أعد المحاولة.": "The provider request limit or quota was reached. Check your usage limits and try again.",
  "خدمة المزوّد غير متاحة مؤقتاً. حاول مجدداً بعد قليل.": "The provider is temporarily unavailable. Please try again shortly.",
  "انتهت مهلة البحث عن النموذج. تحقق من الاتصال ثم أعد المحاولة.": "The model lookup timed out. Check your connection and try again.",
  "تعذّر الاتصال بالمزوّد. تحقق من المفتاح والاتصال بالإنترنت ثم أعد المحاولة.": "Could not connect to the provider. Check the key and your internet connection, then try again.",
  "أدخل معرّف النموذج أولاً.": "Enter a model ID first.",
  "تعذّر فتح صفحة الحصول على المفتاح في المتصفح.": "Could not open the key creation page in your browser.",
  "يُرسل ملف الصوت WAV المستخرج فقط إلى Deepgram، ولا يُرفع ملف الفيديو. يحتاج هذا إلى موافقة صوتية مستقلة.": "Only the extracted WAV audio is sent to Deepgram. The video is not uploaded. This requires separate audio consent.",
  "المفتاح محفوظ — أدخل بديلاً عند الحاجة": "Key saved — enter a replacement if needed",
  "أدخل مفتاح Deepgram": "Enter a Deepgram key",
  "معرّف نموذج التفريغ": "Transcription model ID",
  "أوافق على إرسال الصوت المستخرج إلى Deepgram": "I agree to send the extracted audio to Deepgram",
  "هذه الموافقة مستقلة عن إرسال نص التفريغ إلى مزوّد النماذج.": "This consent is separate from sending transcript text to a model provider.",
  "حفظ إعدادات Deepgram": "Save Deepgram settings",
  "جلب نماذج الكلام": "Fetch speech models",
  "حذف مفتاح Deepgram": "Delete Deepgram key",
  "نماذج Deepgram المتاحة": "Available Deepgram models",
  "جارٍ تجهيز النموذج…": "Preparing model…",
  "Whisper Base متعدد اللغات": "Multilingual Whisper Base",
  "تحويل الكلام إلى نص مع توقيت الكلمات.": "Convert speech to text with word-level timestamps.",
  "148 MB تقريباً · يعمل على الجهاز": "About 148 MB · runs on this device",
  "مساعد محلي لاقتراحات تحرير المقاطع.": "A local assistant for clip-editing suggestions.",
  "491 MB تقريباً · يعمل على الجهاز": "About 491 MB · runs on this device",
  "المفتاح محفوظ — أدخل مفتاحاً جديداً للاستبدال": "Key saved — enter a new key to replace it",
  "أدخل مفتاح API": "Enter an API key",
  "معرّف النموذج الدقيق": "Exact model ID",
  "البحث عن المعرّف مباشرة": "Look up the ID directly",
  "النموذج الافتراضي": "Default model",
  "متحقق": "Verified",
  "غير مثبت": "Not installed",
  "مثبت": "Installed",
  "تنزيل والتحقق": "Download and verify",
  "تم فتح خيارات مشاركة الفيديو.": "Video sharing options opened.",
  "تم إرسال الفيديو إلى مشغل الوسائط.": "Video sent to the media player.",
  "تم تنظيف النسخ السابقة.": "Previous exports cleaned up.",
  "تم التحقق من فك MP4 حتى نهاية الملف": "The MP4 was decoded and verified through the end of the file",
  "يحتاج الملف إلى إعادة التحقق من فك الترميز": "The file needs to be decoded and verified again",
  "حذف الفيديو المصدّر": "Delete exported video",
  "الملف ما زال متاحًا والبيانات تطابق السجل المحفوظ.": "The file is still available and its details match the saved record.",
  "الملف متاح؛ تم تحديث بياناته المحفوظة بعد إعادة الفحص.": "The file is available. Its saved details were updated after rechecking.",
  "تعذّر الوصول إلى الملف المحفوظ.": "The saved file could not be accessed.",
  "حُفظ النص، لكن توقيت الكلمات غير كافٍ لاكتشاف المقاطع.": "The transcript was saved, but its word timings are insufficient for clip detection.",
  "لم يعثر التحليل على مقاطع مكتملة ضمن المدة المحددة؛ لم تتم إضافة مقاطع وهمية.": "The analysis found no complete clips within the selected duration. No placeholder clips were added.",
  "لم تتوفر ثقة كافية لتحديد وجه مستمر؛ حُفظت خطة إظهار المشهد كاملاً.": "There was not enough confidence to track a continuous face, so a full-scene framing plan was saved.",
  "مسار المشروع": "Project workflow",
  "المصدر": "Source",
  "الفيديو محفوظ": "Video saved",
  "التحليل": "Analysis",
  "المقاطع": "Clips",
  "الإخراج": "Export",
  "المعالجة تعمل…": "Processing…",
  "التحقق من النتائج والاستكمال": "Verify results and resume",
  "التفريغ الصوتي": "Transcription",
  "لم يتم التفريغ بعد": "Not transcribed yet",
  "لم ينتج المحرك نصًا قابلًا للعرض.": "The engine did not produce displayable text.",
  "يمكن استخدام توقيت الكلمات في اكتشاف المقاطع.": "Word timings are ready for clip detection.",
  "حُفظ النص، لكن اكتشاف المقاطع معطّل لحماية دقة القصّ.": "The transcript was saved, but clip detection is disabled to protect trim accuracy.",
  "لم يتم تحليل الإطارات بعد": "Frames have not been analysed yet",
  "مراجعة المقاطع": "Review clips",
  "إعادة تصدير هذا المقطع": "Re-export this clip",
  "تصدير هذا المقطع": "Export this clip",
  "ملفات الإخراج": "Output files",
  "مساحة العمل / المراجعة": "Workspace / Review",
  "للمراجعة": "To review",
  "لا توجد مشاريع للمراجعة": "No projects to review",
  "أنشئ مشروعًا أولاً. ستظهر هنا مراحل التحليل والمقاطع والملفات الناتجة.": "Create a project first. Its analysis stages, clips, and output files will appear here.",
  "لوحة التحكم": "Dashboard",
  "الترجمة": "Captions",
  "استوديو إنشاء المحتوى بالذكاء الاصطناعي": "AI Creator Studio",
  "رمز Deepgram API": "Deepgram API token",
  "استوديو الترجمة": "Caption Studio",
  "الألوان": "Colours",
  "الخطوط": "Fonts",
  "تحرير": "Edit",
  "تمرير": "Scroll",
  "الحالة": "Status",
  "تعذّر نسخ التقرير: ": "Could not copy report: ",
  "الإشعارات غير مفعّلة. ستستمر المعالجة، لكن لن يظهر إشعار بالتقدم.": "Notifications are disabled. Processing will continue, but progress notifications will not be shown.",
  "حالة المعالجة": "Processing status",
  "تصدير الفيديو": "Video export",
  "حالة تصدير المقاطع في CUTAWAN": "CUTAWAN video export progress",
  "المعالجة": "Processing",
  "مكتمل": "Completed",
  "فحص الفيديو": "Inspecting video",
  "اكتشاف المقاطع": "Discovering clips",
  "تحليل التأطير": "Analysing framing",
  "إعداد الترجمة": "Preparing captions",
  "التصدير": "Exporting",
  "التحقق من النتائج": "Validating results",
  "في قائمة الانتظار": "Queued",
  "جارٍ حساب المساحة…": "Calculating storage…",
  "تعذّر قراءة مساحة التخزين": "Could not read storage usage",
  "تعذّر قراءة سجل المشاريع: ": "Could not read project history: ",
  "غير متاح": "Not available",
  "إيقاف": "Off",
  "المقطع المحدد · ": "Selected clip · ",
  "إضافة مقطع إلى ": "Add clip to ",
  "تقدم ": "Progress: ",
  "تقدم المعالجة": "Processing progress",
  "تستخدم المعاينة كلمات التفريغ المحفوظة.": "The preview uses the saved transcript words.",
  "هذه الحركة مدعومة في معاينة الاستوديو وتصدير MP4.": "This motion is supported in Studio preview and MP4 export.",
  "هذه الحركة للمعاينة فقط؛ تصدير MP4 يدعم حالياً Static وKaraoke Fill.": "This motion is preview-only. MP4 export currently supports Static and Karaoke Fill.",
  "مزامنة تشغيل الفيديو المباشر ليست جزءاً من هذه الصفحة.": "Live video playback synchronisation is not part of this page.",
  "تستخدم المعاينة كلمات التفريغ المحفوظة. مزامنة تشغيل الفيديو المباشر ليست جزءاً من هذه الصفحة.": "The preview uses the saved transcript words. Live video playback synchronisation is not part of this page.",
  "الإنجليزية · من اليسار إلى اليمين": "English · left to right",
  "العربية · من اليمين إلى اليسار": "Arabic · right to left",
  "توجد تعديلات غير محفوظة على المشروع المحدد.": "The selected project has unsaved changes.",
  "مثال بصري فقط؛ سيحفظ تأثير التصدير على Static.": "Preview example only; export will use the Static effect.",
  "متاح في ملف MP4.": "Available in the MP4 file.",
  "اكتمل إخراج المقطع المحدد: ": "Selected clip export completed: ",
  "تتبع المعالجة": "Processing progress",
  "حُفظت الإعدادات في التخزين الآمن على الجهاز.": "Settings were saved securely on this device.",
  "حُذف مفتاح المزوّد والنموذج المحدد؛ عاد التنفيذ إلى المحلي.": "The provider key and selected model were deleted. Execution has returned to local mode.",
  "تم حذف مفتاح هذا المزوّد ونموذجه المحدد من التخزين الآمن.": "This provider key and its selected model were removed from secure storage.",
  "تم حفظ النموذج الافتراضي لهذا المزوّد.": "The default model for this provider was saved.",
  "جارٍ إرسال طلب اختبار نصي قصير…": "Sending a short text test request…",
  "حُفظ مفتاح Deepgram ومعرّف نموذج التفريغ في التخزين الآمن.": "The Deepgram key and transcription model ID were saved securely.",
  "أُلغيت موافقة إرسال الصوت؛ عاد اختيار التفريغ إلى تلقائي.": "Audio upload consent was withdrawn. Transcription has returned to Automatic.",
  "حُذف مفتاح Deepgram من التخزين الآمن.": "The Deepgram key was removed from secure storage.",
  "فعّل موافقة الإرسال السحابي بعد قراءة التنبيه قبل استخدام نموذج خارجي.": "Read the notice and enable cloud-transfer consent before using an external model.",
  "اجلب النماذج واختر نموذجاً افتراضياً أولاً.": "Fetch the models and choose a default model first.",
  "سيستخدم CUTAWAN نموذج Qwen المحلي عند تثبيته.": "CUTAWAN will use the local Qwen model when it is installed.",
  "اختير النموذج الخارجي. ستُرسل مقتطفات النص فقط بموافقتك.": "The external model was selected. Only text excerpts will be sent with your consent.",
  "Deepgram يحتاج إلى مفتاح محفوظ وموافقة إرسال الصوت من مركز النماذج.": "Deepgram requires a saved key and audio-upload consent in Models Center.",
  "أدخل مفتاح API صالحاً واحفظه أولاً.": "Enter a valid API key and save it first.",
  "أدخل مفتاح Deepgram ثم احفظه.": "Enter a Deepgram key and save it first.",
  "Whisper المحلي": "Whisper local",
  "Deepgram السحابي": "Deepgram cloud",
  "Qwen المحلي": "Qwen local",
  "المزوّد السحابي المحدد": "Selected cloud provider",
  "تلقائي": "Automatic",
  "هل تريد تغيير الأداة لهذه المهمة إلى ": "Change the tool for this task to ",
  "؟ سيُستخدم الاختيار الجديد في عمليات المعالجة التالية.": "? This choice will be used for future processing runs.",
  "فتح إعدادات الإشعارات": "Open notification settings",
};

const Map<String, String> _dynamicPrefixes = {
  'تعذّر حفظ التفضيل': 'Could not save preference',
  'اكتمل ': 'Completed ',
  'تعذّر قراءة سجل المشاريع: ': 'Could not read project history: ',
  'تعذّر اختيار الفيديو من Android.': 'Could not choose a video on Android.',
  'تعذّر تجهيز الفيديو: ': 'Could not prepare the video: ',
  'تعذّر تنزيل الفيديو: ': 'Could not download the video: ',
  'تعذّر إنشاء المشروع: ': 'Could not create the project: ',
  'تعذّر حذف المشروع: ': 'Could not delete the project: ',
  'تعذّر إيقاف المهمة: ': 'Could not stop the task: ',
  'تعذّر تنفيذ العملية: ': 'Could not complete the operation: ',
  'تعذّر حذف الفيديو: ': 'Could not delete the video: ',
  'تعذّر تحميل نتائج التحليل: ': 'Could not load analysis results: ',
  'تعذّر نسخ التقرير: ': 'Could not copy the report: ',
  'تعذّر حفظ إعدادات الاستوديو: ': 'Could not save studio settings: ',
  'تعذّر حفظ تعديلات المقطع: ': 'Could not save clip edits: ',
  'فشل اختبار النموذج: ': 'Model test failed: ',
  'فشل اكتشاف المقاطع: ': 'Clip detection failed: ',
  'تعذّر تنظيف النسخ السابقة: ': 'Could not clean previous exports: ',
  'فشل فحص مصدر الفيديو: ': 'Video source check failed: ',
  'المحرك: ': 'Engine: ',
  'تعذّر استخراج الإطارات: ': 'Could not extract frames: ',
  'إعدادات التصدير غير صالحة: ': 'Export settings are invalid: ',
  'البداية  ': 'Start  ',
  'النهاية  ': 'End  ',
  'مدة المقطع الناتجة: ': 'Resulting clip duration: ',
  'تلاشي الدخول · ': 'Fade in · ',
  'تلاشي الخروج · ': 'Fade out · ',
  'مركز القص الأفقي · ': 'Horizontal crop center · ',
  'مركز القص العمودي · ': 'Vertical crop center · ',
  'إضافة إطار تركيز عند ': 'Add focus keyframe at ',
  'إطارات التركيز · ': 'Focus keyframes · ',
  'حجم النص · ': 'Text size · ',
  'موضع الترجمة · ': 'Caption position · ',
  'مزامنة التوقيت · ': 'Timing offset · ',
  'تم تحميل ': 'Loaded ',
  'المجموعة ': 'Preview group ',
  'مجموعة ': 'Group ',
  'حجم الخط · ': 'Font size · ',
  'موضع النص · ': 'Text position · ',
  'إزاحة توقيت الكلمات · ': 'Word timing offset · ',
  'معرّف المقطع: ': 'Clip ID: ',
  'المسارات ': 'Tracks ',
  'مقطع · المسار رقم ': 'clip · track ',
  'المصدر ': 'Source ',
  'التسلسل ': 'timeline ',
  'المدة ': 'Duration ',
  'انتقال تعتيم إلى المقطع التالي · ': 'Fade to black before next clip · ',
  "إطار عند ": "Frame at ",
  "لون ": "Colour ",
  "تقدم ": "Progress ",
  "تم تنزيل ": "Downloaded ",
  "المشاريع ": "Projects ",
  "إطار التركيز عند ": "Focus frame at ",
  "فشل التفريغ: ": "Transcription failed: ",
  "فشل تحليل التأطير: ": "Framing analysis failed: ",
  "توقفت المعالجة عند ": "Processing stopped during ",
  "تعذّر في ": "Failed during ",
  "آخر تحديث ": "Last updated ",
  "توقف بعد إغلاق التطبيق": "Stopped after the app was closed",
  "المعالجة قيد التنفيذ": "Processing is running",
  "جاهز للمراجعة": "Ready for review",
  "تعذّر التحقق من سلامة أحد النماذج المحلية: ": "Could not verify the integrity of a local model: ",
  "فشل تنزيل/التحقق من Whisper: ": "Whisper download or verification failed: ",
  "فشل تنزيل/التحقق من Qwen: ": "Qwen download or verification failed: ",
  "تعذّر حذف نموذج Whisper: ": "Could not remove the Whisper model: ",
  "تعذّر حذف نموذج Qwen: ": "Could not remove the Qwen model: ",
  "تعذّر حفظ إعدادات المزوّد: ": "Could not save provider settings: ",
  "تعذّر حذف المفتاح: ": "Could not delete the key: ",
  "تعذّر جلب النماذج: ": "Could not fetch models: ",
  "تعذّر حفظ النموذج المحدد: ": "Could not save the selected model: ",
  "تعذّر حفظ اختيار الأداة: ": "Could not save the selected task tool: ",
  "تعذّر حفظ إعدادات Deepgram: ": "Could not save Deepgram settings: ",
  "تعذّر جلب نماذج Deepgram: ": "Could not fetch Deepgram models: ",
  "تم العثور على المعرّف الدقيق ": "Found exact model ID ",
  "نجح الاتصال مع ": "Connection succeeded with ",
  "تعذّر العثور على معرّف النموذج: ": "Could not find model ID: ",
};

final Map<String, String> _arabicByEnglish = {
  for (final entry in _english.entries) entry.value: entry.key,
  for (final entry in _pageEnglish.entries) entry.value: entry.key,
  'AI CREATOR STUDIO': 'استوديو إنشاء المحتوى بالذكاء الاصطناعي',
  'Dashboard': 'الرئيسية',
  'Create': 'إنشاء',
  'Projects': 'المهام',
  'Review': 'المراجعة',
  'Captions': 'الاستوديو',
  'Deepgram API token': 'رمز Deepgram API',
  'Caption Studio': 'استوديو الترجمة',
};

String? _translateDynamicEnglish(String source) {
  const previewGroupPrefix = 'المجموعة ';
  if (source.startsWith(previewGroupPrefix)) {
    final parts = source.substring(previewGroupPrefix.length).split(' من ');
    if (parts.length == 2) {
      final countAndTime = parts[1].split(' · ');
      if (countAndTime.length == 2) {
        return 'Group ${parts[0]} of ${countAndTime[0]} · ${countAndTime[1]}';
      }
    }
  }

  const singleGroupPrefix = 'مجموعة ';
  if (source.startsWith(singleGroupPrefix)) {
    return 'Group ${source.substring(singleGroupPrefix.length)}';
  }

  const loadedPrefix = 'تم تحميل ';
  const loadedSuffix = ' كلمة مؤقتة من التفريغ المحفوظ.';
  if (source.startsWith(loadedPrefix) && source.endsWith(loadedSuffix)) {
    final count = source.substring(
      loadedPrefix.length,
      source.length - loadedSuffix.length,
    );
    return 'Loaded $count temporary words from the saved transcript.';
  }

  const framePrefix = 'إطار عند ';
  if (source.startsWith(framePrefix)) {
    return 'Frame at ${source.substring(framePrefix.length)}';
  }

  const colourPrefix = 'لون ';
  if (source.startsWith(colourPrefix)) {
    return 'Colour ${source.substring(colourPrefix.length)}';
  }

  const sourcePrefix = 'المصدر ';
  const timelineSeparator = '  ·  التسلسل ';
  if (source.startsWith(sourcePrefix) && source.contains(timelineSeparator)) {
    final parts = source.substring(sourcePrefix.length).split(timelineSeparator);
    if (parts.length == 2) {
      return 'Source ${parts[0]} · Timeline ${parts[1]}';
    }
  }

  const transcriptPrefix = 'التفريغ الصوتي · ';
  const wordSuffix = ' كلمة';
  if (source.startsWith(transcriptPrefix) && source.endsWith(wordSuffix)) {
    final count = source.substring(
      transcriptPrefix.length,
      source.length - wordSuffix.length,
    );
    return 'Transcription · $count words';
  }

  const projectsPrefix = 'المشاريع ';
  const projectsSeparator = ' من ';
  if (source.startsWith(projectsPrefix)) {
    final parts = source.substring(projectsPrefix.length).split(projectsSeparator);
    if (parts.length == 2) {
      return 'Projects ${parts[0]} of ${parts[1]}';
    }
  }

  const clipTrackSeparator = ' مقطع · المسار رقم ';
  if (source.contains(clipTrackSeparator)) {
    final parts = source.split(clipTrackSeparator);
    if (parts.length == 2) {
      return '${parts[0]} clips · Track ${parts[1]}';
    }
  }

  const durationPrefix = 'المدة ';
  const secondsSuffix = ' ثانية';
  if (source.startsWith(durationPrefix) && source.endsWith(secondsSuffix)) {
    final value = source.substring(
      durationPrefix.length,
      source.length - secondsSuffix.length,
    );
    return 'Duration $value sec';
  }

  const fadePrefix = 'انتقال تعتيم إلى المقطع التالي · ';
  if (source.startsWith(fadePrefix) && source.endsWith(' ms')) {
    return 'Fade to black before next clip · ${source.substring(fadePrefix.length)}';
  }

  const fontSizePrefix = 'حجم الخط · ';
  if (source.startsWith(fontSizePrefix) && source.endsWith('%')) {
    return 'Font size · ${source.substring(fontSizePrefix.length)}';
  }

  const textPositionPrefix = 'موضع النص · ';
  const fromTopSuffix = '% من أعلى الإطار';
  if (source.startsWith(textPositionPrefix) && source.endsWith(fromTopSuffix)) {
    final value = source.substring(
      textPositionPrefix.length,
      source.length - fromTopSuffix.length,
    );
    return 'Text position · $value% from the top of the frame';
  }

  const textSizePrefix = 'حجم النص · ';
  if (source.startsWith(textSizePrefix) && source.endsWith('%')) {
    return 'Text size · ${source.substring(textSizePrefix.length)}';
  }

  const captionPositionPrefix = 'موضع الترجمة · ';
  const frameHeightSuffix = '% من ارتفاع الإطار';
  if (source.startsWith(captionPositionPrefix) &&
      source.endsWith(frameHeightSuffix)) {
    final value = source.substring(
      captionPositionPrefix.length,
      source.length - frameHeightSuffix.length,
    );
    return 'Caption position · $value% of frame height';
  }

  const wordOffsetPrefix = 'إزاحة توقيت الكلمات · ';
  if (source.startsWith(wordOffsetPrefix)) {
    var value = source.substring(wordOffsetPrefix.length);
    if (value.endsWith(' ms')) value = value.substring(0, value.length - 3);
    return 'Word timing offset · $value ms';
  }

  const fadeInPrefix = 'تلاشي الدخول · ';
  if (source.startsWith(fadeInPrefix)) {
    return 'Fade in · ${source.substring(fadeInPrefix.length)}';
  }

  const fadeOutPrefix = 'تلاشي الخروج · ';
  if (source.startsWith(fadeOutPrefix)) {
    return 'Fade out · ${source.substring(fadeOutPrefix.length)}';
  }

  const horizontalPrefix = 'مركز القص الأفقي · ';
  if (source.startsWith(horizontalPrefix)) {
    return 'Horizontal crop center · ${source.substring(horizontalPrefix.length)}';
  }

  const verticalPrefix = 'مركز القص العمودي · ';
  if (source.startsWith(verticalPrefix)) {
    return 'Vertical crop center · ${source.substring(verticalPrefix.length)}';
  }

  const focusPrefix = 'إضافة إطار تركيز عند ';
  if (source.startsWith(focusPrefix)) {
    return 'Add focus keyframe at ${source.substring(focusPrefix.length)}';
  }

  const focusCountPrefix = 'إطارات التركيز · ';
  if (source.startsWith(focusCountPrefix)) {
    return 'Focus keyframes · ${source.substring(focusCountPrefix.length)}';
  }

  const progressPrefix = 'تقدم ';
  if (source.startsWith(progressPrefix)) {
    return 'Progress: ${source.substring(progressPrefix.length)}';
  }

  const downloadPrefix = 'تم تنزيل ';
  if (source.startsWith(downloadPrefix)) {
    final value = source.substring(downloadPrefix.length);
    final parts = value.split(' من ');
    if (parts.length == 2) {
      return 'Downloaded ${parts[0]} of ${parts[1]}';
    }
    return 'Downloaded $value';
  }

  const selectedClipPrefix = 'المقطع المحدد · ';
  if (source.startsWith(selectedClipPrefix)) {
    return 'Selected clip · ${source.substring(selectedClipPrefix.length)}';
  }

  const addClipPrefix = 'إضافة مقطع إلى ';
  if (source.startsWith(addClipPrefix)) {
    return 'Add clip to ${source.substring(addClipPrefix.length)}';
  }

  const historyErrorPrefix = 'تعذّر قراءة سجل المشاريع: ';
  if (source.startsWith(historyErrorPrefix)) {
    return 'Could not read project history: ${source.substring(historyErrorPrefix.length)}';
  }

  const cleanupErrorPrefix = 'تعذّر تنظيف ';
  const cleanupErrorSuffix = ' نسخة قديمة؛ بقيت محفوظة لإعادة المحاولة.';
  if (source.startsWith(cleanupErrorPrefix) && source.endsWith(cleanupErrorSuffix)) {
    final count = source.substring(
      cleanupErrorPrefix.length,
      source.length - cleanupErrorSuffix.length,
    );
    return 'Could not clean $count old exports; they remain available for retry.';
  }

  const faceAnalysisPrefix = 'تم تحليل الوجه في ';
  const faceAnalysisSuffix =
      ' عينة وحُفظت خطة التأطير. هذا ليس تصنيفاً صوتياً مؤكداً للمتحدث النشط.';
  if (source.startsWith(faceAnalysisPrefix) && source.endsWith(faceAnalysisSuffix)) {
    final count = source.substring(
      faceAnalysisPrefix.length,
      source.length - faceAnalysisSuffix.length,
    );
    return 'Face analysis used $count samples and saved a framing plan. This is not confirmed audio-based active-speaker classification.';
  }

  const safeFramingPrefix = 'وضع آمن: إظهار المشهد كاملاً. ';
  if (source.startsWith(safeFramingPrefix)) {
    return 'Safe fallback: show the full scene. ${source.substring(safeFramingPrefix.length)}';
  }

  const trackConfidencePrefix = 'مسار وجه أمامي · ثقة ';
  if (source.startsWith(trackConfidencePrefix)) {
    return 'Front-facing face track · confidence ${source.substring(trackConfidencePrefix.length)}';
  }

  const storagePrefix = 'المساحة الحرة غير كافية. المطلوب نحو ';
  const storageSeparator = '، والمتاح ';
  if (source.startsWith(storagePrefix) && source.endsWith('.')) {
    final details = source.substring(
      storagePrefix.length,
      source.length - 1,
    ).split(storageSeparator);
    if (details.length == 2) {
      return 'Not enough free storage. Required about ${details[0]}; available ${details[1]}.';
    }
  }

  const providerResultsPrefix = 'جُلبت ';
  const providerResultsSeparator = ' نتيجة نموذج من حساب المزوّد. ';
  const providerResultsSuffix = 'ليست كل النتائج بالضرورة نماذج محادثة.';
  if (source.startsWith(providerResultsPrefix) &&
      source.endsWith(providerResultsSuffix)) {
    final body = source.substring(providerResultsPrefix.length);
    final parts = body.split(providerResultsSeparator);
    if (parts.length == 2) {
      return 'Fetched ${parts[0]} model results from the provider account. Not all results are necessarily chat models.';
    }
  }

  const deepgramResultsPrefix = 'عُثر على ';
  const deepgramResultsSuffix = ' نموذجاً عاماً للتعرف على الكلام من Deepgram.';
  if (source.startsWith(deepgramResultsPrefix) &&
      source.endsWith(deepgramResultsSuffix)) {
    final count = source.substring(
      deepgramResultsPrefix.length,
      source.length - deepgramResultsSuffix.length,
    );
    return 'Found $count public Deepgram speech recognition models.';
  }

  const pipelinePrefix = 'اكتمل خط المعالجة: ';
  const newFileSeparator = ' ملف MP4 جديد، ';
  const restoredSeparator = ' نتيجة مستعادة، ';
  const candidatesSuffix = ' مقطع مقترح.';
  if (source.startsWith(pipelinePrefix) && source.endsWith(candidatesSuffix)) {
    final parts = source.substring(pipelinePrefix.length).split(newFileSeparator);
    if (parts.length == 2) {
      final counts = parts[1].split(restoredSeparator);
      if (counts.length == 2 && counts[1].endsWith(candidatesSuffix)) {
        final suggested = counts[1].substring(
          0,
          counts[1].length - candidatesSuffix.length,
        );
        return 'Processing completed: ${parts[0]} new MP4 files, ${counts[0]} recovered results, and $suggested suggested clips.';
      }
    }
  }

  const selectedExportPrefix = 'اكتمل إخراج المقطع المحدد: ';
  const selectedNewFilesSeparator = ' ملف جديد؛ تم الاحتفاظ بـ ';
  const selectedOldFilesSuffix = ' مخرجاً آخر بعد التحقق منه.';
  if (source.startsWith(selectedExportPrefix) &&
      source.endsWith(selectedOldFilesSuffix)) {
    final parts = source.substring(selectedExportPrefix.length)
        .split(selectedNewFilesSeparator);
    if (parts.length == 2 && parts[1].endsWith(selectedOldFilesSuffix)) {
      final retained = parts[1].substring(
        0,
        parts[1].length - selectedOldFilesSuffix.length,
      );
      return 'Selected clip export completed: ${parts[0]} new files; retained $retained other verified outputs.';
    }
  }

  const failedStagePrefix = 'تعذّر في ';
  if (source.startsWith(failedStagePrefix)) {
    return 'Failed during ${source.substring(failedStagePrefix.length)}';
  }

  const enginePrefix = 'اكتمل التفريغ عبر ';
  const engineSuffix = ' وحُفظ توقيت الكلمات.';
  if (source.startsWith(enginePrefix) && source.endsWith(engineSuffix)) {
    final engine = source.substring(
      enginePrefix.length,
      source.length - engineSuffix.length,
    );
    return 'Transcription via $engine completed; word timings saved.';
  }

  return null;
}

String cutawanText(BuildContext context, String source) {
  final locale = Localizations.localeOf(context);

  if (locale.languageCode == 'ar') {
    final direct = _arabicByEnglish[source];
    if (direct != null) return direct;
    for (final entry in _dynamicPrefixes.entries) {
      if (source.startsWith(entry.value)) {
        return '${entry.key}${source.substring(entry.value.length)}';
      }
    }
    return source;
  }

  // Standalone widget tests use Flutter's en_US default unless they opt into
  // CUTAWAN's explicit English locale. Production app locale is always ar/en.
  if (locale.languageCode != 'en' || locale.countryCode == 'US') {
    return source;
  }

  final direct = _english[source] ?? _pageEnglish[source];
  if (direct != null) return direct;

  final dynamicTranslation = _translateDynamicEnglish(source);
  if (dynamicTranslation != null) return dynamicTranslation;

  for (final entry in _dynamicPrefixes.entries) {
    if (source.startsWith(entry.key)) {
      return entry.value + source.substring(entry.key.length);
    }
  }

  var translated = source;
  const inlineEnglish = <String, String>{
    ' ثانية': ' sec',
    ' ثوانٍ': ' sec',
    'مقطع': 'clip',
    'مقاطع': 'clips',
    'المسار رقم': 'track',
    'المسارات': 'tracks',
    'المصدر': 'Source',
    'التسلسل': 'Timeline',
    'معاينة الحركة': 'motion preview',
    'تصدير MP4': 'MP4 export',
  };
  for (final entry in inlineEnglish.entries) {
    translated = translated.replaceAll(entry.key, entry.value);
  }
  return translated;
}
