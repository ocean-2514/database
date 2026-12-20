-- =============================================================
-- 08_expand_data.sql —— 数据扩充：现代诗歌（中国现当代 + 外国近现代）
-- 《诗歌信息检索与赏析管理系统》数据库脚本 8/8
-- 在 07_seed_data.sql 之后执行，可重复执行（幂等）：
--   * 流派 / 诗人 / 诗集按名称判重，已存在则跳过；
--   * 诗歌按标题判重；
--   * 诗歌-流派、诗集-诗歌 关系用 INSERT IGNORE（复合主键防重）。
-- 内容说明：
--   * 原 13 首现代诗正文更新为完整篇目；
--   * 新增 12 个流派、70 位诗人、22 部诗集、44 首诗歌
--     （中国公版现代诗 6 首 + 外国公版诗 38 首，保留原文）、
--     27 条流派归属与 12 条诗集收录关系。
-- 版权说明：现当代诗歌（含仍在版权保护期内的作品）仅用于课程教学演示，不作商业用途；
--   正式对外提供服务请使用公版作品或获得授权。外国诗歌与部分中国现代诗为公版作品。
-- 说明：word_count 不落表，查询时用 CHAR_LENGTH(content) 派生。
-- =============================================================
USE poetry_db;
SET NAMES utf8mb4;

-- ---------- 新增流派 ----------
INSERT INTO genre (genre_name, description)
SELECT '七月派', '20世纪30-40年代围绕《七月》等刊物形成的诗歌流派, 强调主观精神与现实的拥抱, 代表诗人有艾青、胡风等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '七月派');

-- ---------- 新增诗人(13位, 一人一首名作) ----------
INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '闻一多', NULL, '男', 1899, 1946, '中国', '新月派代表诗人、学者, 提倡"三美", 代表诗集《红烛》《死水》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '闻一多');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '刘半农', NULL, '男', 1891, 1934, '中国', '新文化运动先驱, 语言学上首创"她"字, 代表作《教我如何不想她》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '刘半农');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '冰心', '谢婉莹', '女', 1900, 1999, '中国', '小诗体代表诗人、散文家, 出版诗集《繁星》《春水》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '冰心');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '林徽因', NULL, '女', 1904, 1955, '中国', '建筑学家、诗人, 代表作《你是人间的四月天》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '林徽因');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '卞之琳', NULL, '男', 1910, 2000, '中国', '现代派诗人, 诗风智性凝练, 代表作《断章》、诗集《鱼目集》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '卞之琳');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '郭沫若', NULL, '男', 1892, 1978, '中国', '新诗奠基人之一, 代表诗集《女神》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '郭沫若');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '艾青', NULL, '男', 1910, 1996, '中国', '七月派代表诗人, 以土地与太阳为核心意象, 代表作《大堰河——我的保姆》《我爱这土地》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '艾青');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '顾城', NULL, '男', 1956, 1993, '中国', '朦胧诗派代表诗人, 被称为"童话诗人", 代表作《一代人》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '顾城');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '余光中', NULL, '男', 1928, 2017, '中国', '现当代诗人、散文家, 代表作《乡愁》《白玉苦瓜》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '余光中');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '郑愁予', NULL, '男', 1933, NULL, '中国', '现代派诗人, 代表作《错误》, 被称为"中国的中国诗人"。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '郑愁予');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '席慕蓉', NULL, '女', 1943, NULL, '中国', '当代女诗人、画家, 代表诗集《七里香》《无怨的青春》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '席慕蓉');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '汪国真', NULL, '男', 1956, 2015, '中国', '当代诗人, 诗句清朗励志, 在二十世纪九十年代风靡校园。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '汪国真');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '食指', '郭路生', '男', 1948, NULL, '中国', '朦胧诗先驱, 代表作《相信未来》《这是四点零八分的北京》。'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '食指');

-- ---------- 原扩充诗歌(13首，正文为完整篇目) ----------
INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '死水',
       '这是一沟绝望的死水，\n清风吹不起半点漪沦。\n不如多扔些破铜烂铁，\n爽性泼你的剩菜残羹。\n\n也许铜的要绿成翡翠，\n铁罐上锈出几瓣桃花；\n再让油腻织一层罗绮，\n霉菌给他蒸出些云霞。\n\n让死水酵成一沟绿酒，\n漂满了珍珠似的白沫；\n小珠笑一声变成大珠，\n又被偷酒的花蚊咬破。\n\n那么一沟绝望的死水，\n也就夸得上几分鲜明。\n如果青蛙耐不住寂寞，\n又算死水叫出了歌声。\n\n这是一沟绝望的死水，\n这里断不是美的所在，\n不如让给丑恶来开垦，\n看它造出个什么世界。',
       1926, '自由诗',
       '以"一沟绝望的死水"象征沉滞的现实, 是"三美"主张的集中体现, 反讽辛辣而形式整饬。',
       poet_id
FROM poet WHERE name = '闻一多'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '死水');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '教我如何不想她',
       '天上飘着些微云，\n地上吹着些微风。\n啊！微风吹动了我头发，\n教我如何不想她？\n\n月光恋爱着海洋，\n海洋恋爱着月光。\n啊！这般蜜也似的银夜，\n教我如何不想她？\n\n水面落花慢慢流，\n水底鱼儿慢慢游。\n啊！燕子你说些什么话？\n教我如何不想她？\n\n枯树在冷风里摇。\n野火在暮色中烧。\n啊！西天还有些儿残霞，\n教我如何不想她？',
       1920, '自由诗',
       '首创"她"字入诗, 微云、微风的意象层层递进, 思念缠绵而不腻。',
       poet_id
FROM poet WHERE name = '刘半农'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '教我如何不想她');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '成功的花',
       '成功的花，\n人们只惊羡她现时的明艳！\n然而当初她的芽儿，\n浸透了奋斗的泪泉，\n洒遍了牺牲的血雨。',
       1923, '自由诗',
       '以花与芽的对照点明"明艳"背后的奋斗与牺牲, 小诗体隽永。',
       poet_id
FROM poet WHERE name = '冰心'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '成功的花');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '你是人间的四月天',
       '我说你是人间的四月天；\n笑响点亮了四面风；\n轻灵在春的光艳中交舞着变。\n\n你是四月早天里的云烟，\n黄昏吹着风的软，\n星子在无意中闪，细雨点洒在花前。\n\n那轻，那娉婷你是，\n鲜妍百花的冠冕你戴着，\n你是天真，庄严，你是夜夜的月圆。\n\n雪化后那片鹅黄，你像；\n新鲜初放芽的绿，你是；\n柔嫩喜悦，水光浮动着你梦期待中白莲。\n\n你是一树一树的花开，\n是燕在梁间呢喃，——你是爱，是暖，\n是希望，你是人间的四月天！',
       1934, '自由诗',
       '以四月天喻爱与希望, 意象明丽、节奏轻盈, 是新诗中少有的明朗之作。',
       poet_id
FROM poet WHERE name = '林徽因'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '你是人间的四月天');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '断章',
       '你站在桥上看风景，\n看风景的人在楼上看你。\n明月装饰了你的窗子，\n你装饰了别人的梦。',
       1935, '自由诗',
       '四行之间主客互换, "装饰"二字道尽相对性与人间关联, 言有尽而意无穷。',
       poet_id
FROM poet WHERE name = '卞之琳'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '断章');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '天上的街市',
       '远远的街灯明了，\n好像闪着无数的明星。\n天上的明星现了，\n好像点着无数的街灯。\n\n我想那缥缈的空中，\n定然有美丽的街市。\n街市上陈列的一些物品，\n定然是世上没有的珍奇。\n\n你看，那浅浅的天河，\n定然是不甚宽广。\n那隔着河的牛郎织女，\n定能够骑着牛儿来往。\n\n我想他们此刻，\n定然在天街闲游。\n不信，请看那朵流星，\n是他们提着灯笼在走。',
       1921, '自由诗',
       '由街灯到明星的联想自然递进, 为理想世界张目, 想象大胆而温暖。',
       poet_id
FROM poet WHERE name = '郭沫若'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '天上的街市');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我爱这土地',
       '假如我是一只鸟，\n我也应该用嘶哑的喉咙歌唱：\n这被暴风雨所打击着的土地，\n这永远汹涌着我们的悲愤的河流，\n这无止息地吹刮着的激怒的风，\n和那来自林间的无比温柔的黎明……\n——然后我死了，\n连羽毛也腐烂在土地里面。\n为什么我的眼里常含泪水？\n因为我对这土地爱得深沉……',
       1938, '自由诗',
       '以鸟自喻, 嘶哑的喉咙与深沉的眼泪, 把家国之情推向极致。',
       poet_id
FROM poet WHERE name = '艾青'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我爱这土地');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '一代人',
       '黑夜给了我黑色的眼睛，\n我却用它寻找光明。',
       1979, '自由诗',
       '两行十字浓缩一代人的觉醒与求索, 是朦胧诗中最具宣言气质的短章。',
       poet_id
FROM poet WHERE name = '顾城'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '一代人');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '乡愁',
       '小时候，\n乡愁是一枚小小的邮票，\n我在这头，\n母亲在那头。\n\n长大后，\n乡愁是一张窄窄的船票，\n我在这头，\n新娘在那头。\n\n后来啊，\n乡愁是一方矮矮的坟墓，\n我在外头，\n母亲在里头。\n\n而现在，\n乡愁是一湾浅浅的海峡，\n我在这头，\n大陆在那头。',
       1972, '自由诗',
       '以邮票、船票、坟墓、海峡四个意象串起人生与家国, 浅语深情。',
       poet_id
FROM poet WHERE name = '余光中'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '乡愁');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '错误',
       '我打江南走过\n那等在季节里的容颜如莲花的开落\n\n东风不来，三月的柳絮不飞\n你的心如小小寂寞的城\n恰若青石的街道向晚\n跫音不响，三月的春帷不揭\n你的心是小小的窗扉紧掩\n\n我达达的马蹄是美丽的错误\n我不是归人，是个过客……',
       1954, '自由诗',
       '江南、莲花、马蹄层层铺垫, "美丽的错误"成为现代汉诗的经典修辞。',
       poet_id
FROM poet WHERE name = '郑愁予'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '错误');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '一棵开花的树',
       '如何让你遇见我，\n在我最美丽的时刻。\n为这，\n我已在佛前求了五百年，\n求佛让我们结一段尘缘。\n\n佛于是把我化作一棵树，\n长在你必经的路旁。\n\n阳光下，\n慎重地开满了花，\n朵朵都是我前世的盼望。\n\n当你走近，\n请你细听，\n那颤抖的叶，\n是我等待的热情。\n\n而当你终于无视地走过，\n在你身后落了一地的，\n朋友啊，\n那不是花瓣，\n是我凋零的心。',
       1980, '自由诗',
       '以求佛五百年写尽等待的虔诚, 凋零的花瓣是深情最安静的结局。',
       poet_id
FROM poet WHERE name = '席慕蓉'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '一棵开花的树');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '热爱生命',
       '我不去想是否能够成功\n既然选择了远方\n便只顾风雨兼程\n\n我不去想能否赢得爱情\n既然钟情于玫瑰\n就勇敢地吐露真诚\n\n我不去想身后会不会袭来寒风冷雨\n既然目标是地平线\n留给世界的只能是背影\n\n我不去想未来是平坦还是泥泞\n只要热爱生命\n一切，都在意料之中',
       NULL, '自由诗',
       '排比句式层层推进, "既然选择了远方, 便只顾风雨兼程"影响了一代青年。',
       poet_id
FROM poet WHERE name = '汪国真'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '热爱生命');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '相信未来',
       '当蜘蛛网无情地查封了我的炉台，\n当灰烬的余烟叹息着贫困的悲哀，\n我依然固执地铺平失望的灰烬，\n用美丽的雪花写下：相信未来。\n\n当我的紫葡萄化为深秋的露水，\n当我的鲜花依偎在别人的情怀，\n我依然固执地用凝霜的枯藤，\n在凄凉的大地上写下：相信未来。\n\n我要用手指那涌向天边的排浪，\n我要用手掌那托起太阳的大海，\n摇曳着曙光那支温暖漂亮的笔杆，\n用孩子的笔体写下：相信未来。\n\n我之所以坚定地相信未来，\n是我相信未来人们的眼睛——\n她有拨开历史风尘的睫毛，\n她有看透岁月篇章的瞳孔。\n\n不管人们对于我们腐烂的皮肉，\n那些迷途的惆怅，失败的苦痛，\n是寄予感动的热泪，深切的同情，\n还是给以轻蔑的微笑，辛辣的嘲讽。\n\n我坚信人们对于我们的脊骨，\n那无数次地探索、迷途、失败和成功，\n一定会给予热情、客观、公正的评定，\n是的，我焦急地等待着他们的评定。\n\n朋友，坚定地相信未来吧，\n相信不屈不挠的努力，\n相信战胜死亡的年轻，\n相信未来，热爱生命。',
       1968, '自由诗',
       '苦难意象与固执的信念对撞, 开朦胧诗之先声, 激励无数困境中的人。',
       poet_id
