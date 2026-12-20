-- 07_seed_data.sql - 课程演示用初始数据（现代诗歌）
-- 原有 19 首现代诗中，本脚本收录 6 首（正文为完整篇目），其余 13 首见 08_expand_data.sql。
-- ISBN 为演示数据；账号密码只以 BCrypt 哈希保存；word_count 不落表，用 CHAR_LENGTH(content) 派生。
USE poetry_db;
SET NAMES utf8mb4;

INSERT INTO genre (genre_name, description) VALUES
('新月派', '1923年前后兴起，提倡音乐美、绘画美、建筑美。'),
('现代派', '20世纪30年代形成，追求现代意象与情绪。'),
('朦胧诗派', '20世纪70年代末兴起，强调个性表达与意象多义。'),
('第三代', '20世纪80年代中期活跃，重视口语化写作与日常经验。');

INSERT INTO poet (name, pen_name, gender, birth_year, death_year, nationality, biography) VALUES
('徐志摩', '云中鹤', '男', 1897, 1931, '中国', '现代诗人、散文家，新月派代表人物。'),
('戴望舒', NULL, '男', 1905, 1950, '中国', '现代派象征主义诗人，因《雨巷》被称为“雨巷诗人”。'),
('海子', '查海生', '男', 1964, 1989, '中国', '当代诗人，代表作《面朝大海，春暖花开》《亚洲铜》。'),
('北岛', NULL, '男', 1949, NULL, '中国', '朦胧诗派代表诗人之一，代表作《回答》《一切》。'),
('舒婷', NULL, '女', 1952, NULL, '中国', '朦胧诗派代表诗人，代表作《致橡树》《祖国啊，我亲爱的祖国》。');

INSERT INTO poem (title, content, creation_year, poem_form, appreciation, poet_id) VALUES
('再别康桥',
 '轻轻的我走了，\n正如我轻轻的来；\n我轻轻的招手，\n作别西天的云彩。\n\n那河畔的金柳，\n是夕阳中的新娘；\n波光里的艳影，\n在我的心头荡漾。\n\n软泥上的青荇，\n油油的在水底招摇；\n在康河的柔波里，\n我甘心做一条水草！\n\n那榆荫下的一潭，\n不是清泉，是天上虹，\n揉碎在浮藻间，\n沉淀着彩虹似的梦。\n\n寻梦？撑一支长篙，\n向青草更青处漫溯；\n满载一船星辉，\n在星辉斑斓里放歌。\n\n但我不能放歌，\n悄悄是别离的笙箫；\n夏虫也为我沉默，\n沉默是今晚的康桥！\n\n悄悄的我走了，\n正如我悄悄的来；\n我挥一挥衣袖，\n不带走一片云彩。',
 1928, '自由诗', '以“轻轻的”复沓起笔，把离别的怅惘化为柔和的节奏与画面。',
 (SELECT poet_id FROM poet WHERE name = '徐志摩')),
('偶然',
 '我是天空里的一片云，\n偶尔投影在你的波心——\n你不必讶异，\n更无须欢喜——\n在转瞬间消灭了踪影。\n\n你我相逢在黑夜的海上，\n你有你的，我有我的，方向；\n你记得也好，\n最好你忘掉\n在这交会时互放的光亮！',
 1926, '自由诗', '把偶然的相遇写得洒脱而克制，音韵圆融。',
 (SELECT poet_id FROM poet WHERE name = '徐志摩')),
('雨巷',
 '撑着油纸伞，独自\n彷徨在悠长、悠长\n又寂寥的雨巷，\n我希望逢着\n一个丁香一样地\n结着愁怨的姑娘。\n\n她是有\n丁香一样的颜色，\n丁香一样的芬芳，\n丁香一样的忧愁，\n在雨中哀怨，\n哀怨又彷徨。\n\n她彷徨在这寂寥的雨巷，\n撑着油纸伞像我一样，\n像我一样地\n默默彳亍着，\n冷漠，凄清，又惆怅。\n\n她静默地走近\n走近，又投出\n太息一般的眼光，\n她飘过\n像梦一般地，\n像梦一般地凄婉迷茫。\n\n像梦中飘过\n一枝丁香地，\n我身旁飘过这女郎；\n她静默地远了，远了，\n到了颓圮的篱墙，\n走尽这雨巷。\n\n在雨的哀曲里，\n消了她的颜色，\n散了她的芬芳，\n消散了，甚至她的\n太息般的眼光，\n她丁香般的惆怅。\n\n撑着油纸伞，独自\n彷徨在悠长、悠长\n又寂寥的雨巷，\n我希望飘过\n一个丁香一样地\n结着愁怨的姑娘。',
 1927, '自由诗', '以丁香意象与回环韵律营造朦胧忧愁的意境。',
 (SELECT poet_id FROM poet WHERE name = '戴望舒')),
