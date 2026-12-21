// Static Islamic content: Friday amal, duas, hadiths.
// Arabic texts are well-known; Bangla meanings are concise translations.
// Quran text itself lives in assets/quran.json (full 114 surahs).

class AmalItem {
  final String id;
  final String titleBn;
  final String titleEn;
  final String detailBn;
  final String detailEn;
  const AmalItem(
    this.id,
    this.titleBn,
    this.titleEn,
    this.detailBn,
    this.detailEn,
  );
}

class AmalSection {
  final String id;
  final String titleBn;
  final String titleEn;
  final String timeBn;
  final String timeEn;
  final List<AmalItem> items;
  const AmalSection(
    this.id,
    this.titleBn,
    this.titleEn,
    this.timeBn,
    this.timeEn,
    this.items,
  );
}

const fridaySections = <AmalSection>[
  AmalSection(
    'morning',
    'সকাল (ফজরের পর)',
    'Morning (after Fajr)',
    'সকাল ৭টা reminder',
    '7 AM reminder',
    [
      AmalItem(
        'kahf',
        'সূরা কাহফ পড়া',
        'Read Surah Al-Kahf',
        'শুক্রবারে সূরা কাহফ পড়লে পরের শুক্রবার পর্যন্ত নূর থাকে।',
        'Reading Al-Kahf on Friday brings light until the next Friday.',
      ),
      AmalItem(
        'durood_m',
        'বেশি বেশি দরুদ শরীফ',
        'Send blessings on the Prophet ﷺ',
        'আল্লাহুম্মা সাল্লি আলা মুহাম্মাদ — যত বেশি পারা যায়।',
        'Allahumma salli ala Muhammad — as much as possible.',
      ),
      AmalItem(
        'morning_dua',
        'সকালের দোয়া ও আয়াতুল কুরসি',
        'Morning dua & Ayatul Kursi',
        'দোয়া collection থেকে পড়ুন।',
        'Read from the Dua collection.',
      ),
      AmalItem(
        'ghusl',
        'গোসল ও জুম্মার প্রস্তুতি',
        'Ghusl & Jummah preparation',
        'পরিষ্কার কাপড়, সুগন্ধি, মিসওয়াক।',
        'Clean clothes, perfume, miswak.',
      ),
    ],
  ),
  AmalSection(
    'noon',
    'দুপুর (জুম্মার আগে)',
    'Noon (before Jummah)',
    'সকাল ১১টা reminder',
    '11 AM reminder',
    [
      AmalItem(
        'early_mosque',
        'তাড়াতাড়ি মসজিদে যাওয়া',
        'Go to mosque early',
        'আযানের আগেই মসজিদে পৌঁছানোর চেষ্টা করুন।',
        'Try to reach the mosque before the adhan.',
      ),
      AmalItem(
        'durood_n',
        'দরুদ শরীফ',
        'Durood Sharif',
        'খুতবার আগে দরুদ ও দোয়া।',
        'Durood and dua before the khutbah.',
      ),
      AmalItem(
        'jummah_prayer',
        'জুম্মার নামাজ',
        'Jummah prayer',
        'মনোযোগ দিয়ে খুতবা শুনুন ও নামাজ আদায় করুন।',
        'Listen to the khutbah attentively and pray.',
      ),
    ],
  ),
  AmalSection(
    'afternoon',
    'বিকাল (আসরের পর)',
    'Afternoon (after Asr)',
    'বিকাল ৪টা reminder',
    '4 PM reminder',
    [
      AmalItem(
        'dua_accept',
        'দোয়া কবুলের সময় — বিশেষ দোয়া',
        'Accepted dua time — special dua',
        'শুক্রবারের শেষ ভাগে দোয়া কবুলের বিশেষ মুহূর্ত আছে।',
        'Friday has a special moment when dua is accepted.',
      ),
      AmalItem(
        'istighfar',
        'ইস্তেগফার',
        'Istighfar',
        'আস্তাগফিরুল্লাহ — বারবার পড়ুন।',
        'Astaghfirullah — repeat often.',
      ),
      AmalItem(
        'durood_a',
        'দরুদ শরীফ',
        'Durood Sharif',
        'বিকালেও বেশি দরুদ পড়ুন।',
        'Send more blessings in the afternoon too.',
      ),
    ],
  ),
  AmalSection(
    'night',
    'রাত (মাগরিবের পর)',
    'Night (after Maghrib)',
    'রাত ৮টা reminder',
    '8 PM reminder',
    [
      AmalItem(
        'mulk',
        'সূরা মূলক পড়া',
        'Read Surah Al-Mulk',
        'রাতে সূরা মূলক পড়া সুন্নত।',
        'Reading Al-Mulk at night is Sunnah.',
      ),
      AmalItem(
        'kursi_n',
        'আয়াতুল কুরসি',
        'Ayatul Kursi',
        'ঘুমের আগে আয়াতুল কুরসি পড়ুন।',
        'Read Ayatul Kursi before sleep.',
      ),
      AmalItem(
        'night_dua',
        'রাতের ও ঘুমের দোয়া',
        'Night & sleep dua',
        'দোয়া collection থেকে পড়ুন।',
        'Read from the Dua collection.',
      ),
    ],
  ),
];

