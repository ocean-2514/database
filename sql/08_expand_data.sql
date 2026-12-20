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
--     （中国公版现代诗 6 首 + 外国公版诗 38 首，外国诗正文为中文译文）、
--     27 条流派归属与 12 条诗集收录关系。
--   * 外国诗译文为数据整理时自译，保留原诗分行、分节与空行；
--     原语种原文保存在 data_expansion/poems_foreign.json 的 content_original 字段。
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

-- 外国公版诗 38 首（正文为中文译文；标题为中文通行译名；原文见 data_expansion JSON）
INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '奥兹曼迪亚斯',
       '我遇见一位来自古老国度的旅人\n他说：两条巨大的、没有躯干的双腿\n矗立在荒漠中……离它们不远的沙地上，\n半掩着一张破碎的面容，那紧蹙的眉头，\n起皱的嘴唇，以及冷酷命令的冷笑，\n都说明雕刻者看透了那些激情，\n它们被镌刻在这些无生命的石头上，\n那摹仿它们的手，那滋养它们的心：\n而在基座上，还刻着这样的话：\n“我叫奥兹曼迪亚斯，万王之王：\n看看我的功业吧，强者们，然后绝望吧！”\n旁边空无一物。在那巨大残骸的\n废墟四周，无边无际、光秃秃的\n寂寞荒沙向远方延伸。',
       1818, '十四行诗',
       '借荒漠中残破雕像与铭文，讽刺权力与功业的虚妄，是英语十四行诗名篇。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '奥兹曼迪亚斯');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '西风颂',
       '啊，狂暴的西风，你是秋天生命的呼吸，\n你，以看不见的身影，把枯叶\n驱赶，像鬼魂在巫师面前逃窜，\n\n黄的、黑的、苍白的、潮红的，\n染上瘟疫的成群落叶：啊，你，\n把它们用战车送往黑暗的冬日卧榻，\n\n有翅的种子，躺在那里冰冷低矮，\n每一粒都像墓中的尸体，直到\n你那蔚蓝的春天姐妹吹响\n\n她的号角，越过沉睡的大地，并让\n（把甜美的花苞像羊群赶去空中觅食）\n平原与山丘充满鲜活的色彩与芬芳：\n\n狂野的精灵，你无处不在地运行；\n毁灭者与保存者；听啊，听哪！\n\n你，在你的急流上，在陡峭天空的骚动中，\n松散的云像大地凋零的叶子被抛洒，\n从天空与海洋纠缠的枝桠间摇落，\n\n雨与闪电的天使：在你那空中的\n蔚蓝波涛表面上，铺展着\n像某位狂怒的女祭司头上\n\n竖起的闪亮长发，从昏暗的地平线\n边缘一直延伸到天顶，\n那是逼近的风暴的发卷。你是\n\n垂死之年的挽歌，这即将结束的夜晚\n将成为你巨大坟墓的穹顶，\n由你聚集的全部水汽之力\n\n拱成穹庐，从那浓密的大气中\n黑雨、火焰与冰雹将迸发而出：听啊！\n\n你，曾从夏日的梦中唤醒\n那蓝色的地中海，他躺在那里，\n被他水晶般溪流的蜿蜒催眠，\n\n在巴亚湾的一座浮石岛旁，\n睡梦中看见古老的宫殿与塔楼\n在波浪更强烈的日光中颤动，\n\n到处长满蔚蓝的苔藓与花朵，\n如此甜美，想象它们都令感官晕眩！你，\n为了你的路径，大西洋的平展之力\n\n自行裂成深渊，而在深深的下方\n海中的花朵与覆着软泥的树林，披着\n海洋那无汁液的枝叶，它们知道\n\n你的声音，便因恐惧突然变得灰白，\n颤抖着，剥落自身：听啊！\n\n假如我是一片枯叶，你能把我带起；\n假如我是一朵疾云，能与你同飞；\n是一道波浪，在你的力量下喘息，并分享\n\n你力量的冲动，只比你稍少自由，\n啊，不可驾驭者！即使\n我能像童年时那样，能成为\n\n你漫游天空的同伴，\n那时，要超过你天上的速度\n几乎不像是幻想；我也绝不会\n\n像这样在痛苦的急需中向你祈求。\n啊，把我举起，像波浪、枯叶、云朵！\n我跌落在生活的荆棘上！我流血了！\n\n时光的重负已锁住并压弯了\n一个太像你的存在：不驯、迅疾而骄傲。\n\n把我当作你的竖琴，就像森林一样：\n即使我的叶子像它的一样飘落，又何妨！\n你强大和声的喧腾\n\n将从两者中取出深沉秋天的音调，\n甜美却带着悲伤。狂暴的精灵啊，\n请成为我的精灵！请成为我，急躁者！\n\n把我死去的思绪驱赶过宇宙\n像枯叶一样，去催生新的生命！\n并且，借由这首诗的咒语，\n\n把我的话语撒向人间，像从未熄灭的\n炉膛中撒出灰烬与火星！\n透过我的唇，向未苏醒的大地\n\n吹响预言的号角！啊，风，\n冬天来了，春天还会远吗？',
       1819, '颂诗',
       '以西风摧枯拉朽又播撒新生的意象呼唤变革，末句“冬天来了，春天还会远吗”传诵千古。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '西风颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '爱的哲学',
       '泉水与河水交融\n河水又汇入海洋，\n天风永远相融\n带着甜蜜的情意；\n世间万物皆非孤身；\n万物遵循神圣的法则\n在同一精神里相遇交融。\n为何你我却不能？——\n\n看群山亲吻高天\n波浪彼此相拥；\n姊妹之花若轻蔑\n它的兄弟，绝不被宽恕；\n阳光拥抱着大地\n月光亲吻着海洋：\n这一切甜美的劳作又有何价值\n如果你不吻我？',
       1819, '抒情诗',
       '以山川日月相融的自然现象为喻，质问为何万物相合而人却相离，巧思而富于乐感。',
       poet_id
