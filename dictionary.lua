--[[
JPChat built-in dictionary.

Original work written for JPChat; see LICENSE. Game names (items, spells,
abilities, weapon skills, zones, key items, jobs) are NOT in this file: they
are read at runtime from the user's own Windower resources (see README).

Format:  { 'Japanese', 'English' [, solo = true] }
  solo = true  -> only translated when it stands alone: at the start/end of the
                  line, next to spaces/punctuation/ASCII, or next to another
                  translated term (so 白赤コ@2 works, but 白い does not).
Entries written only in katakana are automatically ignored when they sit inside
a longer katakana word (so テル does not fire inside ホテル).
Longest match always wins, and data/custom.lua overrides everything here.
]]

return {
    ------------------------------------------------------------------ jobs
    -- Full job names and one-character abbreviations come from res.jobs.
    -- These are common two-character shorthands not in the resources.
    { '白魔', 'WHM' }, { '黒魔', 'BLM' }, { '赤魔', 'RDM' }, { '青魔', 'BLU' },
    { '暗黒', 'DRK' }, { '竜騎', 'DRG' }, { '召喚', 'SMN' }, { 'からくり', 'PUP' },
    { '風水', 'GEO' }, { '魔導剣', 'RUN' }, { '踊り', 'DNC' },
    { 'サポ', 'sub' }, { 'サポジョブ', 'subjob' }, { 'サポートジョブ', 'subjob' },
    { 'メイン', 'main' }, { 'ジョブ', 'job' },

    ------------------------------------------------------------------ roles
    { '盾', 'tank' }, { 'タンク', 'tank' }, { '前衛', 'melee' }, { '後衛', 'backline' },
    { 'ヒーラー', 'healer' }, { '回復', 'healing' }, { 'アタッカー', 'DD' },
    { '支援', 'support' }, { '弱体', 'enfeebling' },

    ------------------------------------------------------------------ group
    { 'パーティ', 'party' }, { 'パーティー', 'party' }, { 'アライアンス', 'alliance' },
    { 'フルアラ', 'full alliance' }, { 'アラ', 'alliance' }, { 'ソロ', 'solo' },
    { 'ペア', 'duo' }, { 'メンバー', 'members' }, { 'メンバ', 'members' },
    { 'リーダー', 'leader' }, { 'リンクシェル', 'linkshell' }, { 'リンクパール', 'linkpearl' },
    { 'パール', 'pearl' }, { '固定', 'static' }, { '固定メンバー', 'static members' },

    ------------------------------------------------------------------ recruiting
    { '募集', 'Recruiting' }, { '募集中', 'Recruiting' }, { '募', 'Recruiting', solo = true },
    { '前', 'melee', solo = true }, { '殴れる', 'can melee' }, { '殴り無し', 'no meleeing needed' },
    { '殴りなし', 'no meleeing needed' }, { '殴り', 'melee hits' },
    { '初の方', 'first-timers' }, { '初めての方', 'first-timers' },
    { '経験少ない方', 'players with little experience' }, { '経験の少ない方', 'players with little experience' },
    { 'まったり', 'relaxed' }, { 'ゆるめの', 'relaxed' }, { 'ゆるめ', 'relaxed' },
    { 'ゆるく', 'casually' }, { 'ゆるゆる', 'relaxed' }, { '参照', 'see' }, { '急募', 'Urgently recruiting' },
    { '〆', '(closed)' }, { '〆切', 'closed' }, { '締め切り', 'closed' }, { '締切', 'closed' },
    { '満員', 'full' }, { '残り', 'remaining' }, { '枠', 'slot' }, { '空き', 'open' },
    { '空き枠', 'open slots' }, { '参加', 'join' }, { '参加者', 'participants' },
    { '参加希望', 'want to join' }, { '参加費', 'entry fee' }, { '希望', 'wanted' },
    { '歓迎', 'welcome' }, { '初心者', 'beginners' }, { '初心者歓迎', 'beginners welcome' },
    { '初見', 'first-timers' }, { '初見歓迎', 'first-timers welcome' },
    { '経験者', 'experienced players' }, { '経験者のみ', 'experienced players only' },
    { '必須', 'required' }, { '推奨', 'recommended' }, { '優遇', 'preferred' },
    { '不問', 'any OK' }, { '問わず', 'any OK' }, { '不可', 'not allowed' },
    { '可', 'OK', solo = true }, { '可能', 'possible' }, { '以上', 'or higher' },
    { '以下', 'or lower' }, { '未満', 'under' }, { '新規', 'new' },

    ------------------------------------------------------------------ trading
    { '売ります', 'Selling' }, { '売り', 'Selling' }, { '売', 'Selling', solo = true },
    { '買います', 'Buying' }, { '買い取り', 'Buying' }, { '買取', 'Buying' },
    { '買い', 'Buying' }, { '買', 'Buying', solo = true },
    { '求む', 'Wanted' }, { '求', 'Wanted', solo = true },
    { 'ギル', 'gil' }, { '競売', 'AH' }, { '競売所', 'AH' }, { 'バザー', 'bazaar' },
    { '出品', 'listing' }, { '値段', 'price' }, { '価格', 'price' }, { '相場', 'market price' },
    { '格安', 'cheap' }, { '安く', 'cheaply' }, { '交渉', 'negotiation' },
    { '応相談', 'negotiable' }, { '要相談', 'negotiable' }, { '相談', 'discuss' },
    { '即決', 'buyout' }, { '代行', 'carry service' }, { '寄付', 'donation' },
    { '素材', 'materials' }, { '装備', 'gear' }, { '装備品', 'equipment' },
    { '武器', 'weapon' }, { '防具', 'armor' }, { '合成', 'crafting' },

    ------------------------------------------------------------------ activities
    { '周回', 'runs' }, { '討伐', 'hunt' }, { '攻略', 'clear' }, { '練習', 'practice' },
    { '手伝い', 'help' }, { 'お手伝い', 'help' }, { '手伝います', "I'll help" },
    { '手伝って', 'help' }, { '手伝ってください', 'please help' },
    { '経験値', 'EXP' }, { '金策', 'gil-making' }, { '稼ぎ', 'farming' },
    { 'キャパシティポイント', 'capacity points' }, { 'キャパ', 'capacity points' },
    { 'メリットポイント', 'merit points' }, { 'メリポ', 'merits' },
    { 'ジョブポイント', 'job points' }, { 'ジョブポ', 'job points' },
    { 'マスターレベル', 'master level' }, { 'アイテムレベル', 'item level' },
    { 'レベル', 'level' }, { 'ドロップ', 'drop' }, { 'ロット', 'lot' },
    { 'フリーロット', 'free lot' }, { 'フリロ', 'free lot' }, { '分配', 'loot split' },
    { '山分け', 'split evenly' }, { '報酬', 'reward' },

    ------------------------------------------------------------------ content
    { 'オーメン', 'Omen' }, { 'オデシー', 'Odyssey' }, { 'シェオル', 'Sheol' },
    { 'ダイナミス', 'Dynamis' }, { 'ダイバージェンス', 'Divergence' },
    { 'アンバスケード', 'Ambuscade' }, { 'アンバス', 'Ambuscade' },
    { 'アビセア', 'Abyssea' }, { 'リンバス', 'Limbus' }, { 'サルベージ', 'Salvage' },
    { 'アサルト', 'Assault' }, { 'ビシージ', 'Besieged' },
    { 'エインヘリヤル', 'Einherjar' }, { 'ナイズル', 'Nyzul' },
    { 'ボイドウォッチ', 'Voidwatch' }, { 'ユニティ', 'Unity' }, { 'エミネンス', 'Eminence' },
    { 'エスカ', 'Escha' }, { 'レリック', 'Relic' }, { 'ミシック', 'Mythic' },
    { 'エンピリアン', 'Empyrean' }, { 'エンピ', 'Empyrean' }, { 'エルゴン', 'Ergon' },
    { 'プライム', 'Prime' }, { 'フェイス', 'Trust' }, { 'ミッション', 'mission' },
    { 'ジュノ', 'Jeuno' }, { 'サンドリア', "San d'Oria" }, { 'バストゥーク', 'Bastok' },
    { 'ウィンダス', 'Windurst' }, { 'アトルガン', 'Aht Urhgan' }, { '白門', 'Whitegate' },
    { 'アドゥリン', 'Adoulin' }, { 'クエスト', 'quest' },
    { 'バトルフィールド', 'battlefield' }, { 'ボス', 'boss' }, { '雑魚', 'trash mobs' },

    ------------------------------------------------------------------ time
    { '今から', 'starting now' }, { '今すぐ', 'right now' }, { '至急', 'ASAP' },
    { '時間', 'time' }, { '時間未定', 'time TBD' }, { '予定', 'planned' },
    { '毎日', 'daily' }, { '毎週', 'weekly' }, { '平日', 'weekdays' },
    { '週末', 'weekends' }, { '土日', 'weekends' }, { '今夜', 'tonight' },
    { '今日', 'today' }, { '明日', 'tomorrow' }, { '夜', 'night' }, { '深夜', 'late night' },
    { '日本時間', 'JST' }, { '開始', 'start' }, { '出発', 'departing' },
    { '集合', 'meet up' }, { '現地', 'on site' }, { '現地集合', 'meet on site' },
    { '揃い次第', 'once full' }, { '集まり次第', 'once enough people join' },
    { '終了', 'ended' }, { '延長', 'extended' },

    ------------------------------------------------------------------ talk
    { 'テル', 'tell' }, { 'テルください', 'please send a tell' },
    { 'テル下さい', 'please send a tell' }, { 'テルお願いします', 'please send a tell' },
    { 'テルで', 'by tell' }, { 'お気軽に', 'feel free' }, { '気軽に', 'feel free' },
    { 'お気軽にどうぞ', 'feel free' }, { 'どうぞ', 'go ahead' },
    { 'よろしく', 'thanks in advance' }, { 'よろしくお願いします', 'thanks in advance' },
    { '宜しく', 'thanks in advance' }, { '宜しくお願いします', 'thanks in advance' },
    { 'よろ', 'ty in advance', solo = true },
    { 'お願いします', 'please' }, { 'おねがいします', 'please' }, { 'お願い', 'please' },
    { 'ありがとう', 'thanks' }, { 'ありがとうございます', 'thank you' },
    { 'ありがとうございました', 'thank you' }, { 'あり', 'ty', solo = true },
    { 'ありがと', 'thanks' }, { 'ありがとー', 'thanks' }, { 'ありがと〜', 'thanks' },
    { 'ありがとね', 'thanks' }, { 'ありがとう〜', 'thanks' },
    { 'あじゃじゃした', 'thanks' }, { 'あざす', 'thanks' }, { 'あざっす', 'thanks' },
    { 'あざっした', 'thanks' }, { 'あざーす', 'thanks' },
    { 'はい', 'yes', solo = true }, { 'いいえ', 'no' },
    { 'よろしくです', 'thanks in advance' }, { 'よろしくね', 'thanks in advance' },
    { 'よろしくおねがいします', 'thanks in advance' }, { 'よろしくおねがいしまーす', 'thanks in advance' },
    { 'よろしくお願いしまーす', 'thanks in advance' }, { 'よろしくお願いします〜', 'thanks in advance' },
    { 'よろしくお願いしますー', 'thanks in advance' }, { 'よろしくお願い致します', 'thanks in advance' },
    { 'お願いしまーす', 'please' }, { 'おねがいしまーす', 'please' },
    { '使って', 'use' }, { '使ってください', 'please use' }, { '使います', 'using' },
    { '入ります', 'going in' }, { '入りました', "I'm in" }, { 'はいりました', "I'm in" },
    { '育てる', 'build up' }, { '育てるのが', 'building up' }, { '大変', 'tough' },
    { '傍観', 'sit out' },
    { 'お疲れ様', 'good work' }, { 'お疲れ様でした', 'good work' },
    { 'お疲れさまでした', 'good work' }, { 'おつかれさま', 'good work' },
    { 'おつかれ', 'gj' }, { 'おつ', 'gj', solo = true }, { '乙', 'gj', solo = true },
    { 'すみません', 'sorry' }, { 'すいません', 'sorry' }, { 'ごめんなさい', 'sorry' },
    { 'ごめん', 'sorry' }, { '了解', 'roger' }, { '了解です', 'roger' },
    { 'りょ', 'roger', solo = true }, { 'おけ', 'ok', solo = true },
    { 'こんにちは', 'hello' }, { 'こんばんは', 'good evening' }, { 'おはよう', 'good morning' },
    { 'おはようございます', 'good morning' }, { 'はじめまして', 'nice to meet you' },
    { '初めまして', 'nice to meet you' }, { 'ただいま', "I'm back" },
    { 'おかえり', 'welcome back' }, { 'おかえりなさい', 'welcome back' },
    { 'おやすみ', 'good night' }, { 'おやすみなさい', 'good night' },
    { '落ちます', 'logging off' }, { '寝落ち', 'fell asleep' }, { '離席', 'AFK' },
    { '戻りました', "I'm back" }, { '待って', 'wait' }, { '待ってください', 'please wait' },
    { '少々お待ちください', 'one moment please' }, { 'お待たせしました', 'sorry for the wait' },
    { 'いいですよ', 'sure' }, { '大丈夫', 'OK' }, { '大丈夫です', "it's OK" },
    { '無理', "can't" }, { '誰か', 'anyone' }, { '誘って', 'invite me' },
    { '誘います', "I'll invite" }, { '誘い', 'invite' }, { '招待', 'invite' },
    { '英語', 'English' }, { '日本語', 'Japanese' }, { '日本人', 'Japanese players' },
    { '外国人', 'non-Japanese players' }, { '海外', 'overseas' }, { '鯖', 'server' },
    ------------------------------------------------------------------ odyssey
    -- Sheol Gaol boss katakana: written by JP players as "Name（カナ）" in
    -- https://leaguemili.com/blog-entry-2160.html (Atonement 3-4), and from the
    -- boss title names on https://wiki.ffo.jp/html/38137.html (Atonement 1-2).
    { 'デランデ', 'Dealan-dhe' }, { 'シグリ', 'Sgili' }, { 'ウブナイ', 'U Bnai' },
    { 'ゴグマゴグ', 'Gogmagog' }, { 'アリステウス', 'Aristaeus' },
    { 'ラスコフニチェ', 'Raskovniche' }, { 'マーモルクレブス', 'Marmorkrebs' },
    { 'マーモルクレブ', 'Marmorkrebs' }, { 'ギゲローラム', 'Gigelorum' },
    { 'プロクネ', 'Procne' }, { 'ヘンウェン', 'Henwen' }, { 'ゼヴィオソ', 'Xevioso' },
    { 'ンガイ', 'Ngai' }, { 'カルーンガ', 'Kalunga' }, { 'カルンガ', 'Kalunga' }, { 'オンゴ', 'Ongo' },
    { 'ムボゼ', 'Mboze' }, { 'アレバティ', 'Arebati' }, { 'バンバ', 'Bumba' },
    { 'ブンバ', 'Bumba' },
    -- Romaji seen in a real yell ("banbaＶ２５でＲＰ稼ぎ").
    { 'banba', 'Bumba' }, { 'Banba', 'Bumba' }, { 'BANBA', 'Bumba' },
    { 'おでA', 'Odyssey Sheol A' }, { 'おでB', 'Odyssey Sheol B' }, { 'おでC', 'Odyssey Sheol C' },
    { 'おでa', 'Odyssey Sheol A' }, { 'おでb', 'Odyssey Sheol B' }, { 'おでc', 'Odyssey Sheol C' },
    { 'オデA', 'Odyssey Sheol A' }, { 'オデB', 'Odyssey Sheol B' }, { 'オデC', 'Odyssey Sheol C' },
    { 'シェオルA', 'Sheol A' }, { 'シェオルB', 'Sheol B' }, { 'シェオルC', 'Sheol C' },
    { 'アンプ', 'Moogle Amp' }, { 'モグアンプ', 'Moogle Amp' },
    -- Battlefield added Nov 2023; English name per https://wiki.ffo.jp/html/39177.html
    { '桃色輪舞曲', 'Peach Power' }, { '輪舞曲', 'Peach Power' },
    { 'シェオルジェール', 'Sheol Gaol' }, { 'シェオル ジェール', 'Sheol Gaol' },
    { 'ジェール', 'Gaol' }, { 'jiェーru', 'Gaol' }, { 'ジェ-ル', 'Gaol' },
    { 'リエンフォースポイント', 'RP' }, { 'モグセグメント', 'Mog Segments' },
    { '撃破', 'defeat' }, { '撃破メモ', 'kill notes' },
    { '進めて無くても', 'even without progress' }, { '進めてなくても', 'even without progress' },
    { '進めてない', 'not progressed' }, { '進めて無い', 'not progressed' },

    ------------------------------------------------------------------ verbs
    { '参加出来ます', 'can join' }, { '参加できます', 'can join' },
    { '参加可能', 'can join' }, { '出来ます', 'can' }, { 'できます', 'can' },
    { 'ください', 'please' }, { '下さい', 'please' }, { '行きます', 'going' },
    { '行きませんか', 'want to go?' }, { '行きましょう', "let's go" }, { '行こう', "let's go" },
    { 'すぐ', 'right away' }, { '戻ります', "I'll be back" }, { 'ちょっと', 'a bit' },
    { '挑発', 'Provoke' },
    -- question phrases with the ? attached, so the English doesn't show '??'
    { 'いきませんか？', 'want to go?' },
    { 'いきませんか?', 'want to go?' },
    { '行きませんか？', 'want to go?' },
    { '行きませんか?', 'want to go?' },
    { '行きますか？', 'shall we go?' },
    { '行きますか?', 'shall we go?' },
    { 'いきますか？', 'shall we go?' },
    { 'いきますか?', 'shall we go?' },

    ------------------------------------------------------------------ 1.3: content
    -- Sinister Reign spelling per https://wiki.ffo.jp (page シニスターレイン)
    { 'シニスターレイン', 'Sinister Reign' }, { 'シニスタ', 'Sinister Reign' },
    { 'シニスター', 'Sinister Reign' }, { 'ソーティ', 'Sortie' },
    { 'おでしー', 'Odyssey' }, { 'おでしーA', 'Odyssey Sheol A' }, { 'おでしーB', 'Odyssey Sheol B' },
    { 'おでしーC', 'Odyssey Sheol C' }, { 'おでしーa', 'Odyssey Sheol A' },
    { 'おでしーb', 'Odyssey Sheol B' }, { 'おでしーc', 'Odyssey Sheol C' },
    -- Ambuscade difficulty: a bare とて is "very difficult" in practice
    { 'とて', 'VD' }, { 'とても', 'very' }, { 'とてむず', 'VD' }, { 'とてもむずかしい', 'Very Difficult' },
    { 'むずかしい', 'Difficult' }, { 'むず', 'Difficult', solo = true }, { 'ふつう', 'Normal' },
    { '銀', 'Silver', solo = true }, { '金', 'Gold', solo = true }, { '銅', 'Bronze', solo = true },
    { 'クリア目的', 'aiming to clear' }, { 'クリア', 'clear' }, { '目的', 'goal' },
    { 'なんでも', 'any job' }, { '何でも', 'any job' }, { '現', 'In party', solo = true },
    { '現在', 'In party' }, { '募集です', 'Recruiting' }, { '募集中です', 'Recruiting' },
    { '〆ます', '(closed)' }, { 'いきます', 'going' }, { 'いきませんか', 'want to go?' },
    { 'ほど', 'or so' }, { '関係ありません', "doesn't matter" }, { '関係なし', "doesn't matter" },
    { 'ジョブ経験関係ありません', "job and experience don't matter" }, { '経験', 'experience' },
    { '補充', 'filling spots' }, { '叫びます', "I'll yell" }, { '章', 'chapter' },
    -- Item short forms (full names come from the game's item list)
    { 'ファナチク', 'Fanatic Gloves' }, { 'レイライン', 'Leyline Gloves' },
    { 'ふぁなちく', 'Fanatic Gloves' }, { 'れいらいん', 'Leyline Gloves' },
    { 'サムヌーハ', 'Samnuha' }, { 'サムヌー', 'Samnuha' }, { 'リリトゥ', 'Lilitu' },
    { 'フローラル', 'Floral' }, { 'ダンペニング', 'Dampening Tam' }, { 'ニャメ', 'Nyame' },
    { 'パケ', 'Moglophone' }, { 'オグメ', 'augments' }, { 'オグ', 'augments' },
    { 'マックス', 'max' }, { 'アンハッピーセット', '"Unhappy Meal" (bad drops)' },
    -- Crafts (names per the game's skill list)
    { '錬金術', 'Alchemy' }, { '鍛冶', 'Smithing' }, { '彫金', 'Goldsmithing' },
    { '裁縫', 'Clothcraft' }, { '革細工', 'Leathercraft' }, { '骨細工', 'Bonecraft' },
    { '木工', 'Woodworking' }, { '調理', 'Cooking' }, { '釣り', 'Fishing' }, { '錬成', 'Synergy' },
    { '（光）', '(Light)' }, { '（闇）', '(Dark)' }, { '（炎）', '(Fire)' }, { '（氷）', '(Ice)' },
    { '（風）', '(Wind)' }, { '（土）', '(Earth)' }, { '（雷）', '(Lightning)' }, { '（水）', '(Water)' },

    ------------------------------------------------------------------ 1.3: Odyssey / run talk
    { '続けていく人', 'those continuing' }, { '続けていく人は', 'those continuing:' },
    { '一度出てね', 'exit once' }, { 'でてね', 'exit' }, { '出てね', 'exit' }, { 'でたら', 'once out' },
    { '入って', 'enter' }, { '入るね', "I'll go in" }, { 'すぐ入ります', 'going in right away' },
    { '全員', 'everyone' }, { '後に', 'later' }, { '基本的に', 'basically' },
    { '見てるだけ', 'just watching' }, { '見てるだけなので', "you'll just be watching, so" },
    { '後ろの壁', 'rear wall' }, { 'さがって', 'back off' }, { '時間がくるまで', "until time's up" },
    { 'ご自由に', 'as you like' }, { 'お過ごしください', 'spend your time' },
    { '次でラスト', 'next is the last' }, { 'ラスト', 'last' }, { '次行く方', 'those going next' },
    { 'RPため', 'RP farming' }, { 'セグメント', 'segments' }, { '即死', 'instant death' },
    { '一部の', 'some of the' }, { '減りました', 'HP went down' }, { 'へりました', 'HP went down' },
    -- 切れた (kanji) with an item means "ran out" (パケ切れた = Moglophone ran out);
    -- the kana forms are kept as "snapped" for a boss that goes berserk/bugs out.
    { 'きれた', 'broke (snapped)' }, { '切れた', 'ran out' }, { 'キレた', 'broke (snapped)' },
    { 'っぽい', 'looks like' }, { 'だっしゅ', 'on my way' }, { 'かぶってた', 'had the wrong thing on' },
    { 'きがえました', 'changed gear' }, { '着替えました', 'changed gear' },
    { '近くに来てね', 'come close' }, { 'MP回復', 'MP recovery' }, { 'キャリー', 'carry' },
    { 'ペット', 'pet' }, { 'ペット食', 'pet food' }, { '脚', 'legs', solo = true }, { 'そうび', 'gear' },
    { 'リゲイン', 'Regain' }, { '育てる', 'build up' },

    ------------------------------------------------------------------ 1.3: conversation
    { 'お疲れ様です', 'good work' }, { 'おつかれさまー', 'good work' }, { 'おつかれさまです', 'good work' },
    { 'ありがとです', 'thanks' }, { 'ありがとー', 'thanks' }, { 'ごちでした', 'thanks for the treat' },
    { 'ごちー', 'thanks for the treat' }, { 'ごち', 'thanks for the treat', solo = true },
    { 'ごちそうさま', 'thanks for the treat' }, { 'ごちそうさまでした', 'thanks for the treat' },
    { 'そうなんですね', 'I see' }, { 'たしかに', 'true' }, { '確かに', 'true' },
    { '早かった', 'that was fast' }, { '早かったですね', 'that was fast' },
    { '承知しました', 'understood' }, { 'ぜひ', 'by all means' }, { 'ぜひお願いします', 'please do' },
    { '全然', 'totally' }, { 'うれしい', 'happy' }, { 'うれしかった', 'was happy' },
    { 'うれしいです', "I'm happy" }, { '悲しかった', 'was sad' }, { '申し訳なかった', 'sorry about' },
    { '申し訳ない', 'sorry' }, { '残念ながら', 'sadly' }, { 'つまらない', 'boring' }, { 'かも', 'maybe' },
    { '手伝えない', "can't help" }, { '参加させて', 'let me join' }, { '床芸', 'floor act (lying dead)' },
    { '初めて', 'first time' }, { '初めてだった', 'it was my first time' }, { 'もらえて', 'getting' },
    { 'またね', 'see you' }, { 'またおねがいします', 'hope to party again' },
    { 'またお願いします', 'hope to party again' }, { '抜けます', 'dropping out' },
    { 'それでは', 'well then' }, { 'それで', 'with that' }, { 'じゃ', 'well then', solo = true },
    { '行きますか', 'shall we go?' }, { 'いきますか', 'shall we go?' },
    { 'すみませんが', 'sorry, but' }, { 'あっち', 'that one' }, { 'こっち', 'this one' },
    { '意識とんでました', 'I zoned out' }, { 'もったいない', 'what a waste' },
    { 'ふむ', 'hmm', solo = true }, { 'ふん', 'hmph', solo = true }, { '交換', 'trade' },
    { 'しか', 'only', solo = true }, { '一応', 'technically' }, { '昔', 'back in the day', solo = true },
    { '追加', 'added' }, { '楽に', 'easier' }, { '見て', 'check' }, { 'みて', 'check' },
    { '教えて貰った', 'taught me' }, { '教えてもらった', 'taught me' }, { '作って', 'make' },
    { '嫌な顔', 'dirty looks' }, { '可哀想', 'pitiful' }, { 'かわいそう', 'pitiful' }, { 'あげた', 'leveled' },
    { 'ちょと', 'a bit' }, { 'りせき', 'AFK' }, { 'りせきします', 'going AFK' }, { '離席します', 'going AFK' },
    { '行ってらっしゃい', 'take care' }, { '行ってらっさい', 'take care' }, { 'いってらっしゃい', 'take care' },
    { 'いってら', 'take care' }, { 'いってらです', 'take care' },
    { 'む', 'hm', solo = true }, { 'あら', 'oh my', solo = true }, { 'ぬおー', 'gahh' }, { 'うん', 'yeah', solo = true },
    { 'いりません', "don't need" }, { '持ち合わせ', 'already have' },
    { 'いやな流れ', 'bad streak' }, { '流れ', 'streak' }, { 'くそ', 'dammit' }, { 'くそお', 'dammit' },
    { 'だけ', 'only' }, { 'ありがと〜', 'thanks' }, { '大変', 'tough' }, { '傍観', 'sit out' },
    ------------------------------------------------------------------ 1.4: jobs and roles
    -- 吟 is BRD (吟遊詩人), used as often as 詩 in job lists
    { '吟', 'BRD', solo = true }, { '回', 'healer', solo = true },
    -- 肉 / 肉壁 = "meat (wall)", JP slang for a meat shield; ナ肉 = PLD as the meat shield
    { '肉', 'meat shield (tank)', solo = true }, { '肉壁', 'meat shield (tank)' },
    { 'つよ前衛', 'strong melee' }, { '火力', 'DD' }, { 'アタッカーさん', 'DD' },

    ------------------------------------------------------------------ 1.4: joining words
    { 'など', 'etc.' }, { 'から', 'from' }, { 'どれか', 'any one of' }, { '数名', 'a few people' },
    { '名様', 'people' }, { 'くらい', 'about' }, { 'ぐらい', 'about' },

    ------------------------------------------------------------------ 1.4: content
    { '桃色', 'Peach Power' }, { 'リンバス', 'Limbus' }, { '一周', 'one run' }, { '1周', 'one run' },
    { 'あぽりおん', 'Apollyon' }, { 'てめなす', 'Temenos' }, { 'アポリオン', 'Apollyon' },
    { 'テメナス', 'Temenos' }, { 'そて', 'Sortie' }, { 'ナイズル', 'Nyzul' }, { 'トークン', 'tokens' },
    { 'セグぽ', 'segments' }, { 'セグポ', 'segments' }, { 'おでB', 'Odyssey Sheol B' },
    { 'ゆるおで', 'relaxed Odyssey' }, { 'ゆるおでA', 'relaxed Odyssey Sheol A' },
    { 'ゆるおでB', 'relaxed Odyssey Sheol B' }, { 'ゆるおでC', 'relaxed Odyssey Sheol C' },
    { '殲滅', 'clear everything' }, { '開放', 'unlock' }, { '解放', 'unlock' },
    { 'ベガリー', 'Vagary' }, { 'クロ巣', "Crawlers' Nest" }, { '範囲狩り', 'AoE farming' },
    { '粒子', 'particles' }, { '箱開け', 'opening chests' },

    ------------------------------------------------------------------ 1.4: recruiting phrases
    -- サチコ = サーチコメント (search comment)
    { 'サチコ', 'search comment' }, { 'サチコメ', 'search comment' },
    { 'サチコ参照', 'see search comment' }, { 'サチ参', 'see search comment' },
    { 'ジョブ不問', 'any job' }, { 'JOB不問', 'any job' }, { 'ジョブ色々', 'any job' },
    { 'マスポ', 'master points' }, { 'マスポ可', 'master points OK' },
    { '初＆復帰者', 'first-timers & returning players' }, { '復帰者', 'returning players' },
    { '行きたい方いませんか', 'anyone want to go?' }, { 'いかがですか', 'how about it?' },
    { '進んで無くても', "even if you haven't progressed" },
    { '進んでない方も', "even if you haven't progressed" },
    { '購入フラグ', 'purchase unlock' }, { 'トリガ不要', 'no trigger needed' },
    { 'トリガー不要', 'no trigger needed' },
    -- いけるとこまで = aim for the full run, happy with however far the group gets
    { 'いけるとこまで', 'as far as we can get' }, { '逝きませんか', 'want to go?' },
    { '付き合ってくれる暇な方', 'anyone free to come along' }, { '暇な方', 'anyone free' },
    { '団体', 'as a group' }, { '分担', 'split up' }, { 'まずはお試しで', 'try it out first' },
    { 'お試しで', 'to try it out' }, { '日付変わった後に', 'after midnight' },
    { 'らすとえーる', 'last call' }, { 'ラストエール', 'last call' },
    { 'おk', 'ok' }, { 'おｋ', 'ok' }, { '募集していまーす', 'Recruiting' },
    { '募集しています', 'Recruiting' }, { '募集します', 'Recruiting' },
    { 'ぼしゅうです', 'Recruiting' }, { 'ぼしゅう', 'Recruiting' },
    { '低めML', 'low ML' }, { '放置', 'AFK OK' }, { '途中抜け', 'leaving partway OK' },
    { '途中抜け◎', 'leaving partway OK' }, { 'ラストシャウト', 'last shout' },
    { 'ラストシャウトです', 'last shout' },

    ------------------------------------------------------------------ 1.4: greetings
    { 'ハッピーハロウィーン', 'Happy Halloween' }, { 'ハッピーハロウィン', 'Happy Halloween' },
    { 'メリークリスマス', 'Merry Christmas' }, { 'メリクリ', 'Merry Christmas' },
    { 'あけましておめでとうございます', 'Happy New Year' }, { 'あけおめ', 'Happy New Year' },
    { 'ことよろ', 'looking forward to this year' }, { 'おめでとう', 'congrats' },
    { 'おめでとうございます', 'congratulations' }, { 'おめ', 'grats', solo = true },
    ------------------------------------------------------------------ 1.5: content
    { 'ソーティー', 'Sortie' }, { 'ダイバ', 'Divergence' }, { 'ダイバー', 'Divergence' },
    { 'ダイバージェンス', 'Divergence' }, { 'さんど', "San d'Oria" }, { 'サンド', "San d'Oria" },
    { 'お墓', "King Ranperre's Tomb" }, { 'マス', 'master points', solo = true },
    { 'メイジャン', 'Magian' }, { 'サーラメーヤ', 'Sarameya' }, { '区画', 'sector' },
    { 'ジェールAT2', 'Gaol Atonement 2' }, { 'ジェールAT1', 'Gaol Atonement 1' },
    { 'ジェールAT3', 'Gaol Atonement 3' }, { 'ジェールAT4', 'Gaol Atonement 4' },
    { '波1ボス', 'wave 1 boss' }, { 'レリック', 'relic' }, { 'エミネンス消化', 'finishing Eminence objectives' },
    { '乱獲', 'mass farming' }, { '目標', 'target' }, { 'アポ', 'Apollyon' }, { 'アポメ', 'Apollyon (closed)' },
    { 'BC', 'battlefield' }, { '占有', 'private instance' }, { 'イドなし', 'no Idris' },
    { '3曲OK', '3-song BRD OK' }, { 'w1w2', 'waves 1-2' },
    -- トリガー: the entry item for a fight
    { 'トリガー', 'trigger' }, { 'トリガー取り', 'getting the trigger' },
    { 'トリガー取りから', 'starting from getting the trigger' }, { '回分あります', 'runs worth of triggers on hand' },

    ------------------------------------------------------------------ 1.5: jobs, roles, races
    -- 笛 (flute) is common shorthand for BRD on some servers
    { '笛', 'BRD', solo = true }, { 'いずれか', 'any of' }, { 'ヒュム', 'Hume' }, { 'ガルカ', 'Galka' },
    { 'ミスラ', 'Mithra' }, { 'タルタル', 'Tarutaru' }, { 'エルヴァーン', 'Elvaan' },
    { '出せる人', 'anyone who can bring' }, { '参加者', 'participants' },

    ------------------------------------------------------------------ 1.5: recruiting phrases
    { '構成は来た人で相談', 'party setup decided by whoever comes' }, { '構成', 'party setup' },
    { '只今', 'currently' }, { '中止アリ', 'may cancel' }, { '中止あり', 'may cancel' },
    { '失敗しても気楽に', 'no pressure if we fail' }, { '気楽に', 'relaxed' },
    { 'ご応募ください', 'please apply' }, { '来る方', 'anyone coming' },
    { 'したい方いませんか', 'anyone want to?' }, { 'したい方', 'anyone who wants to' },
    { 'コメ参照', 'see comment' }, { 'ゆるっと', 'relaxed' }, { 'のみ', 'only' },
    { 'からでも', 'is fine' },
    { '続けて行く方は', 'those continuing:' }, { '続けて行く方', 'those continuing' },
    { 'かせぎ', 'farming' }, { '稼ぎに', 'farming' },

    ------------------------------------------------------------------ 1.5: sign-offs
    { 'お騒がせしました', 'sorry for the noise' }, { 'Yell失礼しました', 'sorry for the yelling' },
    { '失礼しました', 'sorry for the trouble' }, { '長々とお騒がせしました', 'sorry for the long spam' },
    { '長々とお騒がせ致しました', 'sorry for the long spam' }, { '圧倒的〆', 'totally closed' },
    { 'そろそろ〆', 'closing soon' }, { '〆ました', '(closed)' },
    -- まる = the ○ (PlayStation "confirm") spelled out; shown as ○ like the symbol itself
    { 'まる', '○', solo = true },
    -- stretched question endings (かぁ？), so the English doesn't show a stray "ぁ?"
    { '行きませんかぁ？', 'want to go?' }, { '行きませんかぁ', 'want to go?' },
    { 'いきませんかぁ？', 'want to go?' }, { 'いきませんかぁ', 'want to go?' },
    { '離脱', 'leaving' }, { '離脱します', 'leaving' },
    { 'ダイバージュ', 'Divergence' }, { 'あります', 'available' }, { '一戦', 'one fight' },
    { 'サチコメ参照のうえ', 'after reading the search comment' }, { 'サチコ参照のうえ', 'after reading the search comment' },
    ------------------------------------------------------------------ 1.6: Delve
    -- メナス = Delve: its Japanese name is メナスインスペクター (Menace Inspector)
    { 'メナス', 'Delve' }, { 'メナスの', 'Delve:' }, { 'メナポ', 'Delve points' },
    { 'マリアミ', 'Marjami' }, { 'ヨルシア', 'Yorcia' }, { 'カミール', 'Kamihr' },
    { 'キャンペーン', 'campaign' }, { 'へいきませんか', 'want to go to?' },
    { 'へいきませんか？', 'want to go to?' },

    ------------------------------------------------------------------ 1.6: content / places
    { 'ナイズルトークン', 'Nyzul tokens' }, { '範囲じょぶ', 'AoE jobs' }, { '範囲ジョブ', 'AoE jobs' },
    { 'バス', 'Bastok' }, { '両手', 'two-handed' }, { '両手前衛', 'two-handed melee' },

    ------------------------------------------------------------------ 1.6: recruiting
    { 'お手伝いさん', 'helpers' }, { 'アタッカージョブ', 'DD jobs' }, { '大募集中', 'big recruiting push' },
    { '一緒に行く方いませんか', 'anyone want to come along?' }, { '一緒に', 'together' },
    { 'すぐです', 'right away' }, { '軽く', 'quick' }, { 'しませんか', 'want to?' },
    { 'ませんか', 'want to?' }, { '稼ぎませんか', 'want to farm?' }, { '稼ぎしませんか', 'want to farm?' },
    { 'ジョブ何でも', 'any job' }, { 'ジョブ不問です', 'any job' },
    { 'サチコメ確認', 'check the search comment' }, { '確認', 'check' },
    { '可能ジョブ添えて', 'with the jobs you can play' }, { 'ジョブ添えて', 'with your job' },
    { '添えて', 'with' }, { '質問等お気軽に', 'feel free to ask questions' }, { '質問等', 'questions etc.' },
    { 'ラストです', 'last call' }, { 'ぼしゅうラストです', 'last call for recruiting' }, { 'らすと', 'last call' },
    { 'さくっと', 'quick' }, { '勝っても負けても', 'win or lose' }, { 'おためし', 'to try it out' },
    { 'いってみませんか', 'want to give it a shot?' },
    -- あたり after a job list (詩コ白赤あたり) = "or thereabouts"; having it in the
    -- dictionary is also what lets the stand-alone job letters in front of it translate
    { 'あたり', 'or thereabouts' }, { 'いなそうなので', "looks like nobody's around, so" },
    { '叫ぶ', 'more yells' }, { 'いつも', 'as always' }, { '他', 'others', solo = true },
    -- 〆 typed in romaji (shime)
    { 'sime', '(closed)' }, { 'shime', '(closed)' },

    ------------------------------------------------------------------ 1.6: trading
    { 'ありますか', 'anyone have it?' }, { '売ってますか', 'anyone selling?' },
    { '余ったら捨てます', "will toss the leftovers" }, { '競売より', 'than the AH' },
    { 'かなり', 'way' }, { '安くします', "I'll sell cheap" }, { '安くしますよ', "I'll sell cheap" },
    -- よろしかったら must be a whole entry: しか inside it used to read as "only"
    { 'よろしかったら', "if you'd like" }, { 'よかったら', "if you'd like" },
    { '銘入り', 'signed (crafter-named)' }, { 'ひとつ', 'each' },
    ------------------------------------------------------------------ 1.7
    -- full spelling of いけるとこまで: aim for a full run, happy with however far we get
    { '行けるところまで', 'as far as we can get' }, { 'いけるところまで', 'as far as we can get' },
    { '何個でも', 'any quantity' }, { '前も', 'melee too' },
}