class Dua {
  final String id;
  final String categoryBn;
  final String categoryEn;
  final String titleBn;
  final String titleEn;
  final String arabic;
  final String transliteration;
  final String meaningBn;
  final String meaningEn;
  const Dua(
    this.id,
    this.categoryBn,
    this.categoryEn,
    this.titleBn,
    this.titleEn,
    this.arabic,
    this.transliteration,
    this.meaningBn,
    this.meaningEn,
  );
}

const duas = <Dua>[
  Dua(
    'waking',
    'প্রতিদিন',
    'Daily',
    'ঘুম থেকে উঠার দোয়া',
    'Waking up dua',
    'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilayhin-nushur',
    'সব প্রশংসা আল্লাহর, যিনি আমাদের মৃত্যুর (ঘুমের) পর জীবিত করেছেন, আর তাঁর কাছেই প্রত্যাবর্তন।',
    'All praise is for Allah who gave us life after death (sleep), and to Him is the return.',
  ),
  Dua(
    'sleep',
    'প্রতিদিন',
    'Daily',
    'ঘুমের দোয়া',
    'Sleep dua',
    'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    'Bismika Allahumma amutu wa ahya',
    'হে আল্লাহ, তোমার নামেই আমি মৃত্যুবরণ করি (ঘুমাই) ও জীবিত হই।',
    'In Your name, O Allah, I die (sleep) and I live.',
  ),
  Dua(
    'eating',
    'প্রতিদিন',
    'Daily',
    'খাওয়ার আগে দোয়া',
    'Before eating',
    'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
    'Bismillahi wa ala barakatillah',
    'আল্লাহর নামে ও আল্লাহর বরকতের উপর (শুরু করছি)।',
    'In the name of Allah and upon the blessing of Allah.',
  ),
  Dua(
    'after_eating',
    'প্রতিদিন',
    'Daily',
    'খাওয়ার পর দোয়া',
    'After eating',
    'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
    'Alhamdu lillahil-ladhi at\'amana wa saqana wa ja\'alana muslimin',
    'সব প্রশংসা আল্লাহর, যিনি আমাদের খাইয়েছেন, পান করিয়েছেন ও মুসলিম বানিয়েছেন।',
    'All praise is for Allah who fed us, gave us drink and made us Muslims.',
  ),
  Dua(
    'leave_home',
    'প্রতিদিন',
    'Daily',
    'বাসা থেকে বের হওয়ার দোয়া',
    'Leaving home',
    'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    'Bismillahi tawakkaltu alallah, wa la hawla wa la quwwata illa billah',
    'আল্লাহর নামে (বের হচ্ছি), আল্লাহর উপর ভরসা করলাম; আল্লাহ ছাড়া কোনো শক্তি ও সামর্থ্য নেই।',
    'In the name of Allah, I trust in Allah; there is no might nor power except with Allah.',
  ),
  Dua(
    'enter_home',
    'প্রতিদিন',
    'Daily',
    'বাসায় প্রবেশের দোয়া',
    'Entering home',
    'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى رَبِّنَا تَوَكَّلْنَا',
    'Bismillahi walajna, wa bismillahi kharajna, wa ala rabbina tawakkalna',
    'আল্লাহর নামে প্রবেশ করলাম, আল্লাহর নামে বের হয়েছিলাম, আর আমাদের রবের উপরই ভরসা করলাম।',
    'In the name of Allah we enter, in the name of Allah we leave, and upon our Lord we rely.',
  ),
  Dua(
    'enter_mosque',
    'মসজিদ',
    'Mosque',
    'মসজিদে প্রবেশের দোয়া',
    'Entering mosque',
    'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    'Allahummaf-tah li abwaba rahmatik',
    'হে আল্লাহ, আমার জন্য তোমার রহমতের দরজাগুলো খুলে দাও।',
    'O Allah, open for me the doors of Your mercy.',
  ),
  Dua(
    'leave_mosque',
    'মসজিদ',
    'Mosque',
    'মসজিদ থেকে বের হওয়ার দোয়া',
    'Leaving mosque',
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    'Allahumma inni as\'aluka min fadlik',
    'হে আল্লাহ, আমি তোমার অনুগ্রহ প্রার্থনা করছি।',
    'O Allah, I ask You of Your bounty.',
  ),
  Dua(
    'durood',
    'দরুদ ও ক্ষমা',
    'Durood & Forgiveness',
    'দরুদ শরীফ (সংক্ষিপ্ত)',
    'Durood Sharif (short)',
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
    'Allahumma salli ala Muhammad wa ala ali Muhammad, kama sallayta ala Ibrahim wa ala ali Ibrahim, innaka hamidum majid',
    'হে আল্লাহ, মুহাম্মাদ ﷺ ও তাঁর পরিবারের উপর রহমত বর্ষণ করুন, যেমন ইবরাহিম (আ.) ও তাঁর পরিবারের উপর করেছেন; নিশ্চয়ই আপনি প্রশংসিত, মহিমান্বিত।',
    'O Allah, send blessings upon Muhammad and his family, as You blessed Ibrahim and his family; You are Praiseworthy, Glorious.',
  ),
  Dua(
    'istighfar',
    'দরুদ ও ক্ষমা',
    'Durood & Forgiveness',
    'সাইয়্যিদুল ইস্তেগফার',
    'Sayyidul Istighfar',
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    'Allahumma anta rabbi la ilaha illa anta, khalaqtani wa ana abduka, wa ana ala ahdika wa wa\'dika mastata\'tu, a\'udhu bika min sharri ma sana\'tu, abu\'u laka bini\'matika alayya, wa abu\'u laka bidhanbi faghfir li, fa innahu la yaghfirudh-dhunuba illa anta',
    'হে আল্লাহ, তুমিই আমার রব, তুমি ছাড়া কোনো ইলাহ নেই। তুমি আমাকে সৃষ্টি করেছ, আমি তোমার বান্দা। সাধ্য অনুযায়ী তোমার অঙ্গীকার ও প্রতিশ্রুতির উপর আছি। আমার কৃতকর্মের অনিষ্ট থেকে তোমার আশ্রয় চাই। আমার উপর তোমার নিয়ামত স্বীকার করছি ও আমার গুনাহও স্বীকার করছি; আমাকে ক্ষমা করো, তুমি ছাড়া গুনাহ ক্ষমা করার কেউ নেই।',
    'O Allah, You are my Lord, none has the right to be worshipped but You. You created me and I am Your servant, and I abide by Your covenant and promise as much as I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me and I acknowledge my sin, so forgive me, for none forgives sins except You.',
  ),
  Dua(
    'parents',
    'পরিবার',
    'Family',
    'পিতা-মাতার জন্য দোয়া',
    'Dua for parents',
    'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    'Rabbir-hamhuma kama rabbayani saghira',
    'হে আমার রব, তাঁদের প্রতি দয়া করুন যেমন তাঁরা শৈশবে আমাকে লালন-পালন করেছেন। (সূরা ইসরা ১৭:২৪)',
    'My Lord, have mercy on them as they raised me when I was small. (Quran 17:24)',
  ),
  Dua(
    'travel',
    'সফর',
    'Travel',
    'সফরের দোয়া',
    'Travel dua',
    'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin, wa inna ila rabbina lamunqalibun',
    'পবিত্র তিনি, যিনি এটিকে আমাদের অধীন করেছেন, অথচ আমরা এতে সক্ষম ছিলাম না; আর আমরা অবশ্যই আমাদের রবের দিকে ফিরে যাব। (সূরা যুখরুফ ৪৩:১৩-১৪)',
    'Glory to Him who subjected this to us, and we could not have done it ourselves; and to our Lord we shall return. (Quran 43:13-14)',
  ),
  Dua(
    'knowledge',
    'জ্ঞান',
    'Knowledge',
    'জ্ঞান বৃদ্ধির দোয়া',
    'Dua for knowledge',
    'رَّبِّ زِدْنِي عِلْمًا',
    'Rabbi zidni ilma',
    'হে আমার রব, আমার জ্ঞান বৃদ্ধি করে দিন। (সূরা ত্বা-হা ২০:১১৪)',
    'My Lord, increase me in knowledge. (Quran 20:114)',
  ),
  Dua(
    'goodness',
    'দুনিয়া ও আখিরাত',
    'World & Hereafter',
    'দুনিয়া ও আখিরাতের কল্যাণের দোয়া',
    'Good in this world and the next',
    'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    'Rabbana atina fid-dunya hasanah, wa fil-akhirati hasanah, wa qina adhaban-nar',
    'হে আমাদের রব, আমাদের দুনিয়াতে কল্যাণ দিন ও আখিরাতেও কল্যাণ দিন, আর জাহান্নামের শাস্তি থেকে রক্ষা করুন। (সূরা বাকারা ২:২০১)',
    'Our Lord, give us good in this world and good in the Hereafter, and shield us from the punishment of the Fire. (Quran 2:201)',
  ),
];