FROM poet WHERE name = '雪莱'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '爱的哲学');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '夜莺颂',
       '我的心疼痛，一种昏沉的麻木\n刺痛我的感官，仿佛我饮下了毒芹，\n或把某种沉闷的鸦片一饮而尽，\n一分钟前，便沉入忘川：\n这不是因为嫉妒你的幸福命运，\n而是因你的幸福而过于幸福——\n因为你，这轻翅的林中仙女，\n在某个旋律悠扬的地方\n山毛榉的绿荫与无数暗影之间，\n放开喉咙，悠然歌唱着夏天。\n\n\n啊，要是能有一口美酒！那酒\n在深深挖开的地下冷藏了很久，\n尝起来有花神与乡野的翠绿，\n舞蹈、普罗旺斯的歌、阳光晒黑的笑声！\n啊，要是有一只盛满温暖南方的酒杯，\n盛满真正的、泛着红晕的灵泉，\n杯口闪着珠串般的气泡，\n嘴唇染上紫色；\n我便能饮下，悄然离开这世界，\n与你一同隐没在幽暗的森林：\n\n\n远远隐没，消融，完全忘却\n你在叶间从未知晓的事情——\n这里的疲惫、热病与烦躁，\n在这里人们坐着，彼此倾听呻吟；\n在这里瘫痪摇落几根悲哀的残白头发，\n在这里青春苍白、幽灵般消瘦并死去；\n在这里仅仅思考便充满悲伤\n和铅灰眼睛的绝望，\n在这里美不能留住她明眸的光彩，\n新生的爱情也不能为她守到明天。\n\n\n去吧！去吧！我要飞向你，\n不是乘着酒神与他的豹车，\n而是乘着诗神的无形双翼，\n尽管迟钝的头脑仍困惑而拖累：\n已经与你同在！夜多么温柔，\n也许月后正坐在她的宝座上，\n周围簇拥着她所有的星辰仙灵；\n但这里没有光，\n除了从天而降、随微风飘送、\n穿过青翠的幽暗和蜿蜒的苔径的光。\n\n\n我看不见脚边是什么花，\n也看不见枝头低垂着什么柔和的芬芳，\n但在芳香的黑暗里，我猜想着每一种甜美，\n那是应时的月份赐予\n草地、灌木丛和野生果树的；\n白色的山楂，田园的野蔷薇；\n迅速凋零、被叶子遮掩的紫罗兰；\n还有五月中旬的长女，\n将要开放的麝香玫瑰，满含露珠的美酒，\n夏夜里蚊蝇嗡嗡出没之处。\n\n\n我在黑暗中倾听；有许多次\n我几乎爱上了安逸的死亡，\n用许多沉思的诗句轻柔地呼唤他，\n求他把我的气息轻轻带入空中；\n如今似乎比以往更富有诗意地死去，\n在午夜无痛地停止呼吸，\n而你正倾吐你的灵魂，\n如此狂喜！\n你仍将歌唱，而我的耳朵却徒然——\n对你的崇高安魂曲化作一片泥土。\n\n\n你生来不是为死，不朽的鸟！\n没有饥饿的世代能践踏你；\n我在这匆匆之夜听见的声音，曾被听见\n在远古，被皇帝和小丑：\n也许正是同一支歌，曾找到路径\n穿过路得忧伤的心，那时她思乡\n站在异乡的麦田里流泪；\n同一支歌常常\n迷住神奇的窗扉，向泡沫\n和险恶的海面开启，在那被遗弃的仙境。\n\n\n被遗弃！这个词就像一声钟\n把我从你身边敲回孤独的自我！\n别了！幻想不能欺骗得如此巧妙，\n尽管她素有欺骗小精灵之名。\n别了！别了！你哀怨的颂歌渐渐远去\n越过近处的草地，跨过静静的小溪，\n攀上山坡；此刻已深深埋葬\n在下一个山谷的林地：\n这是幻象，还是醒着的梦？\n音乐消逝了：——我是醒着，还是睡着？',
       1819, '颂诗',
       '在夜莺的歌声中忘我，感叹人生痛苦与艺术永恒，是济慈颂诗的代表作。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '夜莺颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '秋颂',
       '雾气弥漫、果实醇熟的季节，\n与催熟万物的太阳亲密为伴；\n同他密谋如何以果实缀满\n绕着茅檐生长的藤蔓，\n让苔藓覆盖的村舍果树为苹果弯枝，\n让每一种果实熟透到核；\n让葫芦胀大，让榛子壳\n裹满甜美的果仁；让更多、更晚的\n花朵为蜜蜂含苞绽放，\n直到它们以为暖日永不会终结，\n因为夏天已把蜂巢填得黏稠满溢。\n\nII\n谁不曾常常见你置身你的丰藏之中？\n有时，谁若向远方寻觅，便会发现\n你闲散地坐在谷仓的地板上，\n扬谷的风轻轻托起你的秀发；\n或睡在收割了一半的田垄上，\n被罂粟的香气熏得昏昏欲睡，而你的镰刀\n放过下一行庄稼和其中缠绕的花朵：\n有时你像拾穗人一样\n顶着沉甸甸的头稳稳跨过小溪；\n或守在榨苹果机旁，神情耐心，\n一小时又一小时地看最后的汁液滴落。\n\nIII\n春天的歌在哪里？唉，它们在哪里？\n别想它们了，你也有你的音乐——\n当条状云霞为柔和消逝的白昼添彩，\n以玫瑰色染遍麦茬地的平原；\n于是小蚊蚋在哀婉的合唱中悲鸣，\n在河畔的柳树间，随风高飞\n或沉落，随轻风起伏生死；\n成年的羔羊在山边高声咩叫；\n篱畔蟋蟀歌唱；此刻以轻柔的高音\n红腹知更鸟在园圃里啼啭；\n聚拢的燕子在天空中呢喃。',
       1819, '颂诗',
       '以成熟、丰盈与将逝三层写秋，意象醇美，被誉为济慈最完美的颂诗。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '秋颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '希腊古瓮颂',
       '你这仍然未被劫夺的宁静的新娘，\n你是沉默与缓慢时光的养女，\n林间的史家，你能这样讲述\n一个繁花的故事，比我们的诗韵更甜美：\n什么样的绿叶镶边的传说萦绕在你的形体上，\n关于神灵或凡人，或两者皆有，\n在坦佩谷或阿卡迪亚的山谷里？\n这些人或神是谁？这些不情愿的少女是谁？\n何等疯狂的追逐？何等挣扎的逃脱？\n什么样的笛子与手鼓？何等狂野的狂喜？\n\n听得见的旋律甜美，但听不见的\n更甜美；所以，温柔的笛子，继续吹奏吧；\n不是吹给感官的耳朵，而是更亲切地，\n向心灵吹奏无音的曲调：\n英俊的青年，在树下，你无法离开\n你的歌，那些树也永远不会光秃；\n大胆的恋人，你永远、永远无法亲吻，\n虽然已接近目标——但不要悲伤；\n她不会衰老，虽然你未能享到幸福，\n你将永远爱着，而她也永远美丽！\n\n啊，幸福的、幸福的枝条！你们不会落下\n你们的叶子，也永远不会向春天告别；\n还有幸福的吹笛人，不知疲倦，\n永远吹奏永远新鲜的歌；\n更幸福的爱！更幸福、更幸福的爱！\n永远温暖，永远等待享用，\n永远呼吸急促，永远年轻；\n远远高于一切呼吸着的人间激情，\n那激情留下悲伤满溢而腻烦的心，\n灼热的额头，和干渴的舌。\n\n这些人是谁，前来献祭？\n向哪座绿色的祭坛，啊，神秘的祭司，\n你牵着那头向天空哞叫的小母牛，\n她丝缎般的两胁挂满花环？\n哪一座河边或海畔的小镇，\n或依山而建、有着宁静城堡的小镇，\n在这个虔诚的清晨空无一人？\n小镇啊，你的街道将永远\n寂静无声；没有一个灵魂能回来\n诉说你的荒凉。\n\n啊，阿提卡的器形！美好的姿态！上面饰满\n大理石雕刻的男女，\n还有森林的枝条与被踏过的野草；\n你，沉默的形体，像永恒一样\n逗弄我们超脱思想：冰冷的田园诗！\n当衰老将这一代人耗尽，\n你仍将留存，在别的忧伤之中，\n作为人类的朋友，对他们说：\n“美即是真，真即是美——这就是\n你们在世间所知的一切，也是你们需要知道的一切。”',
       1819, '颂诗',
       '凝视古瓮上的画面思考艺术与时间，末句“美即是真，真即是美”广为传诵。',
       poet_id