FROM poet WHERE name = '食指'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '相信未来');

-- ---------- 新增诗歌的流派归属(INSERT IGNORE: 复合主键防重) ----------
INSERT IGNORE INTO poem_genre (poem_id, genre_id)
SELECT p.poem_id, g.genre_id
FROM poem p
JOIN genre g
WHERE (p.title, g.genre_name) IN
      (('死水', '新月派'),
       ('断章', '现代派'),
       ('我爱这土地', '七月派'),
       ('一代人', '朦胧诗派'));

-- ---------- 新增诗集: 中国新诗百年精选 ----------
INSERT INTO poetry_collection (collection_name, publication_year, publisher, description)
SELECT '中国新诗百年精选', 2017, '课程演示用', '为课程演示汇编的近现代名篇节选集, 覆盖多个流派与年代。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '中国新诗百年精选');

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '我爱这土地' AS ptitle, 1 AS seq
      UNION SELECT '断章', 2
      UNION SELECT '一代人', 3
      UNION SELECT '相信未来', 4
      UNION SELECT '乡愁', 5
      UNION SELECT '你是人间的四月天', 6) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '中国新诗百年精选';


-- =============================================================
-- 以下为现代诗歌扩充数据（来源与核验见 data_expansion/README.md、sources.md）
-- =============================================================

-- ---------- 新增流派（12 个：中国现当代 5 + 外国近现代 7） ----------
INSERT INTO genre (genre_name, description)
SELECT '湖畔诗派', '1922年成立于杭州的现代诗派，汪静之、冯雪峰、潘漠华、应修人等以爱情诗与自然诗著称。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '湖畔诗派');

INSERT INTO genre (genre_name, description)
SELECT '象征诗派', '中国20世纪20年代兴起的现代诗派，以李金发为代表，受法国象征主义影响，善用暗示、通感与奇异意象。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '象征诗派');

INSERT INTO genre (genre_name, description)
SELECT '九叶诗派', '20世纪40年代后期形成的现代诗派，因《九叶集》得名，穆旦、辛笛、陈敬容等九人追求现实与艺术、感性与理性的平衡。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '九叶诗派');

INSERT INTO genre (genre_name, description)
SELECT '白洋淀诗群', '20世纪60年代末至70年代活跃于河北白洋淀的诗歌群体，芒克、多多、根子等为代表，是朦胧诗的先声。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '白洋淀诗群');

INSERT INTO genre (genre_name, description)
SELECT '他们诗群', '1985年韩东、于坚等在南京创办《他们》诗刊形成的诗群，主张口语化写作，是“第三代”诗歌的重要代表。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '他们诗群');

INSERT INTO genre (genre_name, description)
SELECT '浪漫主义', '18世纪末至19世纪初的文学思潮，强调情感、想象与自然，代表诗人有华兹华斯、拜伦、雪莱、济慈、普希金等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '浪漫主义');

INSERT INTO genre (genre_name, description)
SELECT '象征主义', '19世纪中叶兴起于法国的文学流派，注重暗示、通感与音乐性，代表诗人有波德莱尔、魏尔伦、兰波、马拉美、里尔克、叶芝等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '象征主义');

INSERT INTO genre (genre_name, description)
SELECT '意象主义', '20世纪初兴起于英美诗坛的诗歌流派，以庞德为代表，主张用准确鲜明的意象代替抽象抒情。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '意象主义');

INSERT INTO genre (genre_name, description)
SELECT '未来主义', '20世纪初发端于意大利、盛行于俄国的文艺运动，颂扬速度、机械与力量，代表诗人有马雅可夫斯基等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '未来主义');

INSERT INTO genre (genre_name, description)
SELECT '阿克梅派', '1912年成立于俄国的诗歌流派，以古米廖夫、阿赫玛托娃、曼德尔施塔姆为代表，反对象征主义的朦胧，主张形式的清晰与具体。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '阿克梅派');

INSERT INTO genre (genre_name, description)
SELECT '超现实主义', '20世纪20年代兴起于法国的文艺运动，主张突破理性与成规，探索潜意识与梦境，先驱有阿波利奈尔等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '超现实主义');

INSERT INTO genre (genre_name, description)
SELECT '现代主义', '20世纪上半叶欧美文学的重要思潮，诗坛以叶芝、艾略特、庞德、里尔克等为代表，强调形式创新与内心真实。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM genre WHERE genre_name = '现代主义');

-- ---------- 新增诗人（70 位：中国现当代 29 + 外国 41） ----------
INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '胡适', NULL, '男', 1891, 1962, '中国', '现代学者、诗人，新文化运动倡导者，出版中国第一部白话诗集《尝试集》，代表作《蝴蝶》《梦与诗》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '胡适');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '刘大白', NULL, '男', 1880, 1932, '中国', '现代诗人，新诗早期代表，代表作《秋晚的江上》《卖布谣》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '刘大白');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '鲁迅', '周树人', '男', 1881, 1936, '中国', '现代文学家、思想家，新文化运动旗手，代表作《狂人日记》《阿Q正传》，旧体诗《自嘲》《无题》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '鲁迅');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '朱自清', NULL, '男', 1898, 1948, '中国', '现代散文家、诗人、学者，代表作《背影》《荷塘月色》、诗集《踪迹》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '朱自清');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '王统照', NULL, '男', 1897, 1957, '中国', '现代作家、诗人，文学研究会发起人之一，代表作《童心》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '王统照');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '康白情', NULL, '男', 1896, 1959, '中国', '现代诗人，新潮社成员，代表作《草儿在前》《草儿》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '康白情');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '朱湘', NULL, '男', 1904, 1933, '中国', '现代诗人，新月派成员，代表作《葬我》《采莲曲》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '朱湘');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '穆木天', NULL, '男', 1900, 1971, '中国', '现代诗人，中国早期象征派代表，代表作《旅心》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '穆木天');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '冯至', '冯承植', '男', 1905, 1993, '中国', '现代诗人、学者、翻译家，代表作《十四行集》《昨日之歌》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '冯至');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '李金发', NULL, '男', 1900, 1976, '中国', '现代诗人，中国早期象征派代表，代表作《弃妇》《微雨》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '李金发');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '何其芳', NULL, '男', 1912, 1977, '中国', '现代诗人、文学评论家，代表作《预言》《夜歌》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '何其芳');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '臧克家', NULL, '男', 1905, 2004, '中国', '现代诗人，代表作《老马》《有的人》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '臧克家');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '穆旦', '查良铮', '男', 1918, 1977, '中国', '现代诗人、翻译家，九叶诗派代表，代表作《赞美》《诗八首》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '穆旦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '昌耀', '王昌耀', '男', 1936, 2000, '中国', '当代诗人，代表作《慈航》《划呀，划呀，父亲们！》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '昌耀');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '多多', '栗世征', '男', 1951, NULL, '中国', '当代诗人，白洋淀诗群代表，朦胧诗先驱之一。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '多多');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '芒克', '姜世伟', '男', 1950, NULL, '中国', '当代诗人，白洋淀诗群代表，代表作《阳光中的向日葵》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '芒克');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '杨炼', NULL, '男', 1955, NULL, '中国', '当代诗人，朦胧诗代表诗人之一，代表作《诺日朗》《大海停止之处》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '杨炼');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '于坚', NULL, '男', 1954, NULL, '中国', '当代诗人，“第三代”诗歌代表，代表作《尚义街六号》《对一只乌鸦的命名》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '于坚');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '韩东', NULL, '男', 1961, NULL, '中国', '当代诗人、作家，“第三代”诗歌代表，代表作《有关大雁塔》《你见过大海》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '韩东');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '翟永明', NULL, '女', 1955, NULL, '中国', '当代女诗人，代表作《女人》《静安庄》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '翟永明');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '西川', '刘军', '男', 1963, NULL, '中国', '当代诗人，代表作《在哈尔盖仰望星空》《虚构的家谱》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '西川');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '欧阳江河', NULL, '男', 1956, NULL, '中国', '当代诗人、诗评家，代表作《玻璃工厂》《傍晚穿过广场》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '欧阳江河');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '张枣', NULL, '男', 1962, 2010, '中国', '当代诗人，代表作《镜中》《何人斯》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '张枣');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '洛夫', '莫洛夫', '男', 1928, 2018, '中国', '台湾现代诗人，创世纪诗社代表，代表作《石室之死亡》《边界望乡》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '洛夫');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '痖弦', '王庆麟', '男', 1932, 2024, '中国', '台湾现代诗人，创世纪诗社代表，代表作《如歌的行板》《深渊》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '痖弦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '纪弦', '路逾', '男', 1913, 2013, '中国', '台湾现代诗人，现代派诗社发起人，代表作《你的名字》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '纪弦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '周梦蝶', '周起述', '男', 1921, 2014, '中国', '台湾现代诗人，代表作《还魂草》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '周梦蝶');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '余秀华', NULL, '女', 1976, NULL, '中国', '当代女诗人，代表作《摇摇晃晃的人间》《我爱你》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '余秀华');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '王小妮', NULL, '女', 1955, NULL, '中国', '当代女诗人，代表作《重新做一个诗人》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '王小妮');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '华兹华斯', NULL, '男', 1770, 1850, '英国', '英国浪漫主义诗人，“湖畔派”代表，代表作《抒情歌谣集》《咏水仙》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '华兹华斯');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '柯勒律治', NULL, '男', 1772, 1834, '英国', '英国浪漫主义诗人、评论家，“湖畔派”代表，代表作《古舟子咏》《忽必烈汗》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '柯勒律治');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '拜伦', NULL, '男', 1788, 1824, '英国', '英国浪漫主义诗人，代表作《唐璜》《恰尔德·哈罗德游记》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '拜伦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '雪莱', NULL, '男', 1792, 1822, '英国', '英国浪漫主义诗人，代表作《西风颂》《致云雀》《解放了的普罗米修斯》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '雪莱');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '济慈', NULL, '男', 1795, 1821, '英国', '英国浪漫主义诗人，代表作《夜莺颂》《秋颂》《希腊古瓮颂》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '济慈');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '丁尼生', NULL, '男', 1809, 1892, '英国', '英国维多利亚时代诗人，桂冠诗人，代表作《尤利西斯》《悼念集》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '丁尼生');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '叶芝', NULL, '男', 1865, 1939, '爱尔兰', '爱尔兰诗人、剧作家，1923年诺贝尔文学奖得主，代表作《当你老了》《茵尼斯弗利岛》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '叶芝');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '惠特曼', NULL, '男', 1819, 1892, '美国', '美国诗人，代表作《草叶集》《啊，船长，我的船长！》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '惠特曼');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '狄金森', NULL, '女', 1830, 1886, '美国', '美国女诗人，代表作《因为我不能停步等候死神》《我是无名之辈》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '狄金森');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '爱伦·坡', NULL, '男', 1809, 1849, '美国', '美国诗人、小说家、评论家，代表作《乌鸦》《安娜贝尔·李》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '爱伦·坡');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '弗罗斯特', NULL, '男', 1874, 1963, '美国', '美国诗人，四次获普利策奖，代表作《未选择的路》《雪夜林畔小驻》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '弗罗斯特');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '庞德', NULL, '男', 1885, 1972, '美国', '美国诗人、批评家，意象主义诗歌代表，代表作《在地铁车站》《诗章》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '庞德');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '艾略特', NULL, '男', 1888, 1965, '英国', '美裔英籍诗人、批评家，1948年诺贝尔文学奖得主，代表作《荒原》《四个四重奏》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '艾略特');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '波德莱尔', NULL, '男', 1821, 1867, '法国', '法国诗人，象征主义先驱，代表作《恶之花》《巴黎的忧郁》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '波德莱尔');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '兰波', NULL, '男', 1854, 1891, '法国', '法国象征主义诗人，代表作《醉舟》《元音》《地狱一季》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '兰波');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '魏尔伦', NULL, '男', 1844, 1896, '法国', '法国象征主义诗人，代表作《秋歌》《诗艺》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '魏尔伦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '马拉美', NULL, '男', 1842, 1898, '法国', '法国象征主义诗人，代表作《牧神的午后》《骰子一掷》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '马拉美');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '阿波利奈尔', NULL, '男', 1880, 1918, '法国', '法国诗人，超现实主义先驱，代表作《米拉波桥》《醇酒集》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '阿波利奈尔');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '海涅', NULL, '男', 1797, 1856, '德国', '德国诗人，代表作《抒情插曲》《德国，一个冬天的童话》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '海涅');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '里尔克', NULL, '男', 1875, 1926, '奥地利', '奥地利诗人，代表作《豹》《杜伊诺哀歌》《致俄耳甫斯的十四行诗》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '里尔克');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '普希金', NULL, '男', 1799, 1837, '俄罗斯', '俄国诗人、作家，现代俄国文学奠基人，代表作《叶甫盖尼·奥涅金》《假如生活欺骗了你》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '普希金');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '莱蒙托夫', NULL, '男', 1814, 1841, '俄罗斯', '俄国诗人、作家，代表作《帆》《当代英雄》《诗人之死》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '莱蒙托夫');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '丘特切夫', NULL, '男', 1803, 1873, '俄罗斯', '俄国诗人，哲理抒情诗代表，代表作《沉默吧！》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '丘特切夫');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '叶赛宁', NULL, '男', 1895, 1925, '俄罗斯', '俄国诗人，意象派代表，代表作《白桦》《致一位女子》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '叶赛宁');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '马雅可夫斯基', NULL, '男', 1893, 1930, '苏联', '苏联诗人，未来主义代表，代表作《列宁》《好！》《穿裤子的云》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '马雅可夫斯基');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '阿赫玛托娃', NULL, '女', 1889, 1966, '苏联', '苏联女诗人，阿克梅派代表，代表作《安魂曲》《没有主人公的叙事诗》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '阿赫玛托娃');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '茨维塔耶娃', NULL, '女', 1892, 1941, '俄罗斯', '俄国女诗人，代表作《致一百年以后的你》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '茨维塔耶娃');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '曼德尔施塔姆', NULL, '男', 1891, 1938, '苏联', '苏联诗人，阿克梅派代表，代表作《石头》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '曼德尔施塔姆');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '帕斯捷尔纳克', NULL, '男', 1890, 1960, '苏联', '苏联诗人、作家，1958年诺贝尔文学奖得主，代表作《日瓦戈医生》《我的姐妹——生活》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '帕斯捷尔纳克');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '卡瓦菲斯', NULL, '男', 1863, 1933, '希腊', '希腊诗人，代表作《伊萨卡岛》《等待野蛮人》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '卡瓦菲斯');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '洛尔迦', NULL, '男', 1898, 1936, '西班牙', '西班牙诗人、剧作家，“二七一代”代表，代表作《吉卜赛谣曲》《深歌》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '洛尔迦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '聂鲁达', NULL, '男', 1904, 1973, '智利', '智利诗人，1971年诺贝尔文学奖得主，代表作《二十首情诗和一首绝望的歌》《漫歌》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '聂鲁达');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '博尔赫斯', NULL, '男', 1899, 1986, '阿根廷', '阿根廷诗人、小说家，代表作《小径分岔的花园》《老虎的金黄》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '博尔赫斯');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '帕斯', NULL, '男', 1914, 1998, '墨西哥', '墨西哥诗人、作家，1990年诺贝尔文学奖得主，代表作《太阳石》《孤独的迷宫》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '帕斯');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '泰戈尔', NULL, '男', 1861, 1941, '印度', '印度诗人、作家，1913年诺贝尔文学奖得主，代表作《吉檀迦利》《飞鸟集》《新月集》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '泰戈尔');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '纪伯伦', NULL, '男', 1883, 1931, '黎巴嫩', '黎巴嫩诗人、作家，阿拉伯现代文学代表，代表作《先知》《沙与沫》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '纪伯伦');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '石川啄木', NULL, '男', 1886, 1912, '日本', '日本明治时代诗人、歌人，代表作《一握砂》《悲哀的玩具》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '石川啄木');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '宫泽贤治', NULL, '男', 1896, 1933, '日本', '日本诗人、童话作家，代表作《不畏风雨》《春天与阿修罗》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '宫泽贤治');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '金子美铃', NULL, '女', 1903, 1930, '日本', '日本童谣诗人，代表作《金子美铃童谣集》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '金子美铃');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '勃朗宁', NULL, '男', 1812, 1889, '英国', '英国维多利亚时代诗人、剧作家，代表作《我的前公爵夫人》《指环与书》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '勃朗宁');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography)
SELECT '阿诺德', NULL, '男', 1822, 1888, '英国', '英国诗人、文学批评家，代表作《多佛海滩》《文化与无政府状态》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poet WHERE name = '阿诺德');