('面朝大海，春暖花开',
 '从明天起，做一个幸福的人\n喂马，劈柴，周游世界\n从明天起，关心粮食和蔬菜\n我有一所房子，面朝大海，春暖花开\n\n从明天起，和每一个亲人通信\n告诉他们我的幸福\n那幸福的闪电告诉我的\n我将告诉每一个人\n\n给每一条河每一座山取一个温暖的名字\n陌生人，我也为你祝福\n愿你有一个灿烂的前程\n愿你有情人终成眷属\n愿你在尘世获得幸福\n我只愿面朝大海，春暖花开',
 1989, '自由诗', '明快的祝福语调之下藏着孤独，温暖的日常意象广为流传。',
 (SELECT poet_id FROM poet WHERE name = '海子')),
('回答',
 '卑鄙是卑鄙者的通行证，\n高尚是高尚者的墓志铭，\n看吧，在那镀金的天空中，\n飘满了死者弯曲的倒影。\n\n冰川纪过去了，\n为什么到处都是冰凌？\n好望角发现了，\n为什么死海里千帆相竞？\n\n我来到这个世界上，\n只带着纸、绳索和身影，\n为了在审判之前，\n宣读那些被判决的声音。\n\n告诉你吧，世界\n我——不——相——信！\n纵使你脚下有一千名挑战者，\n那就把我算作第一千零一名。\n\n我不相信天是蓝的，\n我不相信雷的回声，\n我不相信梦是假的，\n我不相信死无报应。\n\n如果海洋注定要决堤，\n就让所有的苦水都注入我心中，\n如果陆地注定要上升，\n就让人类重新选择生存的峰顶。\n\n新的转机和闪闪星斗，\n正在缀满没有遮拦的天空。\n那是五千年的象形文字，\n那是未来人们凝视的眼睛。',
 1976, '自由诗', '开篇两行以对仗概括一个时代的荒诞。',
 (SELECT poet_id FROM poet WHERE name = '北岛')),
('致橡树',
 '我如果爱你——\n绝不像攀援的凌霄花，\n借你的高枝炫耀自己；\n我如果爱你——\n绝不学痴情的鸟儿，\n为绿荫重复单调的歌曲；\n也不止像泉源，\n常年送来清凉的慰藉；\n也不止像险峰，\n增加你的高度，衬托你的威仪。\n甚至日光，\n甚至春雨。\n\n不，这些都还不够！\n我必须是你近旁的一株木棉，\n作为树的形象和你站在一起。\n根，紧握在地下；\n叶，相触在云里。\n每一阵风过，\n我们都互相致意，\n但没有人，\n听懂我们的言语。\n你有你的铜枝铁干，\n像刀，像剑，也像戟；\n我有我红硕的花朵，\n像沉重的叹息，\n又像英勇的火炬。\n\n我们分担寒潮、风雷、霹雳；\n我们共享雾霭、流岚、虹霓。\n仿佛永远分离，\n却又终身相依。\n这才是伟大的爱情，\n坚贞就在这里：\n爱——\n不仅爱你伟岸的身躯，\n也爱你坚持的位置，\n足下的土地。',
 1977, '自由诗', '以木棉与橡树的意象表达独立平等的爱情观。',
 (SELECT poet_id FROM poet WHERE name = '舒婷'));

INSERT INTO poem_genre (poem_id, genre_id)
SELECT p.poem_id, g.genre_id
FROM poem AS p
JOIN genre AS g
WHERE (p.title, g.genre_name) IN
  (('再别康桥', '新月派'), ('偶然', '新月派'), ('雨巷', '现代派'),
   ('回答', '朦胧诗派'), ('致橡树', '朦胧诗派'), ('面朝大海，春暖花开', '第三代'));