FROM poet WHERE name = '济慈'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '希腊古瓮颂');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '她走在美的光彩中',
       '她走在美的光彩中，像夜晚\n无云的夜空，繁星满天；\n明与暗最完美的一切\n都汇聚在她的容颜与双眸：\n融化成那柔和的光辉\n那是上苍不肯给白昼的浮华之光。\n\n多一分暗影，少一道光芒，\n都会减损那不可名状的美\n那美在每一缕乌黑的发丝间波动，\n或柔和地照亮她的面庞；\n在那里，恬静甜美的思绪倾诉着，\n那栖居之所多么纯洁，多么珍贵。\n\n在那脸颊上，在那眉宇间，\n如此温柔，如此安详，却意味深长，\n那动人的微笑，那焕发的容光，\n都在诉说在善良中度过的时光，\n一颗与世间万物安然相处的心灵，\n一颗爱得纯真的心！',
       1814, '抒情诗',
       '写女子外在与内心的和谐之美，如星辰与晴空相映，清丽而庄重。',
       poet_id
FROM poet WHERE name = '拜伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '她走在美的光彩中');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '昔日依依别',
       '当我们两人分别\n在沉默与泪水里，\n半碎了心\n将分离多年，\n你的脸颊苍白而冰冷，\n你的吻更冷；\n那一刻真的预示了\n今日的悲伤。\n\n清晨的露珠\n冷冷沉落在我额头——\n那感觉像是警告\n警告我此刻的感受。\n你的誓言已全破碎，\n你的声名轻如尘埃：\n我听见有人提起你的名字，\n也分担那份羞耻。\n\n他们在我面前念起你，\n如丧钟敲在我耳边；\n一阵战栗掠过全身——\n你为何曾如此珍贵？\n他们不知道我认识你，\n谁又太了解你：——\n我将长久、长久地悔恨你，\n太深，无法言说。\n\n我们曾秘密相会——\n我沉默地悲伤。\n你的心竟能忘怀，\n你的灵魂竟能欺骗。\n倘若我与你重逢\n在多年以后，\n我该怎样问候你？——\n以沉默和泪水。',
       1816, '抒情诗',
       '写别后重逢的隐痛与怀念，语简而情伤，余味不尽。',
       poet_id
FROM poet WHERE name = '拜伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '昔日依依别');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我孤独地漫游，像一朵云',
       '我孤独地漫游，像一朵云\n高高飘浮在山谷与山丘之上，\n忽然间我看见一群，\n一大片金黄色的水仙；\n在湖畔，在树下，\n在微风中摇曳起舞。\n\n连绵如闪耀的繁星\n在银河上闪烁，\n它们伸向无边无际的远方\n沿着海湾的边缘：\n我一眼望见上万朵，\n快活地摇着头舞蹈。\n\n湖波在它们身旁起舞，但它们\n比波光闪闪的绿叶更欢快；\n诗人怎能不心花怒放，\n有这样的欢乐伙伴！\n我凝视着——又凝视着——却未曾想到\n这番景象给了我怎样的财富：\n\n因为常常，当我卧在沙发里\n心境空茫或若有所思，\n它们便闪现在那内心的眼睛，\n那是孤独中的至福；\n于是我的心充满喜悦，\n与水仙一起起舞。',
       1807, '抒情诗',
       '以水仙花海写孤独中的欢欣，强调自然对心灵的抚慰，是湖畔派代表作。',
       poet_id
FROM poet WHERE name = '华兹华斯'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我孤独地漫游，像一朵云');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '因为我不能停步等候死神',
       '因为我不能停步等候死神，\n他便殷勤地停下来等我；\n马车里只有我们两人\n还有永生。\n\n我们缓缓前行，他不慌不忙，\n我也放下了\n我的劳作，我的闲暇，\n以回报他的彬彬有礼。\n\n我们经过孩子们嬉戏的学校，\n他们的功课几乎还未做完；\n我们经过笔直凝望的谷田，\n我们经过沉落的夕阳。\n\n我们在一座房屋前停下，它像是\n地面上隆起的一个土包；\n屋顶几乎看不见，\n屋檐只是一座土丘。\n\n从那时起已过了几个世纪，但每一天\n都比那一天感觉更短\n那一天我才初次猜到马头\n正朝着永恒的方向。',
       NULL, '抒情诗',
       '以死神驾车相迎的奇想写死亡与永恒，从容而神秘，是狄金森最著名的诗篇之一。',
       poet_id
FROM poet WHERE name = '狄金森'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '因为我不能停步等候死神');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '希望是长着羽毛的东西',
       '希望是长着羽毛的东西\n它栖息在灵魂里，\n唱着没有词的曲调，\n永远不会停歇，\n\n在狂风中歌声最甜美；\n而那能令小鸟窘迫的\n风暴必定十分猛烈，\n那小鸟曾温暖过多少人心。\n\n我在最寒冷的土地上听过它，\n在最陌生的海上听过它；\n然而，即使在绝境之中\n它也从未向我索求一点碎屑。',
       NULL, '抒情诗',
       '以小鸟比喻希望，风雨中仍歌唱不息，语言简练而温暖。',
       poet_id
FROM poet WHERE name = '狄金森'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '希望是长着羽毛的东西');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '安娜贝尔·李',
       '那是很多很多年以前，\n在海边的一个王国里，\n那里住着一位少女，你也许知道\n她的名字叫安娜贝尔·李；\n这位少女活着别无他念\n只想爱我，并被我所爱。\n\n我那时是个孩子，她也是个孩子，\n在这海边的王国里：\n但我们相爱，那爱超越了一般的情爱——\n我和我的安娜贝尔·李；\n那爱就连天上的带翼六翼天使\n也嫉妒她和我。\n\n也正是因为这个缘故，很久以前，\n在这海边的王国里，\n一阵风从云中吹来，冻僵了\n我美丽的安娜贝尔·李；\n于是她出身高贵的亲族前来\n把她从我身边带走，\n将她关进一座坟墓\n在这海边的王国里。\n\n天使们在天上远没有那么快乐，\n开始嫉妒她和我——\n是的！——那就是原因（众人都知道，\n在这海边的王国里）\n夜里风从云中吹来，\n冻僵并杀死了我的安娜贝尔·李。\n\n但我们的爱远比其他人的爱更坚强\n比那些比我们年长的人的爱——\n比许多远比我们智慧的人的爱——\n无论天上的天使，\n还是海底的魔鬼，\n都永远不能把我的灵魂从\n美丽的安娜贝尔·李的灵魂分离。\n\n因为月亮每次照耀，都带给我关于\n美丽的安娜贝尔·李的梦；\n星星每次升起，我都看见\n美丽的安娜贝尔·李那双明亮的眼睛；\n于是，整夜我躺在\n我亲爱的、亲爱的、我的生命与新娘身旁，\n在海边的那座坟墓里——\n在海畔的那座墓中。',
       1849, '抒情诗',
       '写海畔王国里一段至死不渝的爱情，以谣曲般的节奏反复咏叹。',
       poet_id
FROM poet WHERE name = '爱伦·坡'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '安娜贝尔·李');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '致海伦',
       '海伦，你的美之于我\n如同古老尼西亚的帆船，\n它们轻柔地越过芬芳的海面，\n载着疲惫、饱经风霜的游子\n回到他故乡的岸。\n\n我早已惯于在绝望的海上漂泊，\n你的风信子般的秀发，你古典的面庞，\n你仙女般的神态，将我带回了故乡\n带回希腊的光荣，\n带回罗马的壮丽。\n\n看哪！在那明亮的窗龛中，\n我看见你如雕像般伫立，\n玛瑙的灯盏握在你手里！\n啊，普赛克，你来自那\n圣地！',
       1831, '抒情诗',
       '以古希腊海伦与故乡的意象写美与乡愁，音韵优美，是坡的早期名作。',
       poet_id