-- ---------- 新增诗集（22 部：中国现当代 14 + 外国 8） ----------
INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '尝试集', 1920, '上海亚东图书馆', NULL, '胡适的白话诗集，1920年出版，是中国现代文学史上第一部新诗集。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '尝试集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '女神', 1921, '上海泰东图书局', NULL, '郭沫若的首部诗集，1921年出版，收诗五十余首，是中国新诗早期浪漫主义的代表作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '女神');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '繁星', 1923, NULL, NULL, '冰心的小诗集，1923年出版，以短小清丽的哲理小诗著称。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '繁星');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '春水', 1923, NULL, NULL, '冰心的小诗集，1923年出版，与《繁星》同为“小诗体”的代表。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '春水');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '红烛', 1923, NULL, NULL, '闻一多的第一部诗集，1923年出版，序诗《红烛》咏叹燃烧自己、创造光明的献身精神。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '红烛');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '志摩的诗', 1925, NULL, NULL, '徐志摩的代表性诗集，1925年出版，收入《沙扬娜拉》《雪花的快乐》等名篇。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '志摩的诗');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '死水', 1928, NULL, NULL, '闻一多的代表性诗集，1928年出版，以《死水》《一句话》等诗体现“三美”主张。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '死水');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '猛虎集', 1931, NULL, NULL, '徐志摩后期诗集，1931年出版，收入《我不知道风是在哪一个方向吹》《再别康桥》等。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '猛虎集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '望舒草', 1933, NULL, NULL, '戴望舒的代表性诗集，1933年出版，收《雨巷》等现代派诗作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '望舒草');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '鱼目集', 1935, NULL, NULL, '卞之琳的诗集，1935年出版，收《断章》等智性凝练的现代派诗作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '鱼目集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '十四行集', 1942, NULL, NULL, '冯至的十四行诗集，1942年出版，被公认为中国现代十四行诗的高峰。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '十四行集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '九叶集', 1981, NULL, NULL, '1981年出版的九位现代诗人合集，收穆旦、辛笛、陈敬容等九人诗作，九叶诗派因此得名。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '九叶集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '七里香', 1981, NULL, NULL, '席慕蓉的第一部诗集，1981年出版，以清丽深情的抒情诗风靡一时。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '七里香');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '双桅船', 1982, NULL, NULL, '舒婷的诗集，1982年出版，收《致橡树》等朦胧诗代表作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '双桅船');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '恶之花', 1857, 'Poulet-Malassis et de Broise', NULL, '波德莱尔的诗集，1857年初版、1861年增订，被视为象征主义与现代主义诗歌的开端。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '恶之花');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '土星诗集', 1866, 'Alphonse Lemerre', NULL, '魏尔伦的第一部诗集，1866年在巴黎出版，收《秋歌》等象征主义早期诗作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '土星诗集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '新诗集', 1907, 'Insel-Verlag', NULL, '里尔克的诗集，1907年在莱比锡出版，收《豹》等“物诗”代表作品。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '新诗集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '吉檀迦利', 1912, NULL, NULL, '泰戈尔的诗集，1912年英文版出版，1913年泰戈尔凭此获诺贝尔文学奖。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '吉檀迦利');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '草叶集', 1855, NULL, NULL, '惠特曼的诗集，1855年初版并在此后多次增订，是美国自由体诗歌的奠基之作。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '草叶集');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '山间', 1916, 'Henry Holt and Company', NULL, '弗罗斯特的诗集，1916年出版，收《未选择的路》等名篇。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '山间');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '新罕布什尔', 1923, 'Henry Holt and Company', NULL, '弗罗斯特的诗集，1923年出版，收《雪夜林畔小驻》等，获1924年普利策奖。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '新罕布什尔');

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description)
SELECT '普鲁弗洛克及其他观察', 1917, 'The Egoist Ltd.', NULL, '艾略特的第一部诗集，1917年出版，收《J·阿尔弗瑞德·普鲁弗洛克的情歌》。'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM poetry_collection WHERE collection_name = '普鲁弗洛克及其他观察');

-- ---------- 新增诗歌（44 首：中国公版现代诗 6 首 + 外国公版诗 38 首） ----------
INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '沙扬娜拉',
       '最是那一低头的温柔，\n像一朵水莲花不胜凉风的娇羞，\n道一声珍重，道一声珍重，\n那一声珍重里有蜜甜的忧愁——\n沙扬娜拉！',
       1924, '自由诗',
       '以水莲花不胜凉风的娇羞比喻道別，轻盈含蓄，情韵悠长。',
       poet_id
FROM poet WHERE name = '徐志摩'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '沙扬娜拉');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '雪花的快乐',
       '假如我是一朵雪花，\n翩翩的在半空里潇洒，\n我一定认清我的方向——\n飞扬，飞扬，飞扬——\n这地面上有我的方向。\n\n不去那冷寞的幽谷，\n不去那凄清的山麓，\n也不上荒街去惆怅——\n飞扬，飞扬，飞扬——\n你看，我有我的方向！\n\n在半空里娟娟地飞舞，\n认明了那清幽的住处，\n等着她来花园里探望——\n飞扬，飞扬，飞扬——\n啊，她身上有朱砂梅的清香！\n\n那时我凭借我的身轻，\n盈盈地，沾住了她的衣襟，\n贴近她柔波似的心胸——\n消溶，消溶，消溶——\n溶入了她柔波似的心胸！',
       1924, '自由诗',
       '以雪花飞飏的意象写执着追寻，音节流转，富于音乐美。',
       poet_id
FROM poet WHERE name = '徐志摩'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '雪花的快乐');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我不知道风是在哪一个方向吹',
       '我不知道风\n是在那一个方向吹──\n我是在梦中，\n在梦的轻波里依洄。\n\n我不知道风\n是在那一个方向吹──\n我是在梦中，\n她的温存，我的迷醉。\n\n我不知道风\n是在那一个方向吹──\n我是在梦中，\n甜美是梦里的光辉。\n\n我不知道风\n是在那一个方向吹──\n我是在梦中，\n她的负心，我的伤悲。\n\n我不知道风\n是在那一个方向吹──\n我是在梦中，\n在梦的悲哀里心碎！\n\n我不知道风\n是在那一个方向吹──\n我是在梦中，\n黯淡是梦里的光辉。',
       1928, '自由诗',
       '以反复的“在梦的轻波里依洄”写梦境的迷离与失落，音节回环，富于音乐性。',
       poet_id
FROM poet WHERE name = '徐志摩'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我不知道风是在哪一个方向吹');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '一句话',
       '有一句话说出就是祸，\n有一句话能点得著火。\n别看五千年没有说破，\n你猜得透火山的缄默？\n说不定是突然著了魔，\n突然青天里一个霹雳\n爆一声：\n“咱们的中国！”\n\n这话教我今天怎么说？\n你不信铁树开花也可，\n那么有一句话你听著：\n等火山忍不住了缄默，\n不要发抖，伸舌头，顿脚，\n等到青天里一个霹雳\n爆一声：\n“咱们的中国！”',
       1925, '自由诗',
       '以反复与呼告蓄势，最后爆出“咱们的中国”，情感炽烈，节奏铿锵。',
       poet_id
