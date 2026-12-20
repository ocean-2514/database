<script setup>
// 页面背景装饰层：大字题眼、竖排诗句、花枝与朱砂点。
// variant = 'home' 用于检索页，'detail' 用于诗歌详情页；其余页面不挂载。
defineProps({
  variant: {
    type: String,
    required: true,
    validator: (value) => ['home', 'detail'].includes(value)
  }
})
</script>

<template>
  <div class="backdrop" aria-hidden="true">
    <!-- ================= 检索页 ================= -->
    <template v-if="variant === 'home'">
      <span class="mark" style="right:2.5vw;top:7vh">诗</span>

      <!-- 左侧：高低错落的一组竖行诗句 -->
      <span class="vline" style="left:5.4vw;top:8vh">轻轻的我走了</span>
      <span class="vline sm" style="left:12vw;top:22vh">正如我轻轻的来</span>
      <span class="vline lg" style="left:18.4vw;top:5.5vh">黑夜给了我黑色的眼睛</span>
      <span class="vline sm" style="left:25vw;top:10vh">草在结它的种子</span>
      <span class="vline" style="left:8.4vw;top:35vh">波光里的艳影</span>
      <span class="vline sm" style="left:3vw;top:56vh">星辉斑斓里放歌</span>
      <span class="vline sm" style="left:3vw;top:80vh">风在摇它的叶子</span>

      <!-- 右侧：避开大字"诗"，分布在它的左侧与下方 -->
      <span class="vline sm" style="right:29.5vw;top:11vh">你站在桥上看风景</span>
      <span class="vline lg" style="right:24.5vw;top:13vh">面朝大海</span>
      <span class="vline" style="right:5vw;top:45vh">春暖花开</span>
      <span class="vline extra" style="right:11vw;top:41vh">在我的心头荡漾</span>
      <span class="vline sm" style="right:2vw;top:57vh">看风景的人在楼上看你</span>

      <!-- 左上角花枝 -->
      <svg class="branch" style="left:-34px;top:9vh" width="150" height="112" viewBox="0 0 200 150" fill="none" aria-hidden="true">
        <path d="M-10 142 C 38 114, 68 88, 94 52 C 110 30, 128 18, 158 10" stroke="#8f7d63" stroke-width="1.4" stroke-linecap="round"/>
        <path d="M60 91.2 C 78 96.5, 98 90, 116 74" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <path d="M94 52 C 86 37, 68 31, 50 30" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <g fill="#a8574a" opacity=".42">
          <circle cx="50" cy="30" r="3"/><circle cx="158" cy="10" r="3"/>
          <g transform="translate(116 74)">
            <circle cx="0" cy="-3" r="2.2"/><circle cx="3" cy="-1" r="2.2"/><circle cx="2" cy="2.4" r="2.2"/><circle cx="-2" cy="2.4" r="2.2"/><circle cx="-3" cy="-1" r="2.2"/>
          </g>
          <g transform="translate(35.5 112)">
            <circle cx="0" cy="-3" r="2"/><circle cx="2.8" cy="-1" r="2"/><circle cx="1.9" cy="2.2" r="2"/><circle cx="-1.9" cy="2.2" r="2"/><circle cx="-2.8" cy="-1" r="2"/>
          </g>
        </g>
        <g fill="#b28138" opacity=".5"><circle cx="116" cy="74" r="1.2"/><circle cx="35.5" cy="112" r="1.1"/></g>
      </svg>

      <!-- 左下角花枝：姿态比左上角更舒展，多两片嫩叶与花苞 -->
      <svg class="branch" style="left:114px;bottom:3vh" width="216" height="157" viewBox="0 0 220 160" fill="none" aria-hidden="true">
        <path d="M-8 152 C 34 140, 66 120, 88 94 C 106 72, 128 56, 162 44 C 180 38, 198 34, 214 33" stroke="#8f7d63" stroke-width="1.4" stroke-linecap="round"/>
        <path d="M112 70.4 C 118 80, 124 86, 132 84" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <path d="M138.6 53.8 C 128 45, 112 40, 96 40" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <path d="M47.5 128.3 C 52.5 120, 53 110, 48 98" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <path d="M145.7 50.5 C 152 39, 162 30, 174 25 C 170 37, 160 48, 145.7 50.5 Z" fill="#8d8a6a" opacity=".34"/>
        <path d="M73.6 108.9 C 83 110, 93 117, 101 130 C 89 130, 79 123, 73.6 108.9 Z" fill="#8d8a6a" opacity=".34"/>
        <g fill="#a8574a" opacity=".42">
          <circle cx="170.1" cy="41.4" r="3"/><circle cx="214" cy="33" r="2.4"/>
          <circle cx="188.8" cy="36.6" r="1.5"/><circle cx="102.4" cy="78.6" r="1.5"/>
          <g transform="translate(132 84)">
            <circle cx="0" cy="-3" r="2.2"/><circle cx="3" cy="-1" r="2.2"/><circle cx="2" cy="2.4" r="2.2"/><circle cx="-2" cy="2.4" r="2.2"/><circle cx="-3" cy="-1" r="2.2"/>
          </g>
          <g transform="translate(96 40)">
            <circle cx="0" cy="-2.5" r="1.8"/><circle cx="2.5" cy="-0.8" r="1.8"/><circle cx="1.6" cy="2" r="1.8"/><circle cx="-1.6" cy="2" r="1.8"/><circle cx="-2.5" cy="-0.8" r="1.8"/>
          </g>
          <g transform="translate(48 98)">
            <circle cx="0" cy="-2.7" r="2"/><circle cx="2.7" cy="-0.9" r="2"/><circle cx="1.8" cy="2.2" r="2"/><circle cx="-1.8" cy="2.2" r="2"/><circle cx="-2.7" cy="-0.9" r="2"/>
          </g>
        </g>
        <g fill="#b28138" opacity=".5"><circle cx="132" cy="84" r="1.2"/><circle cx="96" cy="40" r="1"/><circle cx="48" cy="98" r="1.1"/></g>
      </svg>

      <span class="dot gold" style="left:21vw;top:5vh"></span>
      <span class="dot" style="left:27vw;top:27vh"></span>
      <span class="dot gold" style="left:71vw;top:6vh"></span>
      <span class="dot" style="left:68vw;top:34vh"></span>
      <span class="dot gold" style="left:70vw;top:64vh"></span>
      <span class="dot" style="left:93vw;top:70vh"></span>
    </template>

    <!-- ================= 详情页 ================= -->
    <template v-else>
      <span class="mark" style="right:2.5vw;top:8vh">笺</span>

      <!-- 左侧：四列疏密相间 -->
      <span class="vline" style="left:5vw;top:9vh">轻轻的我走了</span>
      <span class="vline" style="left:1.8vw;top:7vh">黑夜给了我黑色的眼睛</span>
      <span class="vline sm" style="left:5vw;top:34vh">正如我轻轻的来</span>
      <span class="vline sm" style="left:11.2vw;top:18vh">波光里的艳影</span>
      <span class="vline" style="left:8.2vw;top:37vh">在我的心头荡漾</span>
      <span class="vline sm" style="left:5vw;top:62vh">你一会儿看我</span>
      <span class="vline sm" style="left:1.8vw;top:66vh">星辉斑斓里放歌</span>
      <span class="vline sm" style="left:8.2vw;top:66vh">草在结它的种子</span>
      <span class="vline sm" style="left:11.2vw;top:70vh">风在摇它的叶子</span>

      <!-- 右侧：仅"面朝大海"留在大字左侧，其余错落在大字下方 -->
      <span class="vline lg" style="right:24.5vw;top:10vh">面朝大海</span>
      <span class="vline" style="right:5vw;top:46vh">春暖花开</span>
      <span class="vline sm" style="right:8.6vw;top:56vh">你站在桥上看风景</span>
      <span class="vline sm" style="right:2vw;top:66vh">看风景的人在楼上看你</span>

      <!-- 左下角花枝 -->
      <svg class="branch" style="left:-18px;bottom:12vh" width="200" height="150" viewBox="0 0 200 150" fill="none" aria-hidden="true">
        <path d="M-10 142 C 38 114, 68 88, 94 52 C 110 30, 128 18, 158 10" stroke="#8f7d63" stroke-width="1.4" stroke-linecap="round"/>
        <path d="M60 91.2 C 78 96.5, 98 90, 116 74" stroke="#8f7d63" stroke-width="1.1" stroke-linecap="round"/>
        <g fill="#a8574a" opacity=".42">
          <circle cx="158" cy="10" r="3"/>
          <g transform="translate(116 74)">
            <circle cx="0" cy="-3" r="2.2"/><circle cx="3" cy="-1" r="2.2"/><circle cx="2" cy="2.4" r="2.2"/><circle cx="-2" cy="2.4" r="2.2"/><circle cx="-3" cy="-1" r="2.2"/>
          </g>
        </g>
        <circle cx="116" cy="74" r="1.2" fill="#b28138" opacity=".5"/>
      </svg>

      <span class="dot gold" style="left:9vw;top:4vh"></span>
      <span class="dot" style="left:24vw;top:29vh"></span>
      <span class="dot gold" style="left:68vw;top:18vh"></span>
      <span class="dot" style="left:93vw;top:56vh"></span>
      <span class="dot gold" style="left:12vw;top:66vh"></span>
      <span class="dot" style="left:90vw;top:76vh"></span>
    </template>
  </div>
</template>