FROM poet WHERE name = '爱伦·坡'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '致海伦');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '海外乡思',
       '啊，要是此刻身在英格兰\n此刻那里正是四月，\n无论谁在英格兰醒来\n某个清晨，都会不知不觉地看见，\n最低的枝条和灌木丛，\n绕着榆树的树干已长出嫩叶，\n而苍头燕雀在果园的枝头歌唱\n在英格兰——此刻！\n\n四月过后，五月接着来临，\n白喉莺筑巢，所有的燕子都来了！\n听哪，篱边的梨树开满了花，\n它向田野倾斜，把花朵和露珠\n撒在苜蓿上——在弯曲的枝梢边——\n那是机灵的画眉；它把每支歌重唱两遍，\n免得你以为它再也无法重获\n那初次美妙随意的狂喜！\n虽然田野因白霜显得粗粝苍凉，\n一切都将欢快起来，当正午重新唤醒\n金凤花，那是小孩子们的天赐\n——远比这俗艳的瓜花明亮！',
       1845, '抒情诗',
       '身在异乡怀念英国四月与五月，以画眉与丁香寄寓乡愁，清新自然。',
       poet_id
FROM poet WHERE name = '勃朗宁'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '海外乡思');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '当你老了',
       '当你老了，白发苍苍，睡意沉沉，\n在炉火旁打盹，请取下这本书，\n慢慢读，回想你昔日柔和的目光\n以及它们深深的影翳；\n\n多少人爱过你青春欢畅的时刻，\n爱过你的美貌，无论假意还是真情，\n但只有一个人爱你朝圣者的灵魂，\n爱你衰老的脸上痛苦的皱纹；\n\n你弯下身子，在通红的炉火旁，\n略带伤感地低语：爱怎样逃走，\n怎样在头顶的群山上徘徊，\n把脸藏进繁星中间。',
       1892, '抒情诗',
       '以炉火旁的白发与青春的爱慕者对比，写刻骨深情，是叶芝最广为传诵的爱情诗。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '当你老了');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '茵尼斯弗利岛',
       '我要起身走了，去茵尼斯弗利岛，\n在那里建一座小木屋，用泥土和枝条：\n我要种下九垄豆荚，养一箱蜜蜂，\n独自住在蜂声嗡嗡的林间空地。\n\n我在那里会得到一份安宁，安宁缓缓滴落，\n从清晨的薄雾滴落到蟋蟀歌唱的地方；\n那里的午夜一片微光，正午是一片紫霞，\n黄昏则满布红雀的翅膀。\n\n我要起身走了，因为无论昼夜\n我都听见湖水轻轻拍打着岸边；\n当我站在路旁，或站在灰色的人行道上，\n我在心灵深处听见那声音。',
       1890, '抒情诗',
       '以对湖心小岛的想象寄寓对都市生活的疏离与归隐之愿，音韵悠扬。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '茵尼斯弗利岛');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '二次降临',
       '旋转又旋转，在逐渐扩大的螺旋中\n猎鹰听不见驯鹰人的声音；\n万物崩离；中心难以维系；\n唯有混乱倾泻到世间，\n血污般的潮水漫溢，到处\n纯真的仪式被淹没；\n最好的人毫无信念，而最坏的人\n却充满炽烈的狂热。\n\n必定有某种启示即将来临；\n必定有第二次降临即将来临。\n第二次降临！这话刚出口，\n一个来自世界灵魂的巨大影像\n便扰乱我的视线：一片荒芜的沙地；\n一个狮身人面的形体，\n目光空洞而冷酷如太阳，\n正缓缓移动它的腰腿，而它周围\n愤怒的沙漠鸟群投下盘旋的影子。\n黑暗再次落下，但如今我知道\n那二十个世纪的石化沉睡\n被一个摇晃的摇篮搅成了噩梦，\n而什么样的粗野巨兽，它的时刻终于到来，\n正拖着沉重的步伐走向伯利恒，等待降生？\n\n第二次降临\n旋转又旋转，在逐渐扩大的螺旋中\n猎鹰听不见驯鹰人的声音；\n万物崩离；中心难以维系；\n唯有混乱倾泻到世间，\n血污般的潮水漫溢，到处\n纯真的仪式被淹没；\n最好的人毫无信念，而最坏的人\n却充满炽烈的狂热。\n\n必定有某种启示即将来临；\n必定有第二次降临即将来临。\n第二次降临！这话刚出口，\n一个来自世界灵魂的巨大影像\n便扰乱我的视线：一片荒芜的沙地；\n一个狮身人面的形体，\n目光空洞而冷酷如太阳，\n正缓缓移动它的腰腿，而它周围\n愤怒的沙漠鸟群投下盘旋的影子。\n黑暗再次落下，但如今我知道\n那二十个世纪的石化沉睡\n被一个摇晃的摇篮搅成了噩梦，\n而什么样的粗野巨兽，它的时刻终于到来，\n正拖着沉重的步伐走向伯利恒，等待降生？',
       1920, '抒情诗',
       '以“猎鹰不再听从驯鹰者”写秩序崩解与新时代降临的危机感，意象奇警。',
       poet_id
FROM poet WHERE name = '叶芝'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '二次降临');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '未选择的路',
       '黄色的树林里分出两条路，\n可惜我不能同时去涉足，\n身为一名旅人，我久久伫立\n极目望向其中一条的尽头\n直到它消失在丛林的深处；\n\n然后我选了另一条，它同样美丽，\n也许更有理由选择它，\n因为它青草茂盛，少有人踏；\n虽说如此，走过那里的行人\n实际上把它们踩得差不多；\n\n那天清晨两条路都铺满落叶，\n还没有脚步把落叶踩黑。\n啊，我把第一条路留给了另一天！\n可我知道路会一条接一条地延伸，\n我怀疑自己是否还能回来。\n\n我将带着一声叹息讲述这件事\n在很久很久以后的某个地方：\n树林里分出两条路，而我——\n我选了人迹更少的那一条，\n从此一切都不一样了。',
       1916, '抒情诗',
       '以林中岔路喻人生选择，末句“我选择了人迹更少的一条”常被引用。',
       poet_id
FROM poet WHERE name = '弗罗斯特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '未选择的路');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '雪夜林畔小驻',
       '我想我知道这片树林归谁所有。\n他的家却在村庄里头；\n他不会看见我停在这里\n观赏他的树林落满白雪。\n\n我的小马一定觉得奇怪\n停在没有农舍的野外\n在树林和冰封的湖之间\n一年中最黑暗的夜晚。\n\n它摇响颈上的铃铛\n询问是否出了什么差错。\n唯一其他的声响是\n轻风和绒毛般雪片的拂落。\n\n树林可爱、幽暗而深沉。\n但我还有诺言要遵守，\n还要走很远的路才能安睡，\n还要走很远的路才能安睡。',
       1923, '抒情诗',
       '写雪夜林中驻足，末节反复的“还有未走完的路”余韵深长。',
       poet_id
FROM poet WHERE name = '弗罗斯特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '雪夜林畔小驻');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '在地铁车站',
       '人群中这些面孔的显现；\n潮湿的黑色枝条上的花瓣。',
       1913, '自由诗',
       '以“花瓣”喻人群中湿润的面孔，两句即成典范的意象派诗。',
       poet_id