FROM poet WHERE name = '闻一多'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '一句话');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我用残损的手掌',
       '我用残损的手掌\n摸索这广大的土地：\n这一角已变成灰烬，\n那一角祇是血和泥；\n这一片湖该是我的家乡，\n（春天，堤上繁花如锦障，\n嫩柳枝折断有奇异的芬芳）\n我触到荇藻和水的微凉；\n这长白山的雪峰冷到彻骨，\n这黄河的水夹泥沙在指间滑出；\n江南的水田，你当年新生的禾草\n是那么细，那么软……现在祇有蓬蒿；\n岭南的荔枝花寂寞地憔悴，\n尽那边，我蘸着南海没有渔船的苦水……\n无形的手掌掠过无限的江山，\n手指沾了血和灰，手掌黏了阴暗，\n祇有那辽远的一角依然完整，\n温暖，明朗，坚固而蓬勃生春。\n在那上面，我用残损的手掌轻抚，\n像恋人的柔发，婴孩手中乳。\n我把全部的力量运在手掌\n贴在上面，寄与爱和一切希望，\n因为祇有那里是太阳，是春，\n将驱逐阴暗，带来苏生，\n因为祇有那里我们不像牲口一样活，\n蝼蚁一样死……那里，永恒的中国！',
       1942, '自由诗',
       '以残损的手掌抚摸祖国地图，悲愤与热爱交织，是抗战时期的代表作。',
       poet_id
FROM poet WHERE name = '戴望舒'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我用残损的手掌');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '自嘲',
       '运交华盖欲何求，未敢翻身已碰头。\n破帽遮颜过闹市，漏船载酒泛中流。\n横眉冷对千夫指，俯首甘为孺子牛。\n躲进小楼成一统，管他冬夏与春秋。',
       1932, '七言律诗',
       '以幽默自嘲的笔调写处境与志节，“横眉冷对千夫指”成为其精神写照。',
       poet_id
FROM poet WHERE name = '鲁迅'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '自嘲');

-- 外国公版诗 38 首（正文保留原文语言；标题为中文通行译名）
INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '奥兹曼迪亚斯',
       'I met a traveller from an antique land\nWho said: Two vast and trunkless legs of stone\nStand in the desert... Near them, on the sand,\nHalf sunk, a shattered visage lies, whose frown,\nAnd wrinkled lip, and sneer of cold command,\nTell that its sculptor well those passions read\nWhich yet survive, stamped on these lifeless things,\nThe hand that mocked them, and the heart that fed:\nAnd on the pedestal these words appear:\n''My name is Ozymandias, king of kings:\nLook on my works, ye Mighty, and despair!''\nNothing beside remains. Round the decay\nOf that colossal wreck, boundless and bare\nThe lone and level sands stretch far away.',
       1818, '十四行诗',
       '借荒漠中残破雕像与铭文，讽刺权力与功业的虚妄，是英语十四行诗名篇。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '奥兹曼迪亚斯');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '西风颂',
       'O wild West Wind, thou breath of Autumn''s being,\nThou, from whose unseen presence the leaves dead\nAre driven, like ghosts from an enchanter fleeing,\n\nYellow, and black, and pale, and hectic red,\nPestilence-stricken multitudes: O thou,\nWho chariotest to their dark wintry bed\n\nThe winged seeds, where they lie cold and low,\nEach like a corpse within its grave, until\nThine azure sister of the Spring shall blow\n\nHer clarion o''er the dreaming earth, and fill\n(Driving sweet buds like flocks to feed in air)\nWith living hues and odours plain and hill:\n\nWild Spirit, which art moving everywhere;\nDestroyer and preserver; hear, oh, hear!\n\nThou on whose stream, mid the steep sky''s commotion,\nLoose clouds like earth''s decaying leaves are shed,\nShook from the tangled boughs of Heaven and Ocean,\n\nAngels of rain and lightning: there are spread\nOn the blue surface of thine aery surge,\nLike the bright hair uplifted from the head\n\nOf some fierce Maenad, even from the dim verge\nOf the horizon to the zenith''s height,\nThe locks of the approaching storm. Thou dirge\n\nOf the dying year, to which this closing night\nWill be the dome of a vast sepulchre,\nVaulted with all thy congregated might\n\nOf vapours, from whose solid atmosphere\nBlack rain, and fire, and hail will burst: oh, hear!\n\nThou who didst waken from his summer dreams\nThe blue Mediterranean, where he lay,\nLulled by the coil of his crystalline streams,\n\nBeside a pumice isle in Baiae''s bay,\nAnd saw in sleep old palaces and towers\nQuivering within the wave''s intenser day,\n\nAll overgrown with azure moss and flowers\nSo sweet, the sense faints picturing them! Thou\nFor whose path the Atlantic''s level powers\n\nCleave themselves into chasms, while far below\nThe sea-blooms and the oozy woods which wear\nThe sapless foliage of the ocean, know\n\nThy voice, and suddenly grow gray with fear,\nAnd tremble and despoil themselves: oh, hear!\n\nIf I were a dead leaf thou mightest bear;\nIf I were a swift cloud to fly with thee;\nA wave to pant beneath thy power, and share\n\nThe impulse of thy strength, only less free\nThan thou, O uncontrollable! If even\nI were as in my boyhood, and could be\n\nThe comrade of thy wanderings over Heaven,\nAs then, when to outstrip thy skiey speed\nScarce seemed a vision; I would ne''er have striven\n\nAs thus with thee in prayer in my sore need.\nOh, lift me as a wave, a leaf, a cloud!\nI fall upon the thorns of life! I bleed!\n\nA heavy weight of hours has chained and bowed\nOne too like thee: tameless, and swift, and proud.\n\nMake me thy lyre, even as the forest is:\nWhat if my leaves are falling like its own!\nThe tumult of thy mighty harmonies\n\nWill take from both a deep, autumnal tone,\nSweet though in sadness. Be thou, Spirit fierce,\nMy spirit! Be thou me, impetuous one!\n\nDrive my dead thoughts over the universe\nLike withered leaves to quicken a new birth!\nAnd, by the incantation of this verse,\n\nScatter, as from an unextinguished hearth\nAshes and sparks, my words among mankind!\nBe through my lips to unawakened earth\n\nThe trumpet of a prophecy! O, Wind,\nIf Winter comes, can Spring be far behind?',
       1819, '颂诗',
       '以西风摧枯拉朽又播撒新生的意象呼唤变革，末句“冬天来了，春天还会远吗”传诵千古。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '西风颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '爱的哲学',
       'The fountains mingle with the river\nAnd the rivers with the Ocean,\nThe winds of Heaven mix for ever\nWith a sweet emotion;\nNothing in the world is single;\nAll things by a law divine\nIn one spirit meet and mingle.\nWhy not I with thine?--\n\nSee the mountains kiss high Heaven\nAnd the waves clasp one another;\nNo sister-flower would be forgiven\nIf it disdained its brother;\nAnd the sunlight clasps the earth\nAnd the moonbeams kiss the sea:\nWhat is all this sweet work worth\nIf thou kiss not me?',
       1819, '抒情诗',
       '以山川日月相融的自然现象为喻，质问为何万物相合而人却相离，巧思而富于乐感。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '爱的哲学');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '夜莺颂',
       'My heart aches, and a drowsy numbness pains\nMy sense, as though of hemlock I had drunk,\nOr emptied some dull opiate to the drains\nOne minute past, and Lethe-wards had sunk:\n''Tis not through envy of thy happy lot,\nBut being too happy in thine happiness,--\nThat thou, light-winged Dryad of the trees,\nIn some melodious plot\nOf beechen green, and shadows numberless,\nSingest of summer in full-throated ease.\n\n\nO, for a draught of vintage! that hath been\nCool''d a long age in the deep-delved earth,\nTasting of Flora and the country green,\nDance, and Provencal song, and sunburnt mirth!\nO for a beaker full of the warm South,\nFull of the true, the blushful Hippocrene,\nWith beaded bubbles winking at the brim,\nAnd purple-stained mouth;\nThat I might drink, and leave the world unseen,\nAnd with thee fade away into the forest dim:\n\n\nFade far away, dissolve, and quite forget\nWhat thou among the leaves hast never known,\nThe weariness, the fever, and the fret\nHere, where men sit and hear each other groan;\nWhere palsy shakes a few, sad, last gray hairs,\nWhere youth grows pale, and spectre-thin, and dies;\nWhere but to think is to be full of sorrow\nAnd leaden-eyed despairs,\nWhere Beauty cannot keep her lustrous eyes,\nOr new Love pine at them beyond to-morrow.\n\n\nAway! away! for I will fly to thee,\nNot charioted by Bacchus and his pards,\nBut on the viewless wings of Poesy,\nThough the dull brain perplexes and retards:\nAlready with thee! tender is the night,\nAnd haply the Queen-Moon is on her throne,\nCluster''d around by all her starry Fays;\nBut here there is no light,\nSave what from heaven is with the breezes blown\nThrough verdurous glooms and winding mossy ways.\n\n\nI cannot see what flowers are at my feet,\nNor what soft incense hangs upon the boughs,\nBut, in embalmed darkness, guess each sweet\nWherewith the seasonable month endows\nThe grass, the thicket, and the fruit-tree wild;\nWhite hawthorn, and the pastoral eglantine;\nFast fading violets cover''d up in leaves;\nAnd mid-May''s eldest child,\nThe coming musk-rose, full of dewy wine,\nThe murmurous haunt of flies on summer eves.\n\n\nDarkling I listen; and, for many a time\nI have been half in love with easeful Death,\nCall''d him soft names in many a mused rhyme,\nTo take into the air my quiet breath;\nNow more than ever seems it rich to die,\nTo cease upon the midnight with no pain,\nWhile thou art pouring forth thy soul abroad\nIn such an ecstasy!\nStill wouldst thou sing, and I have ears in vain--\nTo thy high requiem become a sod.\n\n\nThou wast not born for death, immortal Bird!\nNo hungry generations tread thee down;\nThe voice I hear this passing night was heard\nIn ancient days by emperor and clown:\nPerhaps the self-same song that found a path\nThrough the sad heart of Ruth, when, sick for home,\nShe stood in tears amid the alien corn;\nThe same that oft-times hath\nCharm''d magic casements, opening on the foam\nOf perilous seas, in faery lands forlorn.\n\n\nForlorn! the very word is like a bell\nTo toll me back from thee to my sole self!\nAdieu! the fancy cannot cheat so well\nAs she is fam''d to do, deceiving elf.\nAdieu! adieu! thy plaintive anthem fades\nPast the near meadows, over the still stream,\nUp the hill-side; and now ''tis buried deep\nIn the next valley-glades:\nWas it a vision, or a waking dream?\nFled is that music:--Do I wake or sleep?',
       1819, '颂诗',
       '在夜莺的歌声中忘我，感叹人生痛苦与艺术永恒，是济慈颂诗的代表作。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '夜莺颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '秋颂',
       'Season of mists and mellow fruitfulness,\nClose bosom-friend of the maturing sun;\nConspiring with him how to load and bless\nWith fruit the vines that round the thatch-eves run;\nTo bend with apples the moss''d cottage-trees,\nAnd fill all fruit with ripeness to the core;\nTo swell the gourd, and plump the hazel shells\nWith a sweet kernel; to set budding more,\nAnd still more, later flowers for the bees,\nUntil they think warm days will never cease,\nFor Summer has o''er-brimm''d their clammy cells.\n\nII\nWho hath not seen thee oft amid thy store?\nSometimes whoever seeks abroad may find\nThee sitting careless on a granary floor,\nThy hair soft-lifted by the winnowing wind;\nOr on a half-reap''d furrow sound asleep,\nDrows''d with the fume of poppies, while thy hook\nSpares the next swath and all its twined flowers:\nAnd sometimes like a gleaner thou dost keep\nSteady thy laden head across a brook;\nOr by a cyder-press, with patient look,\nThou watchest the last oozings hours by hours.\n\nIII\nWhere are the songs of Spring? Ay, where are they?\nThink not of them, thou hast thy music too,--\nWhile barred clouds bloom the soft-dying day,\nAnd touch the stubble-plains with rosy hue;\nThen in a wailful choir the small gnats mourn\nAmong the river sallows, borne aloft\nOr sinking as the light wind lives or dies;\nAnd full-grown lambs loud bleat from hilly bourn;\nHedge-crickets sing; and now with treble soft\nThe red-breast whistles from a garden-croft;\nAnd gathering swallows twitter in the skies.',
       1819, '颂诗',
       '以成熟、丰盈与将逝三层写秋，意象醇美，被誉为济慈最完美的颂诗。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '秋颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '希腊古瓮颂',
       'Thou still unravish''d bride of quietness,\nThou foster-child of silence and slow time,\nSylvan historian, who canst thus express\nA flowery tale more sweetly than our rhyme:\nWhat leaf-fring''d legend haunts about thy shape\nOf deities or mortals, or of both,\nIn Tempe or the dales of Arcady?\nWhat men or gods are these? What maidens loth?\nWhat mad pursuit? What struggle to escape?\nWhat pipes and timbrels? What wild ecstasy?\n\nHeard melodies are sweet, but those unheard\nAre sweeter; therefore, ye soft pipes, play on;\nNot to the sensual ear, but, more endear''d,\nPipe to the spirit ditties of no tone:\nFair youth, beneath the trees, thou canst not leave\nThy song, nor ever can those trees be bare;\nBold Lover, never, never canst thou kiss,\nThough winning near the goal yet, do not grieve;\nShe cannot fade, though thou hast not thy bliss,\nFor ever wilt thou love, and she be fair!\n\nAh, happy, happy boughs! that cannot shed\nYour leaves, nor ever bid the Spring adieu;\nAnd, happy melodist, unwearied,\nFor ever piping songs for ever new;\nMore happy love! more happy, happy love!\nFor ever warm and still to be enjoy''d,\nFor ever panting, and for ever young;\nAll breathing human passion far above,\nThat leaves a heart high-sorrowful and cloy''d,\nA burning forehead, and a parching tongue.\n\nWho are these coming to the sacrifice?\nTo what green altar, O mysterious priest,\nLead''st thou that heifer lowing at the skies,\nAnd all her silken flanks with garlands drest?\nWhat little town by river or sea shore,\nOr mountain-built with peaceful citadel,\nIs emptied of this folk, this pious morn?\nAnd, little town, thy streets for evermore\nWill silent be; and not a soul to tell\nWhy thou art desolate, can e''er return.\n\nO Attic shape! Fair attitude! with brede\nOf marble men and maidens overwrought,\nWith forest branches and the trodden weed;\nThou, silent form, dost tease us out of thought\nAs doth eternity: Cold Pastoral!\nWhen old age shall this generation waste,\nThou shalt remain, in midst of other woe\nThan ours, a friend to man, to whom thou say''st,\n"Beauty is truth, truth beauty,--that is all\nYe know on earth, and all ye need to know."',
       1819, '颂诗',
       '凝视古瓮上的画面思考艺术与时间，末句“美即是真，真即是美”广为传诵。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '希腊古瓮颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '她走在美的光彩中',
       'She walks in Beauty, like the night\nOf cloudless climes and starry skies;\nAnd all that''s best of dark and bright\nMeet in her aspect and her eyes:\nThus mellowed to that tender light\nWhich Heaven to gaudy day denies.\n\nOne shade the more, one ray the less,\nHad half impaired the nameless grace\nWhich waves in every raven tress,\nOr softly lightens o''er her face;\nWhere thoughts serenely sweet express,\nHow pure, how dear their dwelling-place.\n\nAnd on that cheek, and o''er that brow,\nSo soft, so calm, yet eloquent,\nThe smiles that win, the tints that glow,\nBut tell of days in goodness spent,\nA mind at peace with all below,\nA heart whose love is innocent!',
       1814, '抒情诗',
       '写女子外在与内心的和谐之美，如星辰与晴空相映，清丽而庄重。',
       poet_id
