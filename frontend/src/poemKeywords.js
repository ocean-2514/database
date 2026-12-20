// 诗歌重点词表（前端维护）
// 用途：详情页按诗题取出重点词，在正文中把它们的首次出现高亮显示。
// 规则：
//   - 键默认使用诗题（库中诗题唯一）；如遇同名诗，可改用「诗人姓名·诗题」作为键，优先级更高；
//   - 每个词在同一节诗里只高亮第一次出现，跨节可重复高亮；
//   - 未收录的诗返回空列表，正文照常展示，不影响现有功能。
export const POEM_KEYWORDS = {
  '再别康桥': ['轻轻', '云彩', '新娘', '荡漾'],
  '偶然': ['波心', '欢喜', '踪影'],
  '雨巷': ['油纸伞', '雨巷', '丁香'],
  '面朝大海，春暖花开': ['幸福', '春暖花开'],
  '回答': ['通行证', '墓志铭'],
  '致橡树': ['凌霄花', '绿荫'],
  '死水': ['绝望的死水', '破铜烂铁'],
  '教我如何不想她': ['微云', '微风'],
  '成功的花': ['明艳', '泪泉'],
  '你是人间的四月天': ['四月天', '笑响'],
  '断章': ['风景', '装饰'],
  '天上的街市': ['街灯', '明星'],
  '我爱这土地': ['土地', '深沉'],
  '一代人': ['黑夜', '光明'],
  '乡愁': ['乡愁', '邮票', '海峡'],
  '错误': ['江南', '美丽的错误'],
  '一棵开花的树': ['遇见', '尘缘'],
  '热爱生命': ['远方', '风雨兼程'],
  '相信未来': ['蜘蛛网', '相信未来']
}

// 去掉诗题、诗人姓名中的空白，避免全角/半角空格导致匹配失败
function normalize(text) {
  return String(text ?? '').replace(/\s+/g, '')
}

// 取某首诗的重点词：先查「诗人·诗题」，再查诗题
export function getPoemKeywords(poem) {
  if (!poem) return []
  const title = normalize(poem.title)
  const byPoetAndTitle = POEM_KEYWORDS[`${normalize(poem.poet_name)}·${title}`]
  if (byPoetAndTitle) return byPoetAndTitle
  return POEM_KEYWORDS[title] || []
}

// 把一行诗切成 [{ text, kw }] 片段：同一节里每个关键词只匹配第一次出现
function segmentLine(line, keywords, used) {
  const segments = []
  let plain = ''
  for (let i = 0; i < line.length;) {
    const matched = keywords.find((word) => !used.has(word) && line.startsWith(word, i))
    if (matched) {
      if (plain) {
        segments.push({ text: plain, kw: false })
        plain = ''
      }
      segments.push({ text: matched, kw: true })
      used.add(matched)
      i += matched.length
    } else {
      plain += line[i]
      i += 1
    }
  }
  if (plain) segments.push({ text: plain, kw: false })
  return segments
}

// 按空行把正文分成若干节，每节为「若干行 → 若干片段」的结构，供模板直接渲染
export function buildStanzas(content, keywords = []) {
  const sorted = [...new Set(keywords.filter(Boolean))].sort((a, b) => b.length - a.length)
  const stanzas = []
  let pending = []

  const flush = () => {
    if (!pending.length) return
    const used = new Set()
    stanzas.push(pending.map((line) => segmentLine(line, sorted, used)))
    pending = []
  }

  String(content ?? '').split(/\r?\n/).forEach((line) => {
    if (line.trim()) pending.push(line)
    else flush()
  })
  flush()
  return stanzas
}