FROM poet WHERE name = '庞德'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '在地铁车站');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT 'J·阿尔弗瑞德·普鲁弗洛克的情歌',
       '那我们走吧，你和我，\n当黄昏铺展在天际\n像手术台上被麻醉的病人；\n我们走吧，穿过某些半荒凉的街道，\n那喃喃低语的退避之所\n是无眠之夜在一夜廉价旅馆\n和铺着木屑、堆着牡蛎壳的小饭馆里：\n街道像一场冗长乏味的争论那样延伸\n带着阴险的意图\n要把你引向一个压倒一切的问题……\n\n啊，不要问：“那是什么？”\n让我们走吧，去做我们的拜访。\n\n在客厅里女人们来来去去\n谈论着米开朗琪罗。\n\n黄色的雾在窗玻璃上蹭着背，\n黄色的烟在窗玻璃上蹭着嘴鼻，\n把舌头舔进黄昏的角落，\n流连在阴沟的水洼上，\n让自己的背上落下烟囱飘下的煤灰，\n从平台上滑过，突然一跃，\n看见这是一个柔和的十月之夜，\n便在房屋周围蜷绕一圈，睡着了。\n\n确实，会有时间\n给黄色的烟沿街滑行，\n在窗玻璃上蹭着背；\n会有时间，会有时间\n准备一张脸去面对你遇见的面孔；\n会有时间去谋杀和创造，\n也有时间给那些手的一切工作与日子\n它们把一个问题提起又放到你的盘子里；\n你有时间，我也有时间，\n\n还有时间做一百次犹豫，\n做一百个幻象与修改，\n在吃一片吐司、喝一杯茶之前。\n\n在客厅里女人们来来去去\n谈论着米开朗琪罗。\n\n确实，会有时间\n去思忖：“我敢吗？”“我敢吗？”\n有时间转身走下楼梯，\n头顶中间露出一块秃斑——\n（他们会说：“他的头发多么稀疏啊！”）\n我的晨礼服，我的衣领紧紧地托到下巴，\n我的领带华丽而端庄，却只用一枚简朴的别针固定——\n（他们会说：“可是他的胳膊和腿多么细啊！”）\n我敢吗\n扰动这个宇宙？\n一分钟里总有时间\n去做决定与修改，而一分钟又会把它们推翻。\n\n因为我已经认识他们，全都认识：\n认识那些傍晚、早晨、下午，\n\n我曾用咖啡勺量尽我的一生；\n我认识那些声音，随着渐渐消逝的调子消逝\n在来自更远房间的音乐之下。\n那么我该如何冒昧？\n\n我也认识那些眼睛，全都认识——\n那些眼睛用一句公式化的话把你钉住，\n而当我被公式化，摊在别针上，\n当我被钉在墙上扭动，\n那么我该如何开始\n吐出我所有日子的烟蒂与方式？\n我又该如何冒昧？\n\n我也认识那些手臂，全都认识——\n那些戴着手镯、白皙而裸露的手臂\n（但在灯光下，覆着淡褐色的细毛！）\n是裙子上的香水\n使我如此离题吗？\n那些手臂搁在桌上，或裹在披肩里。\n那么我该冒昧吗？\n我又该如何开始？\n\n****\n\n我该说，我在黄昏时分穿过狭窄的街道\n\n看见从寂寞男人烟斗里升起的烟\n他们穿着衬衫，探身窗外？……\n\n我本该是一双破旧的蟹钳\n匆匆爬过寂静海底的地面。\n\n****\n\n而下午、傍晚，睡得多么安宁！\n被长长的手指抚平，\n睡着……疲倦了……或者它在装病，\n摊在地板上，就在这里，你和我身旁。\n我该不该，在茶、蛋糕和冰淇淋之后，\n有力量把这一刻推向危机的顶点？\n虽然我哭泣过、禁食过、哭泣过、祈祷过，\n虽然我看见我的头（略微秃顶）被端在盘子里，\n我不是先知——这里也没有什么了不起；\n我看见我的伟大时刻闪烁不定，\n我看见那永恒的门房拿着我的外套窃笑，\n简而言之，我害怕了。\n\n而这一切究竟是否值得，\n在茶杯、果酱和茶之后，\n\n在瓷器之间，在关于你和我的闲谈之间，\n是否值得，\n用一个微笑把这件事一口咬定，\n把宇宙捏成一个球\n把它滚向某个压倒一切的问题，\n说：“我是拉撒路，从死人中回来，\n回来告诉你们一切，我将告诉你们一切”——\n如果有一人，在头边摆好枕头，\n却说：“那完全不是我的意思；\n那完全不是。”\n\n而这一切究竟是否值得，\n是否值得，\n在日落、庭院和洒过水的街道之后，\n在小说之后，在茶杯之后，在拖过地板的裙裾之后——\n还有这个，以及更多更多？——\n根本无法说出我究竟是什么意思！\n但仿佛一盏魔灯把神经投成屏幕上的图案：\n是否值得\n如果有人，摆好枕头或甩掉披肩，\n转向窗户，说道：\n“那完全不是，\n那完全不是我的意思。”\n\n****\n\n不！我不是哈姆雷特王子，也无意做；\n我是一个侍从贵族，一个派得上用场的人\n去为仪仗添彩，启动一两场戏，\n给王子出主意；毫无疑问，一个好用的工具，\n恭顺，乐于效力，\n精明、谨慎、一丝不苟；\n满口高论，却有些迟钝；\n有时确实近乎可笑——\n有时几乎是一个丑角。\n\n我老了……我老了……\n我要把裤腿卷起来。\n\n我要把头发中分到后面吗？我敢吃一个桃子吗？\n我要穿上白色法兰绒裤，在海滩上散步。\n我听见美人鱼彼此歌唱。\n\n我想她们不会为我歌唱。\n\n我看见她们乘着波浪向海而去\n梳理着被风吹回的波浪的白发\n当风把海水吹得黑白相间。\n\n我们在海的厅堂中流连\n身边是戴着红褐海草花环的海之少女\n直到人的声音把我们唤醒，我们便沉没。',
       1915, '抒情诗',
       '以内心独白写都市知识分子的犹疑与倦怠，开现代主义诗歌先声。',
       poet_id
FROM poet WHERE name = '艾略特'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = 'J·阿尔弗瑞德·普鲁弗洛克的情歌');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '啊，船长，我的船长！',
       '啊，船长！我的船长！我们可怕的航程已经结束，\n船已安然渡过一切风浪，我们追求的目标已经赢得，\n港口近了，钟声我听见了，人群在欢呼，\n无数目光追随着平稳的龙骨，那威严而勇敢的船；\n可是，啊，心！心！心！\n啊，那滴落的红色血滴，\n甲板上躺着我的船长，\n冰冷地倒下了，死去了。\n\n啊，船长！我的船长！起来吧，听听这钟声；\n起来吧——旗帜为你飘扬——号角为你吹响，\n花束与缀着缎带的花环为你——人群涌向岸边为你，\n他们为你欢呼，摇晃的人群，热切的脸庞转向这里；\n这里，船长！亲爱的父亲！\n让我的手臂托着你的头！\n这一定是一场梦，在甲板上\n你冰冷地倒下，死去了。\n\n我的船长没有回答，他的嘴唇苍白而寂静，\n我的父亲没有感觉到我的手臂，他没有脉搏也没有意志，\n船已安全停泊，航程已经结束，\n从可怕的航行中，胜利的船载着赢得的成果归来；\n欢呼吧，海岸，鸣响吧，钟声！\n而我，迈着悲哀的脚步，\n走在甲板上，我的船长躺着的地方，\n冰冷地倒下，死去了。',
       1865, '抒情诗',
       '悼念林肯遇刺，以船长与航船喻国家与领袖，悲恸而庄重。',
       poet_id