FROM poet WHERE name = '拜伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '她走在美的光彩中');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '昔日依依别',
       'When we two parted\nIn silence and tears,\nHalf broken-hearted\nTo sever for years,\nPale grew thy cheek and cold,\nColder thy kiss;\nTruly that hour foretold\nSorrow to this.\n\nThe dew of the morning\nSunk chill on my brow--\nIt felt like the warning\nOf what I feel now.\nThy vows are all broken,\nAnd light is thy fame:\nI hear thy name spoken,\nAnd share in its shame.\n\nThey name thee before me,\nA knell to mine ear;\nA shudder comes o''er me--\nWhy wert thou so dear?\nThey know not I knew thee,\nWho knew thee too well:--\nLong, long shall I rue thee,\nToo deeply to tell.\n\nIn secret we met--\nIn silence I grieve.\nThat thy heart could forget,\nThy spirit deceive.\nIf I should meet thee\nAfter long years,\nHow should I greet thee?--\nWith silence and tears.',
       1816, '抒情诗',
       '写别后重逢的隐痛与怀念，语简而情伤，余味不尽。',
       poet_id
FROM poet WHERE name = '拜伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '昔日依依别');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我孤独地漫游，像一朵云',
       'I wandered lonely as a cloud\nThat floats on high o''er vales and hills,\nWhen all at once I saw a crowd,\nA host, of golden daffodils;\nBeside the lake, beneath the trees,\nFluttering and dancing in the breeze.\n\nContinuous as the stars that shine\nAnd twinkle on the milky way,\nThey stretched in never-ending line\nAlong the margin of a bay:\nTen thousand saw I at a glance,\nTossing their heads in sprightly dance.\n\nThe waves beside them danced, but they\nOut-did the sparkling leaves in glee;\nA poet could not be but gay,\nIn such a jocund company!\nI gazed—and gazed—but little thought\nWhat wealth the show to me had brought:\n\nFor oft, when on my couch I lie\nIn vacant or in pensive mood,\nThey flash upon that inward eye\nWhich is the bliss of solitude;\nAnd then my heart with pleasure fills,\nAnd dances with the daffodils.',
       1807, '抒情诗',
       '以水仙花海写孤独中的欢欣，强调自然对心灵的抚慰，是湖畔派代表作。',
       poet_id
FROM poet WHERE name = '华兹华斯'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我孤独地漫游，像一朵云');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '因为我不能停步等候死神',
       'Because I could not stop for Death,\nHe kindly stopped for me;\nThe carriage held but just ourselves\nAnd Immortality.\n\nWe slowly drove, he knew no haste,\nAnd I had put away\nMy labor, and my leisure too,\nFor his civility.\n\nWe passed the school where children played,\nTheir lessons scarcely done;\nWe passed the fields of gazing grain,\nWe passed the setting sun.\n\nWe paused before a house that seemed\nA swelling of the ground;\nThe roof was scarcely visible,\nThe cornice but a mound.\n\nSince then ''t is centuries; but each\nFeels shorter than the day\nI first surmised the horses'' heads\nWere toward eternity.',
       NULL, '抒情诗',
       '以死神驾车相迎的奇想写死亡与永恒，从容而神秘，是狄金森最著名的诗篇之一。',
       poet_id
FROM poet WHERE name = '狄金森'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '因为我不能停步等候死神');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '希望是长着羽毛的东西',
       'Hope is the thing with feathers\nThat perches in the soul,\nAnd sings the tune without the words,\nAnd never stops at all,\n\nAnd sweetest in the gale is heard;\nAnd sore must be the storm\nThat could abash the little bird\nThat kept so many warm.\n\nI ''ve heard it in the chillest land,\nAnd on the strangest sea;\nYet, never, in extremity,\nIt asked a crumb of me.',
       NULL, '抒情诗',
       '以小鸟比喻希望，风雨中仍歌唱不息，语言简练而温暖。',
       poet_id
FROM poet WHERE name = '狄金森'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '希望是长着羽毛的东西');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '安娜贝尔·李',
       'It was many and many a year ago,\nIn a kingdom by the sea,\nThat a maiden there lived whom you may know\nBy the name of ANNABEL LEE;\nAnd this maiden she lived with no other thought\nThan to love and be loved by me.\n\n_I_ was a child and _she_ was a child,\nIn this kingdom by the sea:\nBut we loved with a love that was more than love--\nI and my ANNABEL LEE;\nWith a love that the winged seraphs of heaven\nCoveted her and me.\n\nAnd this was the reason that, long ago,\nIn this kingdom by the sea,\nA wind blew out of a cloud, chilling\nMy beautiful ANNABEL LEE;\nSo that her highborn kinsmen came\nAnd bore her away from me,\nTo shut her up in a sepulchre\nIn this kingdom by the sea.\n\nThe angels, not half so happy in heaven,\nWent envying her and me--\nYes!--that was the reason (as all men know,\nIn this kingdom by the sea)\nThat the wind came out of the cloud by night,\nChilling and killing my ANNABEL LEE.\n\nBut our love it was stronger by far than the love\nOf those who were older than we--\nOf many far wiser than we--\nAnd neither the angels in heaven above,\nNor the demons down under the sea,\nCan ever dissever my soul from the soul\nOf the beautiful ANNABEL LEE.\n\nFor the moon never beams without bringing me dreams\nOf the beautiful ANNABEL LEE;\nAnd the stars never rise but I see the bright eyes\nOf the beautiful ANNABEL LEE;\nAnd so, all the night-tide, I lie down by the side\nOf my darling, my darling, my life and my bride,\nIn her sepulchre there by the sea--\nIn her tomb by the side of the sea.',
       1849, '抒情诗',
       '写海畔王国里一段至死不渝的爱情，以谣曲般的节奏反复咏叹。',
       poet_id
FROM poet WHERE name = '爱伦·坡'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '安娜贝尔·李');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '致海伦',
       'Helen, thy beauty is to me\nLike those Nicean barks of yore,\nThat gently, o''er a perfumed sea,\nThe weary, wayworn wanderer bore\nTo his own native shore.\n\nOn desperate seas long wont to roam,\nThy hyacinth hair, thy classic face,\nThy Naiad airs have brought me home\nTo the glory that was Greece,\nTo the grandeur that was Rome.\n\nLo! in yon brilliant window niche,\nHow statue-like I see thee stand,\nThe agate lamp within thy hand!\nAh, Psyche, from the regions which\nAre Holy Land!',
       1831, '抒情诗',
       '以古希腊海伦与故乡的意象写美与乡愁，音韵优美，是坡的早期名作。',
       poet_id
FROM poet WHERE name = '爱伦·坡'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '致海伦');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '海外乡思',
       'Oh, to be in England\nNow that April''s there,\nAnd whoever wakes in England\nSees, some morning, unaware,\nThat the lowest boughs and the brushwood sheaf\nRound the elm-tree bole are in tiny leaf,\nWhile the chaffinch sings on the orchard bough\nIn England--now!\n\nAnd after April, when May follows,\nAnd the white-throat builds, and all the swallows!\nHark I where my blossomed pear tree in the hedge\nLeans to the field and scatters on the clover\nBlossoms and dewdrops--at the bent spray''s edge--\nThat''s the wise thrush; he sings each song twice over,\nLest you should think he never could recapture\nThe first fine careless rapture!\nAnd though the fields look rough with hoary dew,\nAll will be gay when noontide wakes anew\nThe buttercups, the little children''s dower\n--Far brighter than this gaudy melon-flower!',
       1845, '抒情诗',
       '身在异乡怀念英国四月与五月，以画眉与丁香寄寓乡愁，清新自然。',
       poet_id
