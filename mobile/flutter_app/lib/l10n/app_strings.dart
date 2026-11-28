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
};

const Map<String, String> _dynamicPrefixes = {
  'تعذّر حفظ التفضيل': 'Could not save preference',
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
};

final Map<String, String> _arabicByEnglish = {
  for (final entry in _english.entries) entry.value: entry.key,
  for (final entry in _pageEnglish.entries) entry.value: entry.key,
};


String? _translateDynamicEnglish(String source) {
  final patterns = <(RegExp, String)>[
    (RegExp(r'^تم تحميل (\\d+) كلمة مؤقتة من التفريغ المحفوظ\\.
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  final dynamicTranslation = _translateDynamicEnglish(arabic);
  if (dynamicTranslation != null) return dynamicTranslation;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Loaded {1} temporary words from the saved transcript.'),
    (RegExp(r'^المجموعة (\\d+) من (\\d+) · (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Group {1} of {2} · {3}'),
    (RegExp(r'^مجموعة (\\d+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Group {1}'),
    (RegExp(r'^إطار عند (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Frame at {1}'),
    (RegExp(r'^لون (#[A-Fa-f0-9]{6})
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Colour {1}'),
    (RegExp(r'^حجم الخط · (.+)%
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Font size · {1}%'),
    (RegExp(r'^موضع النص · (.+)% من أعلى الإطار
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Text position · {1}% from the top of the frame'),
    (RegExp(r'^حجم النص · (.+)%
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Text size · {1}%'),
    (RegExp(r'^موضع الترجمة · (.+)% من ارتفاع الإطار
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Caption position · {1}% of frame height'),
    (RegExp(r'^إزاحة توقيت الكلمات · (.+?)(?: ms)?
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Word timing offset · {1} ms'),
    (RegExp(r'^تلاشي الدخول · (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Fade in · {1}'),
    (RegExp(r'^تلاشي الخروج · (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Fade out · {1}'),
    (RegExp(r'^مركز القص الأفقي · (.+)%
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Horizontal crop center · {1}%'),
    (RegExp(r'^مركز القص العمودي · (.+)%
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Vertical crop center · {1}%'),
    (RegExp(r'^إضافة إطار تركيز عند (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Add a focus keyframe at {1}'),
    (RegExp(r'^إطارات التركيز · (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Focus keyframes · {1}'),
    (RegExp(r'^المسارات (\\d+)/(\\d+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Tracks {1}/{2}'),
    (RegExp(r'^(\\d+) مقطع · المسار رقم (\\d+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), '{1} clips · Track {2}'),
    (RegExp(r'^المصدر (.+?)\\s+·\\s+التسلسل (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Source {1} · Timeline {2}'),
    (RegExp(r'^المدة (\\d+) ثانية
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Duration {1} sec'),
    (RegExp(r'^انتقال تعتيم إلى المقطع التالي · (\\d+) ms
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Fade to black before next clip · {1} ms'),
    (RegExp(r'^تفريغ الصوتي? · (\\d+) كلمة
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Transcription · {1} words'),
    (RegExp(r'^اكتمل التفريغ عبر (.+) وحُفظ توقيت الكلمات\\.
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Transcription via {1} completed; word timings saved.'),
    (RegExp(r'^اكتمل التفريغ عبر (.+) وحُفظ توقيت الكلمات\\.
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Transcription via {1} completed; word timings saved.'),
    (RegExp(r'^اكتمل خط المعالجة: (\\d+) ملف MP4 جديد، (\\d+) نتيجة مستعادة، (\\d+) مقطع مقترح\\.
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Processing completed: {1} new MP4 files, {2} recovered results, and {3} suggested clips.'),
    (RegExp(r'^تم تحليل الوجه في (\\d+) عينة وحُفظت خطة التأطير\\. هذا ليس تصنيفاً صوتياً مؤكداً للمتحدث النشط\\.
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Face analysis used {1} samples and saved a framing plan. This is not confirmed audio-based active-speaker classification.'),
    (RegExp(r'^مسار وجه أمامي · ثقة (.+)% · تغطية (.+)% · (\\d+) نقطة تركيز
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Front-facing face track · confidence {1}% · coverage {2}% · {3} focus points'),
    (RegExp(r'^المشاريع (\\d+) من (\\d+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Projects {1} of {2}'),
    (RegExp(r'^تقدم (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Progress: {1}'),
    (RegExp(r'^اكتمل (\\d+)%
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), '{1}% complete'),
    (RegExp(r'^تم تنزيل (.+)
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
), 'Downloaded {1}'),
  ];
  for (final entry in patterns) {
    final match = entry.{1}.firstMatch(source);
    if (match == null) continue;
    var output = entry.{2};
    for (var index = match.groupCount; index >= 1; index--) {
      output = output.replaceAll('{$index}', match.group(index) ?? '');
    }
    return output;
  }
  return null;
}

String cutawanText(BuildContext context, String arabic) {
  final locale = Localizations.localeOf(context);
  // Standalone page hosts use Flutter's en_US fallback when they do not
  // configure CUTAWAN's locale policy. Keep the source Arabic copy there;
  // CutawanApp resolves the system language to the supported Locale('en').
  if (locale.languageCode == 'ar') {
    return _arabicByEnglish[arabic] ?? arabic;
  }
  // Standalone widget tests use Flutter's en_US default unless they opt into
  // the app's explicit English locale. The real app resolves to Locale('en').
  if (locale.languageCode != 'en' || locale.countryCode == 'US') return arabic;
  final direct = _english[arabic] ?? _pageEnglish[arabic];
  if (direct != null) return direct;
  for (final entry in _dynamicPrefixes.entries) {
    if (arabic.startsWith(entry.key)) {
      return entry.value + arabic.substring(entry.key.length);
    }
  }
  var translated = arabic;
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