FROM poet WHERE name = '惠特曼'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '啊，船长，我的船长！');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '尤利西斯',
       '无甚益处：一个闲散的国王，\n在这寂静的炉边，在这些荒芜的山岩间，\n配着年迈的妻子，我分配并施舍\n不均的法律给一个野蛮的种族，\n他们囤积、睡觉、进食，却不知道我。\n我无法停止旅行：我要饮尽\n生命之杯直到残渣：所有时光我都尽情\n享受过，也大大地承受过，无论与那些\n爱我的人一起，还是独自一人；在岸上，也在\n疾驰的雨云中，当雨宿星团\n搅扰昏暗的海面：我成了一个名字；\n因为我总怀着饥渴的心漫游，\n我见过、知道了很多；人类的城邦\n与风俗、气候、议会、政府，\n\n我自己也不遑多让，受到他们所有人的尊敬；\n与我的同侪共饮战斗的欢欣，\n在风声呼啸的特洛伊平原的远方。\n我是我所遇到的一切的一部分；\n然而所有经验不过是一座拱门，穿过它\n那未曾游历的世界在闪光，它的边缘\n在我前行时永远、永远地消逝。\n停滞下来，就此终结，是多么沉闷，\n不生锈蒙尘，不在使用中发光！\n仿佛呼吸就是生命。生命叠着生命\n也实在太少，而属于我的那一个\n所剩无几：但每一小时都从那\n永恒的寂静中被夺回，多出一点，\n成为新事物的带来者；若只是为了\n三个太阳就贮存、囤积自己，那真是卑劣，\n而这灰白的精神，怀着渴望，\n要追随知识，像一颗下沉的星，\n越过人类思想的极限。\n这是我的儿子，我自己的忒勒马科斯，\n我把权杖与岛屿留给他——\n我深爱他，他明达事理，足以完成\n这项劳役，以缓慢的谨慎使\n\n粗野的百姓变得温顺，并通过温和的步骤\n使他们臣服于有用与良善。\n他最为无瑕，专注于\n日常职责的范围，体面地不辱\n温情的职务，并在我离去后\n向我家的守护神献上\n应得的敬奉。他做他的事，我做我的。\n港口就在那里：船儿鼓起风帆：\n黑暗广阔的海面阴沉沉的。我的水手们，\n那些与我一同辛劳、工作、思考的灵魂——\n你们总是以欢跃的欢迎迎接\n雷霆与阳光，并以自由的心\n自由的头额相抗——你我都老了；\n老年仍有它的荣誉与辛劳；\n死亡终结一切：但在终点之前，\n也许还能做一件高尚的事业，\n不辱与神灵搏斗过的人。\n岩石上灯光开始闪烁：\n漫长的白昼将尽：缓慢的月亮升起：深海\n带着许多声音在四周呻吟。来吧，朋友们，\n去寻求一个更新的世界，为时未晚。\n推船离岸，坐好，整齐地划开\n\n喧响的波浪；因为我的决心是\n驶过日落之外，以及所有西方星辰\n沐浴之处，直到我死去。\n也许海湾会把我们吞没：\n也许我们会抵达极乐群岛，\n并看见我们所认识的伟大的阿喀琉斯。\n虽然失去很多，仍留存很多；虽然\n我们不再是昔日那种能撼动\n天地之力；我们仍是那样，我们就是：\n同等气质的英雄之心，\n被时间与命运削弱，但意志坚强，\n去奋斗，去探索，去发现，永不屈服。',
       1842, '戏剧独白',
       '借奥德修斯的独白写永不停歇的探索精神，“去奋斗、去探索、去发现，永不屈服”。',
       poet_id
FROM poet WHERE name = '丁尼生'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '尤利西斯');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '多佛海滩',
       '今夜大海平静。\n潮水正满，月光美丽地\n照在海峡上；对岸法国海岸的灯光\n闪着光，又消失了；英格兰的悬崖矗立，\n在宁静的海湾外，微茫而辽阔。\n到窗边来吧，夜气多么甜美！\n只是，从那长长的浪花线\n在海面与月光漂白的沙岸相接之处，\n听！你听见那粗粝的轰鸣\n是卵石，浪潮把它们退去，又抛起，\n在潮水回涌时，抛上高高的海滩，\n开始，又停止，然后再开始，\n带着缓慢颤抖的节拍，把\n永恒的哀音带了进来。\n\n索福克勒斯很久以前\n在爱琴海上听到过它，它使他心中\n想到人类苦难的\n浑浊的潮起潮落：我们\n也在这声音里找到一个念头，\n在这遥远的北方海滨听着它。\n\n信仰之海\n也曾有过满潮，环抱着大地之岸\n如一条明亮腰带的褶裥，收拢着。\n但如今我只听见\n它那忧郁、悠长、退去的咆哮，\n退缩着，随着\n夜风的呼吸，退向世界那阴郁荒凉的\n边缘和裸露的砾石滩。\n\n啊，爱人，让我们彼此\n忠诚吧！因为这世界看似\n躺在我们面前，如一片梦幻之邦，\n如此多姿，如此美丽，如此新奇，\n其实并没有欢乐，没有爱，没有光明，\n没有笃定，没有和平，也没有痛苦的救赎；\n而我们在这里，如同在昏暗的平原上，\n被混乱的恐惧、争斗与逃窜的警报席卷，\n愚昧的军队在夜里交锋。',
       1867, '抒情诗',
       '以夜色中的海浪写信仰的退潮，抒发维多利亚时代的忧思与对爱人的呼唤。',
       poet_id
FROM poet WHERE name = '阿诺德'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '多佛海滩');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '忽必烈汗',
       '在大都，忽必烈汗\n下令建造一座富丽的逍遥宫：\n在那里，圣河阿尔弗\n流经人类无法测量的洞穴\n注入不见天日的海洋。\n于是五英里见方的肥沃土地\n被城墙与塔楼环绕；\n\n这里有波光蜿蜒的花园，\n许多芬芳的树木在此开花；\n这里有古老如山的森林，\n圈出一片片阳光明媚的绿地。\n\n但啊，那深邃浪漫的裂谷，斜斜地\n顺着青翠的山坡，穿过雪松林！\n一处蛮荒之地！神圣而迷魅，\n仿佛在残月之下曾有\n女子为她的恶魔情人哀号出没！\n从这裂谷中，翻腾着不息的骚动，\n仿佛大地在急促而沉重地喘息，\n一股强大的泉水时时喷涌：\n在它迅疾而时断时续的迸发中，\n巨大的碎片像冰雹般弹跳，\n又像连枷下飞溅的谷壳：\n在这些起舞的岩石间，它一次又一次\n时时抛起圣河。\n\n圣河蜿蜒五英里，曲折前行，\n穿过树林与山谷，\n然后到达人类无法测量的洞穴，\n喧腾地沉入无生命的海洋：\n在这喧腾之中，忽必烈从远处听见\n祖先的声音预言着战争！\n\n逍遥宫的影子\n漂浮在水波中央；\n在那里可以听见\n泉水与洞穴交织的乐声。\n这是罕见的匠心奇迹，\n一座阳光灿烂的逍遥宫，带着冰做的洞穴！\n\n一位手持扬琴的少女\n我曾在幻象中见过：\n她是一位阿比西尼亚少女\n她弹着扬琴，\n\n歌唱着阿博拉山。\n但愿我能在心中重新唤起\n她的交响与歌声，\n那会带给我如此深沉的欢欣，\n以至我以响亮而悠长的音乐，\n在空中建造那座宫殿，\n那阳光灿烂的宫殿！那些冰做的洞穴！\n所有听见的人都将看见它们在那里，\n所有人都会喊：当心！当心！\n他闪烁的眼睛，他飘扬的头发！\n围着他绕行三圈，\n怀着神圣的敬畏闭上眼睛：\n因为他曾以甘露为食，\n也曾饮下天堂的乳汁。',
       1816, '抒情诗',
       '以瑰丽梦境般的意象写汗国行宫与乐土，是浪漫主义想象力的典范。',
       poet_id