FROM poet WHERE name = '勃朗宁'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '海外乡思');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '当你老了',
       'When you are old and grey and full of sleep,\nAnd nodding by the fire, take down this book,\nAnd slowly read, and dream of the soft look\nYour eyes had once, and of their shadows deep;\n\nHow many loved your moments of glad grace,\nAnd loved your beauty with love false or true,\nBut one man loved the pilgrim soul in you,\nAnd loved the sorrows of your changing face;\n\nAnd bending down beside the glowing bars,\nMurmur, a little sadly, how Love fled\nAnd paced upon the mountains overhead\nAnd hid his face amid a crowd of stars.',
       1892, '抒情诗',
       '以炉火旁的白发与青春的爱慕者对比，写刻骨深情，是叶芝最广为传诵的爱情诗。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '当你老了');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '茵尼斯弗利岛',
       'I will arise and go now, and go to Innisfree,\nAnd a small cabin build there, of clay and wattles made:\nNine bean-rows will I have there, a hive for the honey-bee,\nAnd live alone in the bee-loud glade.\n\nAnd I shall have some peace there, for peace comes dropping slow,\nDropping from the veils of the morning to where the cricket sings;\nThere midnight''s all a glimmer, and noon a purple glow,\nAnd evening full of the linnet''s wings.\n\nI will arise and go now, for always night and day\nI hear lake water lapping with low sounds by the shore;\nWhile I stand on the roadway, or on the pavements grey,\nI hear it in the deep heart''s core.',
       1890, '抒情诗',
       '以对湖心小岛的想象寄寓对都市生活的疏离与归隐之愿，音韵悠扬。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '茵尼斯弗利岛');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '二次降临',
       'Turning and turning in the widening gyre\nThe falcon cannot hear the falconer;\nThings fall apart; the centre cannot hold;\nMere anarchy is loosed upon the world,\nThe blood-dimmed tide is loosed, and everywhere\nThe ceremony of innocence is drowned;\nThe best lack all conviction, while the worst\nAre full of passionate intensity.\n\nSurely some revelation is at hand;\nSurely the Second Coming is at hand.\nThe Second Coming! Hardly are those words out\nWhen a vast image out of Spiritus Mundi\nTroubles my sight: a waste of desert sand;\nA shape with lion body and the head of a man,\nA gaze blank and pitiless as the sun,\nIs moving its slow thighs, while all about it\nWind shadows of the indignant desert birds.\nThe darkness drops again but now I know\nThat twenty centuries of stony sleep\nWere vexed to nightmare by a rocking cradle,\nAnd what rough beast, its hour come round at last,\nSlouches towards Bethlehem to be born?\n\nTHE SECOND COMING\nTurning and turning in the widening gyre\nThe falcon cannot hear the falconer;\nThings fall apart; the centre cannot hold;\nMere anarchy is loosed upon the world,\nThe blood-dimmed tide is loosed, and everywhere\nThe ceremony of innocence is drowned;\nThe best lack all conviction, while the worst\nAre full of passionate intensity.\n\nSurely some revelation is at hand;\nSurely the Second Coming is at hand.\nThe Second Coming! Hardly are those words out\nWhen a vast image out of Spiritus Mundi\nTroubles my sight: a waste of desert sand;\nA shape with lion body and the head of a man,\nA gaze blank and pitiless as the sun,\nIs moving its slow thighs, while all about it\nWind shadows of the indignant desert birds.\nThe darkness drops again but now I know\nThat twenty centuries of stony sleep\nWere vexed to nightmare by a rocking cradle,\nAnd what rough beast, its hour come round at last,\nSlouches towards Bethlehem to be born?',
       1920, '抒情诗',
       '以“猎鹰不再听从驯鹰者”写秩序崩解与新时代降临的危机感，意象奇警。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '二次降临');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '未选择的路',
       'Two roads diverged in a yellow wood,\nAnd sorry I could not travel both\nAnd be one traveler, long I stood\nAnd looked down one as far as I could\nTo where it bent in the undergrowth;\n\nThen took the other, as just as fair,\nAnd having perhaps the better claim,\nBecause it was grassy and wanted wear;\nThough as for that the passing there\nHad worn them really about the same,\n\nAnd both that morning equally lay\nIn leaves no step had trodden black.\nOh, I kept the first for another day!\nYet knowing how way leads on to way,\nI doubted if I should ever come back.\n\nI shall be telling this with a sigh\nSomewhere ages and ages hence:\nTwo roads diverged in a wood, and I—\nI took the one less travelled by,\nAnd that has made all the difference.',
       1916, '抒情诗',
       '以林中岔路喻人生选择，末句“我选择了人迹更少的一条”常被引用。',
       poet_id
FROM poet WHERE name = '弗罗斯特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '未选择的路');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '雪夜林畔小驻',
       'Whose woods these are I think I know.\nHis house is in the village though;\nHe will not see me stopping here\nTo watch his woods fill up with snow.\n\nMy little horse must think it queer\nTo stop without a farmhouse near\nBetween the woods and frozen lake\nThe darkest evening of the year.\n\nHe gives his harness bells a shake\nTo ask if there is some mistake.\nThe only other sound''s the sweep\nOf easy wind and downy flake.\n\nThe woods are lovely, dark and deep.\nBut I have promises to keep,\nAnd miles to go before I sleep,\nAnd miles to go before I sleep.',
       1923, '抒情诗',
       '写雪夜林中驻足，末节反复的“还有未走完的路”余韵深长。',
       poet_id
FROM poet WHERE name = '弗罗斯特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '雪夜林畔小驻');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '在地铁车站',
       'The apparition of these faces in the crowd;\nPetals on a wet, black bough.',
       1913, '自由诗',
       '以“花瓣”喻人群中湿润的面孔，两句即成典范的意象派诗。',
       poet_id
FROM poet WHERE name = '庞德'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '在地铁车站');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT 'J·阿尔弗瑞德·普鲁弗洛克的情歌',
       'Let us go then, you and I,\nWhen the evening is spread out against the sky\nLike a patient etherized upon a table;\nLet us go, through certain half-deserted streets,\nThe muttering retreats\nOf restless nights in one-night cheap hotels\nAnd sawdust restaurants with oyster-shells:\nStreets that follow like a tedious argument\nOf insidious intent\nTo lead you to an overwhelming question. . . .\n\nOh, do not ask, "What is it?"\nLet us go and make our visit.\n\nIn the room the women come and go\nTalking of Michelangelo.\n\nThe yellow fog that rubs its back upon the window-panes,\nThe yellow smoke that rubs its muzzle on the window-panes,\nLicked its tongue into the corners of the evening,\nLingered upon the pools that stand in drains,\nLet fall upon its back the soot that falls from chimneys,\nSlipped by the terrace, made a sudden leap,\nAnd seeing that it was a soft October night,\nCurled once about the house, and fell asleep.\n\nAnd indeed there will be time\nFor the yellow smoke that slides along the street,\nRubbing its back upon the window-panes;\nThere will be time, there will be time\nTo prepare a face to meet the faces that you meet;\nThere will be time to murder and create,\nAnd time for all the works and days of hands\nThat lift and drop a question on your plate;\nTime for you and time for me,\n\nAnd time yet for a hundred indecisions,\nAnd for a hundred visions and revisions,\nBefore the taking of a toast and tea.\n\nIn the room the women come and go\nTalking of Michelangelo.\n\nAnd indeed there will be time\nTo wonder, "Do I dare?" and, "Do I dare?"\nTime to turn back and descend the stair,\nWith a bald spot in the middle of my hair—\n(They will say: "How his hair is growing thin!")\nMy morning coat, my collar mounting firmly to the chin,\nMy necktie rich and modest, but asserted by a simple pin—\n(They will say: "But how his arms and legs are thin!")\nDo I dare\nDisturb the universe?\nIn a minute there is time\nFor decisions and revisions which a minute will reverse.\n\nFor I have known them all already, known them all:\nHave known the evenings, mornings, afternoons,\n\nI have measured out my life with coffee spoons;\nI know the voices dying with a dying fall\nBeneath the music from a farther room.\nSo how should I presume?\n\nAnd I have known the eyes already, known them all—\nThe eyes that fix you in a formulated phrase,\nAnd when I am formulated, sprawling on a pin,\nWhen I am pinned and wriggling on the wall,\nThen how should I begin\nTo spit out all the butt-ends of my days and ways?\nAnd how should I presume?\n\nAnd I have known the arms already, known them all—\nArms that are braceleted and white and bare\n(But in the lamplight, downed with light brown hair!)\nIs it perfume from a dress\nThat makes me so digress?\nArms that lie along a table, or wrap about a shawl.\nAnd should I then presume?\nAnd how should I begin?\n\n****\n\nShall I say, I have gone at dusk through narrow streets\n\nAnd watched the smoke that rises from the pipes\nOf lonely men in shirt-sleeves, leaning out of windows? . . .\n\nI should have been a pair of ragged claws\nScuttling across the floors of silent seas.\n\n****\n\nAnd the afternoon, the evening, sleeps so peacefully!\nSmoothed by long fingers,\nAsleep . . . tired . . . or it malingers,\nStretched on the floor, here beside you and me.\nShould I, after tea and cakes and ices,\nHave the strength to force the moment to its crisis?\nBut though I have wept and fasted, wept and prayed,\nThough I have seen my head (grown slightly bald) brought in upon a platter,\nI am no prophet—and here''s no great matter;\nI have seen the moment of my greatness flicker,\nAnd I have seen the eternal Footman hold my coat, and snicker,\nAnd in short, I was afraid.\n\nAnd would it have been worth it, after all,\nAfter the cups, the marmalade, the tea,\n\nAmong the porcelain, among some talk of you and me,\nWould it have been worth while,\nTo have bitten off the matter with a smile,\nTo have squeezed the universe into a ball\nTo roll it toward some overwhelming question,\nTo say: "I am Lazarus, come from the dead,\nCome back to tell you all, I shall tell you all"—\nIf one, settling a pillow by her head,\nShould say: "That is not what I meant at all;\nThat is not it, at all."\n\nAnd would it have been worth it, after all,\nWould it have been worth while,\nAfter the sunsets and the dooryards and the sprinkled streets,\nAfter the novels, after the teacups, after the skirts that trail along the floor—\nAnd this, and so much more?—\nIt is impossible to say just what I mean!\nBut as if a magic lantern threw the nerves in patterns on a screen:\nWould it have been worth while\nIf one, settling a pillow or throwing off a shawl,\nAnd turning toward the window, should say:\n"That is not it at all,\nThat is not what I meant, at all."\n\n****\n\nNo! I am not Prince Hamlet, nor was meant to be;\nAm an attendant lord, one that will do\nTo swell a progress, start a scene or two,\nAdvise the prince; no doubt, an easy tool,\nDeferential, glad to be of use,\nPolitic, cautious, and meticulous;\nFull of high sentence, but a bit obtuse;\nAt times, indeed, almost ridiculous—\nAlmost, at times, the Fool.\n\nI grow old . . . I grow old . . .\nI shall wear the bottoms of my trousers rolled.\n\nShall I part my hair behind? Do I dare to eat a peach?\nI shall wear white flannel trousers, and walk upon the beach.\nI have heard the mermaids singing, each to each.\n\nI do not think that they will sing to me.\n\nI have seen them riding seaward on the waves\nCombing the white hair of the waves blown back\nWhen the wind blows the water white and black.\n\nWe have lingered in the chambers of the sea\nBy sea-girls wreathed with seaweed red and brown\nTill human voices wake us, and we drown.',
       1915, '抒情诗',
       '以内心独白写都市知识分子的犹疑与倦怠，开现代主义诗歌先声。',
       poet_id
FROM poet WHERE name = '艾略特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = 'J·阿尔弗瑞德·普鲁弗洛克的情歌');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '啊，船长，我的船长！',
       'O Captain! my Captain ! our fearful trip is done,\nThe ship has weathered every rack, the prize we sought is won,\nThe port is near, the bells I hear, the people all exulting,\nWhile follow eyes the steady keel, the vessel grim and daring;\nBut O heart! heart! heart!\nO the bleeding drops of red,\nWhere on the deck my Captain lies,\nFallen cold and dead.\n\nO Captain! my Captain! rise up and hear the bells;\nRise up—for you the flag is flung—for you the bugle trills,\nFor you bouquets and ribboned wreaths—for you the shores a-crowding,\nFor you they call, the swaying mass, their eager faces turning;\nHere Captain! dear father!\nThis arm beneath your head!\nIt is some dream that on the deck\nYou''ve fallen cold and dead.\n\nMy Captain does not answer, his lips are pale and still,\nMy father does not feel my arm, he has no pulse nor will,\nThe ship is anchored safe and sound, its voyage closed and done,\nFrom fearful trip the victor ship comes in with object won;\nExult O shores, and ring O bells!\nBut I, with mournful tread,\nWalk the deck my Captain lies,\nFallen cold and dead.',
       1865, '抒情诗',
       '悼念林肯遇刺，以船长与航船喻国家与领袖，悲恸而庄重。',
       poet_id
FROM poet WHERE name = '惠特曼'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '啊，船长，我的船长！');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '尤利西斯',
       'It little profits that an idle king,\nBy this still hearth, among these barren crags,\nMatch''d with an aged wife, I mete and dole\nUnequal laws unto a savage race,\nThat hoard, and sleep, and feed, and know not me.\nI cannot rest from travel: I will drink\nLife to the lees: all times I have enjoy''d\nGreatly, have suffer''d greatly, both with those\nThat loved me, and alone; on shore, and when\nThro'' scudding drifts the rainy Hyades\nVext the dim sea: I am become a name;\nFor always roaming with a hungry heart\nMuch have I seen and known; cities of men\nAnd manners, climates, councils, governments,\n\nMyself not least, but honour''d of them all;\nAnd drunk delight of battle with my peers,\nFar on the ringing plains of windy Troy.\nI am a part of all that I have met;\nYet all experience is an arch wherethro''\nGleams that untravell''d world, whose margin fades\nFor ever and for ever when I move.\nHow dull it is to pause, to make an end,\nTo rust unburnish''d, not to shine in use!\nAs tho'' to breathe were life. Life piled on life\nWere all too little, and of one to me\nLittle remains: but every hour is saved\nFrom that eternal silence, something more,\nA bringer of new things; and vile it were\nFor some three suns to store and hoard myself,\nAnd this gray spirit yearning in desire\nTo follow knowledge, like a sinking star,\nBeyond the utmost bound of human thought.\nThis is my son, mine own Telemachus,\nTo whom I leave the sceptre and the isle—\nWell-loved of me, discerning to fulfil\nThis labour, by slow prudence to make mild\n\nA rugged people, and thro'' soft degrees\nSubdue them to the useful and the good.\nMost blameless is he, centred in the sphere\nOf common duties, decent not to fail\nIn offices of tenderness, and pay\nMeet adoration to my household gods\nWhen I am gone. He works his work, I mine.\nThere lies the port: the vessel puffs her sail:\nThere gloom the dark broad seas. My mariners,\nSouls that have toil''d, and wrought, and thought with me—\nThat ever with a frolic welcome took\nThe thunder and the sunshine, and opposed\nFree hearts, free foreheads—you and I are old;\nOld age hath yet his honour and his toil;\nDeath closes all: but something ere the end,\nSome work of noble note, may yet be done,\nNot unbecoming men that strove with Gods.\nThe lights begin to twinkle from the rocks:\nThe long day wanes: the slow moon climbs: the deep\nMoans round with many voices. Come, my friends,\n''Tis not too late to seek a newer world.\nPush off, and sitting well in order smite\n\nThe sounding furrows; for my purpose holds\nTo sail beyond the sunset, and the baths\nOf all the western stars, until I die.\nIt may be that the gulfs will wash us down:\nIt may be we shall touch the Happy Isles,\nAnd see the great Achilles, whom we knew.\nTho'' much is taken, much abides; and tho''\nWe are not now that strength which in old days\nMoved earth and heaven; that which we are, we are;\nOne equal temper of heroic hearts,\nMade weak by time and fate, but strong in will\nTo strive, to seek, to find, and not to yield.',
       1842, '戏剧独白',
       '借奥德修斯的独白写永不停歇的探索精神，“去奋斗、去探索、去发现，永不屈服”。',
       poet_id