class Hadith {
  final String id;
  final String categoryBn;
  final String categoryEn;
  final String textBn;
  final String textEn;
  final String source;
  const Hadith(
    this.id,
    this.categoryBn,
    this.categoryEn,
    this.textBn,
    this.textEn,
    this.source,
  );
}

const hadiths = <Hadith>[
  Hadith(
    'h1',
    'নিয়ত',
    'Intention',
    'রাসূলুল্লাহ ﷺ বলেছেন: “সকল কাজ নিয়তের উপর নির্ভরশীল, আর প্রত্যেক ব্যক্তি তাই পাবে যা সে নিয়ত করেছে।”',
    'The Prophet ﷺ said: "Actions are but by intentions, and every person shall have only that which he intended."',
    'সহীহ বুখারী ১, সহীহ মুসলিম ১৯০৭',
  ),
  Hadith(
    'h2',
    'পবিত্রতা',
    'Purity',
    'রাসূলুল্লাহ ﷺ বলেছেন: “পবিত্রতা ঈমানের অর্ধেক, আর আলহামদুলিল্লাহ মিজান (দাঁড়িপাল্লা) পূর্ণ করে দেয়।”',
    'The Prophet ﷺ said: "Purity is half of faith, and Alhamdulillah fills the scale."',
    'সহীহ মুসলিম ২২৩',
  ),
  Hadith(
    'h3',
    'নামাজ',
    'Prayer',
    'রাসূলুল্লাহ ﷺ বলেছেন: “তোমাদের কারো দরজার সামনে নদী থাকলে আর সে প্রতিদিন পাঁচবার গোসল করলে তার গায়ে কি ময়লা থাকবে?” সাহাবীরা বললেন, না। তিনি বললেন: “পাঁচ ওয়াক্ত নামাজের উদাহরণও এমন; আল্লাহ এর দ্বারা গুনাহসমূহ মুছে দেন।”',
    'The Prophet ﷺ said: "If there were a river at your door and you bathed in it five times a day, would any dirt remain?" They said no. He said: "That is like the five prayers; Allah erases sins by them."',
    'সহীহ বুখারী ৫২৮, সহীহ মুসলিম ৬৬৭',
  ),
  Hadith(
    'h4',
    'জুম্মা',
    'Friday',
    'রাসূলুল্লাহ ﷺ বলেছেন: “যে ব্যক্তি শুক্রবারে সূরা কাহফ পড়বে, পরের শুক্রবার পর্যন্ত তার জন্য নূর আলোকিত থাকবে।”',
    'The Prophet ﷺ said: "Whoever reads Surah Al-Kahf on Friday will have a light that shines for him until the next Friday."',
    'সুনান আল-কুবরা, বায়হাকী ৫৯৯৬ (সহীহ)',
  ),
  Hadith(
    'h5',
    'আখলাক',
    'Character',
    'রাসূলুল্লাহ ﷺ বলেছেন: “তোমাদের মধ্যে সর্বোত্তম সেই ব্যক্তি, যার আখলাক (চরিত্র) সর্বোত্তম।”',
    'The Prophet ﷺ said: "The best among you are those who have the best manners and character."',
    'সহীহ বুখারী ৩৫৫৯',
  ),
  Hadith(
    'h6',
    'আখলাক',
    'Character',
    'রাসূলুল্লাহ ﷺ বলেছেন: “তোমাদের কেউ ততক্ষণ পূর্ণ মুমিন হতে পারবে না, যতক্ষণ না সে তার ভাইয়ের জন্য তাই পছন্দ করে যা নিজের জন্য পছন্দ করে।”',
    'The Prophet ﷺ said: "None of you truly believes until he loves for his brother what he loves for himself."',
    'সহীহ বুখারী ১৩, সহীহ মুসলিম ৪৫',
  ),
  Hadith(
    'h7',
    'দান',
    'Charity',
    'রাসূলুল্লাহ ﷺ বলেছেন: “দান সম্পদ কমায় না।”',
    'The Prophet ﷺ said: "Charity does not decrease wealth."',
    'সহীহ মুসলিম ২৫৮৮',
  ),
  Hadith(
    'h8',
    'জ্ঞান',
    'Knowledge',
    'রাসূলুল্লাহ ﷺ বলেছেন: “যে ব্যক্তি জ্ঞান অন্বেষণের পথে চলে, আল্লাহ তার জন্য জান্নাতের পথ সহজ করে দেন।”',
    'The Prophet ﷺ said: "Whoever travels a path seeking knowledge, Allah makes easy for him a path to Paradise."',
    'সহীহ মুসলিম ২৬৯৯',
  ),
  Hadith(
    'h9',
    'ধৈর্য',
    'Patience',
    'রাসূলুল্লাহ ﷺ বলেছেন: “শক্তিশালী সেই নয় যে কুস্তিতে জেতে; প্রকৃত শক্তিশালী সে, যে রাগের সময় নিজেকে নিয়ন্ত্রণ করে।”',
    'The Prophet ﷺ said: "The strong is not the one who overcomes people by wrestling, but the one who controls himself when angry."',
    'সহীহ বুখারী ৬১১৪, সহীহ মুসলিম ২৬০৯',
  ),
  Hadith(
    'h10',
    'দোয়া',
    'Dua',
    'রাসূলুল্লাহ ﷺ বলেছেন: “দোয়াই ইবাদত।”',
    'The Prophet ﷺ said: "Dua (supplication) is worship."',
    'সুনান আবু দাউদ ১৪৭৯, তিরমিযী ২৯৬৯',
  ),
  Hadith(
    'h11',
    'কুরআন',
    'Quran',
    'রাসূলুল্লাহ ﷺ বলেছেন: “তোমাদের মধ্যে সর্বোত্তম সেই, যে কুরআন শেখে ও শেখায়।”',
    'The Prophet ﷺ said: "The best among you are those who learn the Quran and teach it."',
    'সহীহ বুখারী ৫০২৭',
  ),
  Hadith(
    'h12',
    'আয়াতুল কুরসি',
    'Ayatul Kursi',
    'রাসূলুল্লাহ ﷺ বলেছেন: যে ব্যক্তি রাতে ঘুমানোর আগে আয়াতুল কুরসি পড়বে, আল্লাহর পক্ষ থেকে তার জন্য একজন রক্ষক থাকবে এবং সকাল পর্যন্ত শয়তান তার কাছে আসতে পারবে না।',
    'The Prophet ﷺ said: Whoever recites Ayatul Kursi before sleeping, a guardian from Allah will remain with him and Satan will not approach him until morning.',
    'সহীহ বুখারী ২৩১১',
  ),
];