FROM poet WHERE name = '柯勒律治'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '忽必烈汗');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '吉檀迦利·第35首',
       '那里心灵无所畏惧，头颅高高昂起；\n那里知识是自由的；\n那里世界没有被狭隘的家园之墙分割成碎片；\n那里话语出自真理的深处；\n那里不懈的努力向完美伸展双臂；\n那里理性的清泉没有迷失在僵死习俗的荒沙中；\n那里心灵被你引向日益宽广的思想与行动——\n进入那自由的天国吧，我的天父，让我的祖国醒来。',
       1912, '散文诗',
       '以“心灵无畏、知识自由”的理想国度祈求祖国觉醒，曾激励印度独立运动。',
       poet_id
FROM poet WHERE name = '泰戈尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '吉檀迦利·第35首');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '信天翁',
       '常常，为了消遣，船员们\n捉来信天翁，这些辽阔海面上的大鸟，\n它们懒洋洋地伴着航船，\n随船滑行在苦涩的深渊之上。\n\n人们刚把它们放在甲板上，\n这些碧空的王者，笨拙而羞愧，\n便可怜地垂着它们巨大的白翅\n像船桨一样拖在身旁。\n\n这长翅的旅人，多么笨拙而萎靡！\n它不久前还那样美丽，如今多么滑稽而丑陋！\n有人用烟斗逗弄它的喙，\n有人一瘸一拐地模仿那曾飞翔的残废者！\n\n诗人正像这位云中之王，\n他出入风暴，嘲笑射手；\n被放逐在大地上，置身嘲骂声中，\n他巨人的双翼却使他无法行走。',
       1859, '十四行诗',
       '以被困船板、任人戏弄的信天翁比喻被尘世放逐的诗人，是象征主义先驱之作。',
       poet_id
FROM poet WHERE name = '波德莱尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '信天翁');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '秋歌',
       '秋天的小提琴\n悠长的\n呜咽\n刺伤我的心\n带着单调的\n倦怠。\n\n一切窒息\n面色苍白，当\n钟声敲响，\n我回想起\n往昔的日子\n不禁哭泣；\n\n我便离去\n乘着恶风\n它把我吹送\n忽东忽西，\n就像那\n飘零的枯叶。',
       1866, '抒情诗',
       '以短句与叠韵写秋日的哀愁，音乐性极强，被视为象征派代表作。',
       poet_id
FROM poet WHERE name = '魏尔伦'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '秋歌');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '山谷睡人',
       '这是一个绿色的山洼，一条河在此歌唱，\n疯狂地把银色的碎布挂在\n草叶上；骄傲的山上，太阳\n照耀着：这是一个泛着光沫的小谷。\n\n一位年轻的士兵，张着嘴，光着头，\n脖颈浸在清凉的蓝绿色水芹里，\n睡着；他躺在草丛中，云朵下，\n在绿床上脸色苍白，阳光如雨洒落。\n\n双脚伸在剑兰丛中，他睡着。微笑着，\n像一个生病的孩子那样微笑，他沉入梦乡：\n大自然，请温暖地摇着他：他感到冷。\n\n芳香不再使他鼻翼颤动；\n他睡在阳光下，一只手放在胸前\n安静。他右侧肋上有两个红色的洞。',
       1870, '十四行诗',
       '以宁静绚烂的山谷景色反衬阵亡青年的死亡，不动声色而震撼人心。',
       poet_id
FROM poet WHERE name = '兰波'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '山谷睡人');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '米拉波桥',
       '米拉波桥下流淌着塞纳河\n还有我们的爱情\n是否必须把它追忆\n欢乐总在痛苦之后来临\n\n夜色降临钟声响起\n日子流逝我留在这里\n\n手牵着手让我们面对面\n当我们的手臂\n之桥下，流过\n永恒的目光，那波浪如此疲倦\n\n夜色降临钟声响起\n日子流逝我留在这里\n\n爱情流逝如这流水\n爱情流逝\n生命多么缓慢\n希望又多么激烈\n\n夜色降临钟声响起\n日子流逝我留在这里\n\n日子过去星期过去\n过去的时光\n爱情也不再回来\n米拉波桥下流淌着塞纳河\n\n夜色降临钟声响起\n日子流逝我留在这里',
       1913, '抒情诗',
       '以塞纳河水与钟声写时光流逝与爱情消逝，回环复沓，是阿波利奈尔的代表作。',
       poet_id
FROM poet WHERE name = '阿波利奈尔'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '米拉波桥');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '豹',
       '它的目光被穿行不息的栏杆\n磨得如此疲倦，以至于什么也抓不住。\n它觉得仿佛有千条栏杆，\n千条栏杆之后便没有世界。\n\n那柔软的步伐，强健而协调，\n在最微小的圈子里旋转，\n就像一个围绕中心的力的舞蹈，\n在那中心，一个巨大的意志麻木地站立着。\n\n只是偶尔，瞳孔的帷幕\n无声地掀开——。于是一幅图像进入，\n穿过四肢紧张的寂静——\n并在心中停止存在。',
       1907, '抒情诗',
       '以囚笼中豹的步态与凝视写生命力的困顿，象征意味浓厚。',
       poet_id
FROM poet WHERE name = '里尔克'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '豹');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '我曾经爱过你',
       '我曾经爱过你：爱情，也许\n在我的心灵里还没有完全熄灭；\n但愿它不会再打扰你；\n我也不愿让你有任何悲伤。\n我曾经默默地、无望地爱过你，\n时而为羞怯，时而为嫉妒所煎熬；\n我曾经那样真诚、那样温柔地爱过你，\n但愿上帝保佑你，另一个人也会像我一样爱你。',
       1829, '抒情诗',
       '以克制而深情的口吻写无望的爱，“愿另一个人也像我这样爱你”。',
       poet_id
FROM poet WHERE name = '普希金'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '我曾经爱过你');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '假如生活欺骗了你',
       '假如生活欺骗了你，\n不要悲伤，不要生气！\n在忧愁的日子里要忍耐：\n请相信，快乐的日子会来临。\n\n心儿永远向往着未来；\n现在却常是忧郁：\n一切都是瞬息，一切都将会过去；\n而那过去了的，就会成为亲切的怀念。',
       1825, '抒情诗',
       '以劝慰口吻写逆境中的希望，“一切都是瞬息，一切都将过去”。',
       poet_id