FROM poet WHERE name = '丁尼生'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '尤利西斯');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '多佛海滩',
       'The sea is calm to-night.\nThe tide is full, the moon lies fair\nUpon the straits; on the French coast, the light\nGleams and is gone; the cliffs of England stand,\nGlimmering and vast, out in the tranquil bay.\nCome to the window, sweet is the night-air!\nOnly, from the long line of spray\nWhere the sea meets the moon-blanched sand,\nListen! you hear the grating roar\nOf pebbles which the waves draw back, and fling,\nAt their return, up the high strand,\nBegin and cease, and then again begin,\nWith tremulous cadence slow, and bring\nThe eternal note of sadness in.\n\nSophocles long ago\nHeard it on the Ægean, and it brought\nInto his mind the turbid ebb and flow\nOf human misery: we\nFind also in the sound a thought,\nHearing it by this distant northern sea.\n\nThe sea of faith\nWas once, too, at the full, and round earth''s shore\nLay like the folds of a bright girdle furled.\nBut now I only hear\nIts melancholy, long, withdrawing roar,\nRetreating, to the breath\nOf the night-wind, down the vast edges drear\nAnd naked shingles of the world.\n\nAh, love, let us be true\nTo one another! for the world, which seems\nTo lie before us like a land of dreams,\nSo various, so beautiful, so new,\nHath really neither joy, nor love, nor light,\nNor certitude, nor peace, nor help for pain;\nAnd we are here as on a darkling plain\nSwept with confused alarms of struggle and flight,\nWhere ignorant armies clash by night.',
       1867, '抒情诗',
       '以夜色中的海浪写信仰的退潮，抒发维多利亚时代的忧思与对爱人的呼唤。',
       poet_id
FROM poet WHERE name = '阿诺德'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '多佛海滩');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '忽必烈汗',
       'In Xanadu did Kubla Khan\nA stately pleasure-dome decree:\nWhere Alph, the sacred river, ran\nThrough caverns measureless to man\nDown to a sunless sea.\nSo twice five miles of fertile ground\nWith walls and towers were girdled round;\n\nAnd here were gardens bright with sinuous rills\nWhere blossom''d many an incense-bearing tree;\nAnd here were forests ancient as the hills,\nAnd folding sunny spots of greenery.\n\nBut oh that deep romantic chasm which slanted\nDown the green hill athwart a cedarn cover!\nA savage place! as holy and inchanted\nAs e''er beneath a waning moon was haunted\nBy woman wailing for her demon-lover!\nAnd from this chasm, with ceaseless turmoil seething,\nAs if this earth in fast thick pants were breathing,\nA mighty fountain momently was forced:\nAmid whose swift half-intermitted Burst\nHuge fragments vaulted like rebounding hail,\nOr chaffy grain beneath the thresher''s flail:\nAnd mid these dancing rocks at once and ever\nIt flung up momently the sacred river.\n\nFive miles meandering with a mazy motion\nThrough wood and dale the sacred river ran,\nThen reached the caverns measureless to man,\nAnd sank tumult to a lifeless ocean:\nAnd ''mid this tumult Kubla heard from far\nAncestral voices prophesying war!\n\nThe shadow of the dome of pleasure\nFloated midway on the waves;\nWhere was heard the mingled measure\nFrom the fountain and the caves.\nIt was a miracle of rare device,\nA sunny pleasure-dome with caves of ice!\n\nA damsel with a dulcimer\nIn a vision once I saw:\nIt was an Abyssinian maid\nAnd on her dulcimer she play''d,\n\nSinging of Mount Abora,\nCould I revive within me\nHer symphony and song,\nTo such a deep delight ''twould win me,\nThat with music loud and long,\nI would build that dome in air,\nThat sunny dome! those caves of ice!\nAnd all who heard should see them there,\nAnd all should cry, Beware! Beware!\nHis flashing eyes, his floating hair!\nWeave a circle round him thrice,\nAnd close your eyes with holy dread:\nFor he on honey-dew hath fed,\nAnd drank the milk of Paradise.',
       1816, '抒情诗',
       '以瑰丽梦境般的意象写汗国行宫与乐土，是浪漫主义想象力的典范。',
       poet_id
FROM poet WHERE name = '柯勒律治'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '忽必烈汗');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '吉檀迦利·第35首',
       'Where the mind is without fear and the head is held high;\nWhere knowledge is free;\nWhere the world has not been broken up into fragments by narrow domestic walls;\nWhere words come out from the depth of truth;\nWhere tireless striving stretches its arms towards perfection;\nWhere the clear stream of reason has not lost its way into the dreary desert sand of dead habit;\nWhere the mind is led forward by thee into ever-widening thought and action—\nInto that heaven of freedom, my Father, let my country awake.',
       1912, '散文诗',
       '以“心灵无畏、知识自由”的理想国度祈求祖国觉醒，曾激励印度独立运动。',
       poet_id
FROM poet WHERE name = '泰戈尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '吉檀迦利·第35首');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '信天翁',
       'Souvent, pour s’amuser, les hommes d’équipage\nPrennent des albatros, vastes oiseaux des mers,\nQui suivent, indolents compagnons de voyage,\nLe navire glissant sur les gouffres amers.\n\nÀ peine les ont-ils déposés sur les planches,\nQue ces rois de l’azur, maladroits et honteux,\nLaissent piteusement leurs grandes ailes blanches\nComme des avirons traîner à côté d’eux.\n\nCe voyageur ailé, comme il est gauche et veule !\nLui, naguère si beau, qu’il est comique et laid !\nL’un agace son bec avec un brûle-gueule,\nL’autre mime, en boitant, l’infirme qui volait !\n\nLe Poëte est semblable au prince des nuées\nQui hante la tempête et se rit de l’archer ;\nExilé sur le sol au milieu des huées,\nSes ailes de géant l’empêchent de marcher.',
       1859, '十四行诗',
       '以被困船板、任人戏弄的信天翁比喻被尘世放逐的诗人，是象征主义先驱之作。',
       poet_id
FROM poet WHERE name = '波德莱尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '信天翁');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '秋歌',
       'Les sanglots longs\nDes violons\nDe l’automne\nBlessent mon cœur\nD’une langueur\nMonotone.\n\nTout suffocant\nEt blême, quand\nSonne l’heure,\nJe me souviens\nDes jours anciens\nEt je pleure ;\n\nEt je m’en vais\nAu vent mauvais\nQui m’emporte\nDeçà, delà,\nPareil à la\nFeuille morte.',
       1866, '抒情诗',
       '以短句与叠韵写秋日的哀愁，音乐性极强，被视为象征派代表作。',
       poet_id
FROM poet WHERE name = '魏尔伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '秋歌');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '山谷睡人',
       'C’est un trou de verdure où chante une rivière\nAccrochant follement aux herbes des haillons\nD’argent ; où le soleil, de la montagne fière,\nLuit : c’est un petit val qui mousse de rayons.\n\nUn soldat jeune, bouche ouverte, tête nue,\nEt la nuque baignant dans le frais cresson bleu,\nDort ; il est étendu dans l’herbe, sous la nue,\nPâle dans son lit vert où la lumière pleut.\n\nLes pieds dans les glaïeuls, il dort. Souriant comme\nSourirait un enfant malade, il fait un somme :\nNature, berce-le chaudement : il a froid.\n\nLes parfums ne font pas frissonner sa narine ;\nIl dort dans le soleil, la main sur sa poitrine\nTranquille. Il a deux trous rouges au côté droit.',
       1870, '十四行诗',
       '以宁静绚烂的山谷景色反衬阵亡青年的死亡，不动声色而震撼人心。',
       poet_id
FROM poet WHERE name = '兰波'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '山谷睡人');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '米拉波桥',
       'Sous le pont Mirabeau coule la Seine\nEt nos amours\nFaut-il qu’il m’en souvienne\nLa joie venait toujours après la peine\n\nVienne la nuit sonne l’heure\nLes jours s’en vont je demeure\n\nLes mains dans les mains restons face à face\nTandis que sous\nLe pont de nos bras passe\nDes éternels regards l’onde si lasse\n\nVienne la nuit sonne l’heure\nLes jours s’en vont je demeure\n\nL’amour s’en va comme cette eau courante\nL’amour s’en va\nComme la vie est lente\nEt comme l’Espérance est violente\n\nVienne la nuit sonne l’heure\nLes jours s’en vont je demeure\n\nPassent les jours et passent les semaines\nNi temps passé\nNi les amours reviennent\nSous le pont Mirabeau coule la Seine\n\nVienne la nuit sonne l’heure\nLes jours s’en vont je demeure',
       1913, '抒情诗',
       '以塞纳河水与钟声写时光流逝与爱情消逝，回环复沓，是阿波利奈尔的代表作。',
       poet_id
FROM poet WHERE name = '阿波利奈尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '米拉波桥');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '豹',
       'Sein Blick ist vom Vorübergehn der Stäbe\nso müd geworden, daß er nichts mehr hält.\nIhm ist, als ob es tausend Stäbe gäbe\nund hinter tausend Stäben keine Welt.\n\nDer weiche Gang geschmeidig starker Schritte,\nder sich im allerkleinsten Kreise dreht,\nist wie ein Tanz von Kraft um eine Mitte,\nin der betäubt ein großer Wille steht.\n\nNur manchmal schiebt der Vorhang der Pupille\nsich lautlos auf –. Dann geht ein Bild hinein,\ngeht durch der Glieder angespannte Stille –\nund hört im Herzen auf zu sein.',
       1907, '抒情诗',
       '以囚笼中豹的步态与凝视写生命力的困顿，象征意味浓厚。',
       poet_id
FROM poet WHERE name = '里尔克'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '豹');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我曾经爱过你',
       'Я вас любил: любовь ещё, быть может,\nВ душе моей угасла не совсем;\nНо пусть она вас больше не тревожит;\nЯ не хочу печалить вас ничем.\nЯ вас любил безмолвно, безнадежно,\nТо робостью, то ревностью томим;\nЯ вас любил так искренно, так нежно,\nКак дай вам Бог любимой быть другим.',
       1829, '抒情诗',
       '以克制而深情的口吻写无望的爱，“愿另一个人也像我这样爱你”。',
       poet_id
FROM poet WHERE name = '普希金'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我曾经爱过你');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '假如生活欺骗了你',
       'Если жизнь тебя обманет,\nНе печалься, не сердись!\nВ день уныния смирись:\nДень веселья, верь, настанет.\n\nСердце в будущем живет;\nНастоящее уныло:\nВсе мгновенно, все пройдет;\nЧто пройдет, то будет мило.',
       1825, '抒情诗',
       '以劝慰口吻写逆境中的希望，“一切都是瞬息，一切都将过去”。',
       poet_id