INSERT INTO poetry_collection (collection_name, publication_year, publisher, isbn, description) VALUES
('新月诗选', 1931, '新月书店', '9787000000011', '课程演示用新月派诗歌合集。'),
('朦胧诗选', 1985, '春风文艺出版社', '9787531300002', '课程演示用朦胧诗选本。'),
('海子的诗', 1995, '人民文学出版社', '9787020000033', '课程演示用海子诗歌精选集。');

INSERT INTO collection_poem (collection_id, poem_id, sequence_no)
SELECT pc.collection_id, p.poem_id, t.sequence_no
FROM (
  SELECT '新月诗选' AS collection_name, '再别康桥' AS poem_title, 1 AS sequence_no
  UNION ALL SELECT '新月诗选', '偶然', 2
  UNION ALL SELECT '朦胧诗选', '回答', 1
  UNION ALL SELECT '朦胧诗选', '致橡树', 2
  UNION ALL SELECT '海子的诗', '面朝大海，春暖花开', 1
) AS t
JOIN poetry_collection AS pc ON pc.collection_name = t.collection_name
JOIN poem AS p ON p.title = t.poem_title;

-- 演示用户；仅用于本地课程环境，正式部署须更换哈希和邮箱。
INSERT INTO app_user (username, password_hash, email, role, account_status) VALUES
('admin', '$2a$10$elqgHse9g5MVBk7p817WceePn/O3kQ.sgbmDbXpO5lLXUmU8YiQ/6', 'admin@poetry.cn', 'admin', 'active'),
('reader1', '$2a$10$Y7xaT/jCwdr8z1fmam..quXw0ROXtf0XwGYjoBHIcLaIIO4rPUygu', 'reader1@poetry.cn', 'user', 'active'),
('reader2', '$2a$10$COITpZwDz7Vdy4b7dHtLxeddmxaQ6/5imY1vugrVilaEkiaSTnYzm', 'reader2@poetry.cn', 'user', 'active');

INSERT INTO poem_rating (user_id, poem_id, score) VALUES
((SELECT user_id FROM app_user WHERE username = 'reader1'), (SELECT poem_id FROM poem WHERE title = '再别康桥'), 5),
((SELECT user_id FROM app_user WHERE username = 'reader1'), (SELECT poem_id FROM poem WHERE title = '面朝大海，春暖花开'), 5),
((SELECT user_id FROM app_user WHERE username = 'reader2'), (SELECT poem_id FROM poem WHERE title = '面朝大海，春暖花开'), 4),
((SELECT user_id FROM app_user WHERE username = 'reader2'), (SELECT poem_id FROM poem WHERE title = '回答'), 5),
((SELECT user_id FROM app_user WHERE username = 'admin'), (SELECT poem_id FROM poem WHERE title = '雨巷'), 4);

INSERT INTO poem_comment (user_id, poem_id, content, like_count) VALUES
((SELECT user_id FROM app_user WHERE username = 'reader1'), (SELECT poem_id FROM poem WHERE title = '再别康桥'), '每读一遍都有新的感受，音韵太美了。', 12),
((SELECT user_id FROM app_user WHERE username = 'reader2'), (SELECT poem_id FROM poem WHERE title = '面朝大海，春暖花开'), '明亮的句子背后藏着孤独，越读越动人。', 8),
((SELECT user_id FROM app_user WHERE username = 'reader2'), (SELECT poem_id FROM poem WHERE title = '回答'), '开篇即是宣言，震撼。', 15);

INSERT INTO poem_favorite (user_id, poem_id, favorite_type) VALUES
((SELECT user_id FROM app_user WHERE username = 'reader1'), (SELECT poem_id FROM poem WHERE title = '面朝大海，春暖花开'), '最爱'),
((SELECT user_id FROM app_user WHERE username = 'reader1'), (SELECT poem_id FROM poem WHERE title = '雨巷'), '默认'),
((SELECT user_id FROM app_user WHERE username = 'reader2'), (SELECT poem_id FROM poem WHERE title = '再别康桥'), '默认');

-- 可选查询：SELECT * FROM v_poem_brief;
-- 派生字数：SELECT title, CHAR_LENGTH(content) AS word_count FROM poem;