FROM poet WHERE name = '普希金'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '假如生活欺骗了你');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '帆',
       '一片孤帆泛着白光\n在蔚蓝的海雾中！……\n它在遥远的异乡寻找什么？\n它在故乡抛下了什么？……\n\n波浪嬉戏——海风呼啸，\n桅杆弯着，吱呀作响……\n唉！它不是在寻找幸福，\n也不是在逃离幸福！\n\n它下面，水光比蓝天更亮，\n它上面，阳光如金……\n而它，这不安分的帆，祈求风暴，\n仿佛在风暴中才有安宁！',
       1832, '抒情诗',
       '以孤帆在风暴中寻求安宁的意象写不安于平庸的灵魂。',
       poet_id
FROM poet WHERE name = '莱蒙托夫'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '帆');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '听我说！',
       '听我说！\n要知道，如果星星被点亮——\n那么——是有人需要它？\n那么——是有人希望它们存在？\n那么——是有人把这些小唾沫\n称作珍珠？\n于是，他撕心裂肺地\n在正午尘埃的暴风雪中，\n闯入上帝面前，\n害怕自己迟到，\n哭泣着，\n亲吻他青筋暴露的手，\n请求——\n一定要有一颗星！——\n发誓——\n他承受不了这没有星星的折磨！\n而之后\n他焦虑地行走，\n表面却平静。\n对某人说：\n“要知道，现在你没什么了吧？\n不害怕吗？\n真的吗？！”\n听我说！\n要知道，如果星星\n被点亮——\n那么——是有人需要它？\n那么——这是必要的，\n让每个夜晚\n在屋顶之上\n至少有一颗星星亮起？！',
       1914, '抒情诗',
       '以“若群星点燃，必有人需要”的呼喊，写诗人对存在意义的追寻。',
       poet_id
FROM poet WHERE name = '马雅可夫斯基'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '听我说！');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '伊萨卡岛',
       '当你启程前往伊萨卡，\n但愿你的旅途漫长，\n充满冒险，充满知识。\n莱斯特律戈涅斯人与独眼巨人，\n愤怒的波塞冬，你不必害怕，\n你路上绝不会遇到这类东西，\n只要你的思绪高远，只要一种\n高贵的感动触及你的心灵与身体。\n莱斯特律戈涅斯人与独眼巨人，\n野蛮的波塞冬，你不会遇见，\n只要你不在灵魂中携带他们，\n只要你的灵魂不把他们立在你面前。\n\n但愿你的旅途漫长。\n但愿有许多夏天的清晨，\n你怀着何等的愉悦，何等的欢喜\n驶入初次见到的港湾；\n在腓尼基的商站停下，\n购得美好的货物，\n琥珀与珊瑚、象牙与乌木，\n还有各种醉人的香料，\n尽可能丰富的醉人香料；\n造访许多埃及的城市，\n向博学的人学习，不断学习。\n\n永远把伊萨卡记在心中。\n抵达那里是你的命运。\n但不要催促旅程。\n最好让它持续很多年；\n当你年老时终于登上岛屿，\n因你在路上所得而富有，\n不要指望伊萨卡给你财富。\n\n伊萨卡给了你美丽的旅程。\n没有她，你不会踏上这条路。\n她再也没有什么可以给你了。\n\n即使你发现她贫穷，伊萨卡也没有欺骗你。\n你已变得如此智慧，拥有如此多的经验，\n想必你已明白，伊萨卡们意味着什么。',
       1911, '抒情诗',
       '以奥德修斯归乡的旅程喻人生追求，强调旅途本身的意义。',
       poet_id
FROM poet WHERE name = '卡瓦菲斯'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '伊萨卡岛');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '不畏风雨',
       '不畏雨\n不畏风\n不畏冬雪与夏日的酷暑\n拥有强健的身躯\n没有欲望\n绝不发怒\n总是静静地微笑\n一日食玄米四合\n味噌与少许蔬菜\n一切事情\n不把自己计算在内\n仔细聆听，看清明白\n然后不忘怀\n在原野松林的树荫下\n住在小小的茅草小屋\n东边若有生病的孩童\n便去照料他\n西边若有疲倦的母亲\n便去替她背起稻束\n南边若有将死之人\n便去对他说：不要害怕\n北边若有争执诉讼\n便说：算了吧，别为小事争论\n干旱时流下眼泪\n酷寒的夏天里慌张地踱步\n被大家叫做木讷的傻瓜\n不被称赞\n也不被当作麻烦\n我想成为\n那样的人',
       1931, '自由诗',
       '以朴素誓言写愿做一个坚韧、无私、与众生同甘苦的人，真挚动人。',
       poet_id
FROM poet WHERE name = '宫泽贤治'
  AND NOT EXISTS (SELECT 1 FROM poem WHERE title = '不畏风雨');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id)
SELECT '梦游人谣',
       '绿啊，我多么爱你这绿色。\n绿色的风。绿色的枝。\n船在海面上\n马在山中。\n影子缠在腰间，\n她倚着栏杆做梦，\n绿色的肌肤，绿色的头发，\n眼睛是冰冷的银色。\n绿啊，我多么爱你这绿色。\n在吉卜赛的月亮下，\n\n万物都在凝望着她\n而她却无法看见它们。\n\n*\n\n绿啊，我多么爱你这绿色。\n巨大的霜星\n伴着影子的鱼降临\n它开辟了黎明的道路。\n无花果树用枝条的砂纸\n擦着风，\n而那山，一只狡猾的猫，\n竖起它酸涩的龙舌兰。\n可是谁会来？又从何处来？……\n她仍在栏杆边，\n绿色的肌肤，绿色的头发，\n\n梦着苦涩的大海。\n——老兄，我想拿\n我的马换你的家，\n我的鞍换你的镜子，\n我的刀换你的毯子。\n老兄，我流着血而来，\n从卡布拉的港口来。\n——要是我能，小伙子，\n这笔交易就成交了。\n但如今我已不再是我，\n我的家也不再是我的家。\n——老兄，我想死去\n体面地死在我的床上。\n钢做的床，如果可以，\n铺着荷兰的床单。\n你没看见我身上的伤口吗\n从胸口一直到喉咙？\n\n——三百朵深红的玫瑰\n印在你的白衬衫上。\n你的血在渗出，散发着气味\n围绕你的腰带。\n但如今我已不再是我，\n我的家也不再是我的家。\n——至少让我上去\n到那高高的栏杆；\n——让我上去！让我\n到那绿色的栏杆，\n月亮的栏杆，\n水在那里回响。\n\n*\n\n两个老兄已经上去\n朝着高高的栏杆。\n\n留下一道血的痕迹。\n留下一道泪的痕迹。\n屋顶在颤抖——\n锡铁的小灯笼。\n一千面玻璃小手鼓\n刺痛了黎明。\n\n*\n\n绿啊，我多么爱你这绿色，\n绿色的风，绿色的枝。\n两个老兄上去了。\n长长的风，在嘴里留下\n一种奇异的味道\n胆汁、薄荷与罗勒。\n老兄！告诉我，她在哪里，\n你苦涩的姑娘在哪里？\n\n她等了你多少次！\n她多少次等待着你\n清新的脸庞，乌黑的头发，\n在这绿色的栏杆边！\n\n*\n\n在水池的面上\n吉卜赛姑娘在摇荡。\n绿色的肌肤，绿色的头发，\n眼睛是冰冷的银色。\n一根月亮的冰柱\n把她托在水面上。\n夜晚变得亲昵\n像一座小广场。\n喝醉的国民警卫队\n在门口敲打着。\n\n绿啊，我多么爱你这绿色。\n绿色的风。绿色的枝。\n船在海面上。\n马在山中。',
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