FROM poet WHERE name = '普希金'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '假如生活欺骗了你');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '帆',
       'Белеет парус одинокой\nВ тумане моря голубом!..\nЧто ищет он в стране далекой?\nЧто кинул он в краю родном?..\n\nИграют волны — ветер свищет,\nИ мачта гнется и скрыпит...\nУвы! он счастия не ищет,\nИ не от счастия бежит!\n\nПод ним струя светлей лазури,\nНад ним луч солнца золотой...\nА он, мятежный, просит бури,\nКак будто в бурях есть покой!',
       1832, '抒情诗',
       '以孤帆在风暴中寻求安宁的意象写不安于平庸的灵魂。',
       poet_id
FROM poet WHERE name = '莱蒙托夫'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '帆');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '听我说！',
       'Послушайте!\nВедь, если звезды зажигают —\nзначит — это кому-нибудь нужно?\nЗначит — кто-то хочет, чтобы они были?\nЗначит — кто-то называет эти плево́чки\nжемчужиной?\nИ, надрываясь\nв метелях полу́денной пыли,\nврывается к Богу,\nбоится, что опоздал,\nплачет,\nцелует ему жилистую руку,\nпросит —\nчтоб обязательно была звезда! —\nклянется —\nне перенесет эту беззвездную муку!\nА после\nходит тревожный,\nно спокойный наружно.\nГоворит кому-то:\n«Ведь теперь тебе ничего?\nНе страшно?\nДа?!»\nПослушайте!\nВедь, если звезды\nзажигают —\nзначит — это кому-нибудь нужно?\nЗначит — это необходимо,\nчтобы каждый вечер\nнад крышами\nзагоралась хоть одна звезда?!',
       1914, '抒情诗',
       '以“若群星点燃，必有人需要”的呼喊，写诗人对存在意义的追寻。',
       poet_id
FROM poet WHERE name = '马雅可夫斯基'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '听我说！');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '伊萨卡岛',
       'Σα βγεις στον πηγαιμό για την Ιθάκη,\nνα εύχεσαι νάναι μακρύς ο δρόμος,\nγεμάτος περιπέτειες, γεμάτος γνώσεις.\nΤους Λαιστρυγόνας και τους Κύκλωπας,\nτον θυμωμένο Ποσειδώνα μη φοβάσαι,\nτέτοια στον δρόμο σου ποτέ σου δεν θα βρείς,\nαν μέν'' η σκέψις σου υψηλή, αν εκλεκτή\nσυγκίνησις το πνεύμα και το σώμα σου αγγίζει.\nΤους Λαιστρυγόνας και τους Κύκλωπας,\nτον άγριο Ποσειδώνα δεν θα συναντήσεις,\nαν δεν τους κουβανείς μες στην ψυχή σου,\nαν η ψυχή σου δεν τους στήνει εμπρός σου.\n\nΝα εύχεσαι νάναι μακρύς ο δρόμος.\nΠολλά τα καλοκαιρινά πρωϊά να είναι\nπου με τι ευχαρίστησι, με τι χαρά\nθα μπαίνεις σε λιμένας πρωτοειδωμένους·\nνα σταματήσεις σ'' εμπορεία Φοινικικά,\nκαι τες καλές πραγμάτειες ν'' αποκτήσεις,\nσεντέφια και κοράλλια, κεχριμπάρια κ'' έβενους,\nκαι ηδονικά μυρωδικά κάθε λογής,\nόσο μπορείς πιο άφθονα ηδονικά μυρωδικά·\nσε πόλεις Αιγυπτιακές πολλές να πας,\nνα μάθεις και να μάθεις απ'' τους σπουδασμένους.\n\nΠάντα στον νου σου νάχεις την Ιθάκη.\nΤο φθάσιμον εκεί είν'' ο προορισμός σου.\nΑλλά μη βιάζεις το ταξίδι διόλου.\nΚαλλίτερα χρόνια πολλά να διαρκέσει·\nκαι γέρος πια ν'' αράξεις στο νησί,\nπλούσιος με όσα κέρδισες στον δρόμο,\nμη προσδοκώντας πλούτη να σε δώσει η Ιθάκη.\n\nΗ Ιθάκη σ'' έδωσε το ωραίο ταξίδι.\nΧωρίς αυτήν δεν θάβγαινες στον δρόμο.\nΑλλο δεν έχει να σε δώσει πια.\n\nΚι αν πτωχική την βρεις, η Ιθάκη δεν σε γέλασε.\nΕτσι σοφός που έγινες, με τόση πείρα,\nήδη θα το κατάλαβες οι Ιθάκες τι σημαίνουν.',
       1911, '抒情诗',
       '以奥德修斯归乡的旅程喻人生追求，强调旅途本身的意义。',
       poet_id
FROM poet WHERE name = '卡瓦菲斯'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '伊萨卡岛');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '不畏风雨',
       '雨ニモマケズ\n風ニモマケズ\n雪ニモ夏ノ暑サニモマケヌ\n丈夫ナカラダヲモチ\n慾ハナク\n決シテ瞋ラズ\nイツモシヅカニワラッテヰル\n一日ニ玄米四合ト\n味噌ト少シノ野菜ヲタベ\nアラユルコトヲ\nジブンヲカンジョウニ入レズニ\nヨクミキキシワカリ\nソシテワスレズ\n野原ノ松ノ林ノ䕃ノ\n小サナ萱ブキノ小屋ニヰテ\n東ニ病気ノコドモアレバ\n行ッテ看病シテヤリ\n西ニツカレタ母アレバ\n行ッテソノ稲ノ束ヲ負ヒ\n南ニ死ニサウナ人アレバ\n行ッテコハガラナクテモイヽトイヒ\n北ニケンクヮヤソショウガアレバ\nツマラナイカラヤメロトイヒ\nヒデリノトキハナミダヲナガシ\nサムサノナツハオロオロアルキ\nミンナニデクノボートヨバレ\nホメラレモセズ\nクニモサレズ\nサウイフモノニ\nワタシハナリタイ',
       1931, '自由诗',
       '以朴素誓言写愿做一个坚韧、无私、与众生同甘苦的人，真挚动人。',
       poet_id
FROM poet WHERE name = '宫泽贤治'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '不畏风雨');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '梦游人谣',
       'VERDE que te quiero verde.\nVerde viento. Verdes ramas.\nEl barco sobre la mar\ny el caballo en la montaña.\nCon la sombra en la cintura,\nella sueña en su baranda,\nverde carne, pelo verde,\ncon los ojos de fría plata.\nVerde que te quiero verde.\nBajo la luna gitana,\n\nlas cosas la están mirando\ny ella no puede mirarlas.\n\n*\n\nVerde que te quiero verde.\nGrandes estrellas de escarcha\nvienen con el pez de sombra\nque abre el camino del alba.\nLa higuera frota su viento\ncon la lija de sus ramas,\ny el monte, gato garduño,\neriza sus pitas agrias.\nPero ¿quién vendrá? ¿Y por dónde?...\nElla sigue en su baranda,\nverde carne, pelo verde,\n\nsoñando en la mar amarga.\n—Compadre, quiero cambiar\nmi caballo por su casa,\nmi montura por su espejo,\nmi cuchillo por su manta.\nCompadre, vengo sangrando,\ndesde los puertos de Cabra.\n—Si yo pudiera, mocito,\neste trato se cerraba.\nPero yo ya no soy yo,\nni mi casa es ya mi casa.\n—Compadre, quiero morir\ndecentemente en mi cama.\nDe acero, si puede ser,\ncon las sábanas de holanda.\n¿No ves la herida que tengo\ndesde el pecho a la garganta?\n\n—Trescientas rosas morenas\nlleva tu pechera blanca.\nTu sangre rezuma y huele\nalrededor de tu faja.\nPero yo ya no soy yo,\nni mi casa es ya mi casa.\n—Dejadme subir al menos\nhasta las altas barandas;\n—¡Dejadme subir! dejadme\nhasta las verdes barandas,\nBarandales de la luna\npor donde retumba el agua.\n\n*\n\nYa suben los dos compadres\nhacia las altas barandas.\n\nDejando un rastro de sangre.\nDejando un rastro de lágrimas.\nTemblaban los tejados\nfarolillos de hojalata.\nMil panderos de cristal\nherían la madrugada.\n\n*\n\nVerde que te quiero verde,\nverde viento, verdes ramas.\nLos dos compadres subieron.\nEl largo viento, dejaba\nen la boca un raro gusto\nde hiel, de menta y de albahaca.\n¡Compadre! ¿Dónde está, dime,\ndónde está tu niña amarga?\n\n¡Cuántas veces te esperó!\n¡Cuántas veces te esperara\ncara fresca, negro pelo,\nen esta verde baranda!\n\n*\n\nSobre el rostro del aljibe\nse mecía la gitana.\nVerde carne, pelo verde,\ncon ojos de fría plata.\nUn carámbano de luna\nla sostiene sobre el agua.\nLa noche se puso íntima\ncomo una pequeña plaza.\nGuardias civiles borrachos\nen la puerta golpeaban.\n\nVerde que te quiero verde.\nVerde viento. Verdes ramas.\nEl barco sobre la mar.\nY el caballo en la montaña.',
       1928, '谣曲',
       '以“绿啊，我多么爱你这绿色”的叠句写吉卜赛女子的悲剧，色彩浓烈，是《吉卜赛谣曲》名篇。',
       poet_id
FROM poet WHERE name = '洛尔迦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '梦游人谣');

-- ---------- 新增诗歌的流派归属（INSERT IGNORE：复合主键防重） ----------
INSERT IGNORE INTO poem_genre (poem_id, genre_id)
SELECT p.poem_id, g.genre_id
FROM poem p
JOIN genre g
WHERE (p.title, g.genre_name) IN
      (('沙扬娜拉', '新月派'),
       ('雪花的快乐', '新月派'),
       ('我不知道风是在哪一个方向吹', '新月派'),
       ('一句话', '新月派'),
       ('我用残损的手掌', '现代派'),
       ('奥兹曼迪亚斯', '浪漫主义'),
       ('西风颂', '浪漫主义'),
       ('爱的哲学', '浪漫主义'),
       ('夜莺颂', '浪漫主义'),
       ('秋颂', '浪漫主义'),
       ('希腊古瓮颂', '浪漫主义'),
       ('她走在美的光彩中', '浪漫主义'),
       ('昔日依依别', '浪漫主义'),
       ('我孤独地漫游，像一朵云', '浪漫主义'),
       ('二次降临', '象征主义'),
       ('在地铁车站', '意象主义'),
       ('J·阿尔弗瑞德·普鲁弗洛克的情歌', '现代主义'),
       ('忽必烈汗', '浪漫主义'),
       ('信天翁', '象征主义'),
       ('秋歌', '象征主义'),
       ('山谷睡人', '象征主义'),
       ('米拉波桥', '超现实主义'),
       ('豹', '象征主义'),
       ('我曾经爱过你', '浪漫主义'),
       ('假如生活欺骗了你', '浪漫主义'),
       ('帆', '浪漫主义'),
       ('听我说！', '未来主义'));

-- ---------- 新增诗歌的诗集收录（按 poems 中的顺序编号） ----------
INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '沙扬娜拉' AS ptitle, 1 AS seq
      UNION SELECT '雪花的快乐', 2
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '志摩的诗';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '我不知道风是在哪一个方向吹' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '猛虎集';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '一句话' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '死水';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '未选择的路' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '山间';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '雪夜林畔小驻' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '新罕布什尔';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT 'J·阿尔弗瑞德·普鲁弗洛克的情歌' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '普鲁弗洛克及其他观察';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '啊，船长，我的船长！' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '草叶集';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '吉檀迦利·第35首' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '吉檀迦利';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '信天翁' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '恶之花';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '秋歌' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '土星诗集';

INSERT IGNORE INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT c.collection_id, p.poem_id, t.seq
FROM (SELECT '豹' AS ptitle, 1 AS seq
) t
JOIN poem p ON p.title = t.ptitle
JOIN poetry_collection c ON c.collection_name = '新诗集';

-- =============================================================
-- 验证(可选，执行 07 + 08 后):
--   SELECT COUNT(*) AS poets FROM poet;                    -- 应为 88
--   SELECT COUNT(*) AS poems FROM poem;                    -- 应为 63
--   SELECT COUNT(*) AS genres FROM genre;                  -- 应为 17
--   SELECT COUNT(*) AS collections FROM poetry_collection; -- 应为 26
--   SELECT COUNT(*) AS poem_genre FROM poem_genre;         -- 应为 37
--   SELECT COUNT(*) AS collection_poem FROM collection_poem; -- 应为 23
--   SELECT title, poet_name, avg_score FROM v_poem_brief ORDER BY creation_year;
--   SELECT collection_name, poem_count FROM v_collection_catalog;
-- =============================================================
