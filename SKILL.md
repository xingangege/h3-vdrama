---
name: h3-vdrama
description: >
  我的 H3 竖屏短剧分镜工作流（个人定稿版）。用户提到 分镜 / 提示词 / H3 / 六段式 / 竖屏短剧 /
  字幕 / 参考图槽位 / 承接 / 床戏 / 配音表 时使用。产出 8–15 秒一段的英文六段式提示词，
  附中文对照与自检；换电脑 git clone 到 ~/.dsh/skills/ 即可用。
---

# H3 竖屏短剧 · 我的分镜法（v1.0）

**一句话**：**中文定稿 → 英文六段式 → 自检**。
**铁律**：`<d>` 标签之外**零中文字符**（这是不出字幕的第一保证，配合"字幕锁只写一句"）。

---

## 一、三步工作流（不许跳步）

| 步 | 我做 | 你做 |
|---|---|---|
| **①** | 用**中文**写这一段：画面、机位、每一刀的动作、手在哪、头朝哪、表情、台词、声音 | — |
| **②** | 等 | **在中文上改**：哪句不对、哪个动作不要、要更狠更细 |
| **③** | 中文定稿后，翻成六段式英文，补各种锁 | 跑生成 |

**理由**：英文你看不动、改不动；中文你一眼能看出"这不是我要的画面"。
**中文没定稿之前，不写英文。**

---

## 二、六段式骨架（顺序不可变）

```text
subject_definitions:
<Subject 2> = …（年龄/身高/体型/发型/肤色；服装只写 "as in its reference image"）
<Subject 3> = …
SETTING — 地点 + 光源，established by <Picture 7>: …

[Reference images] slot 1 = 上一段末帧; slot 2 = …; slot 4 = …; slot 7 = …

summary: Video generation, N seconds, 9:16 vertical, M cuts, …（一段话，不分点）

retention_analysis:
<Subject N> (appears in [Shot X]): identity … fully_preserved from the reference in slot N.

detailed_description:
[Clean frame] …（只写材质与光，不写否定）
[Cast rule] …
…（按段落性质挑规则块）
[Shot 1][00:00.000-00:04.000] …
[Shot 2][00:04.000-00:07.500] … At 00:05.400 (S2) speaks — line 2 — <语气>.

dialogue (Mandarin only; spoken once each, in this order; the only voiced words are the Chinese inside the tags below; everything else is silent):
1. 00:01.200 (S3 = 妈妈) <d>[Chinese] 台词。</d>

overall_soundscape: …
non_diegetic_music: N/A
```

**段长**：动作/床戏 **8 s**；有对话 **15 s**；过渡/加速 **5–8 s**。

---

## 三、十条铁律（违反必崩）

1. **一段台词 ≤ 4 句**，且每句**前面先有一个动作**（台词是动作的结果，不是旁白）。
2. **一刀一个动作**（§25）。一句话两个动作，模型只做一个。
3. **承接写死**：`THE FIRST FRAME IS EXACTLY IMAGE SLOT 1 … nothing is re-staged`；新开镜就写 `[New-shot rule]` 并**跳过图片1**。
4. **服装零描述**（§24）：参考图管样子，提示词管动作。
5. **字幕锁只写一句**（§26）：`[Subtitle lock] Plain footage only — no captions, no watermark.`
6. **正向描述优先**（§9/§18）：先"大、亮、硬边、占半幅"，再一句交代归属；**禁 `faintly / dim / blurred / wobble / shimmer`**。
7. **要阴道就写清楚位置**（§30）：`at the front of her hips, between her legs, below her belly`，并否掉肛门。
8. **插入后手不许握**（§28）。
9. **静止停在最深处**（§27），配 `[Connection rule]`。
10. **明亮灯光**（§29）：顶灯全开；`no crushed blacks, no muddy shadow`；暗部糊＝画质差。

---

## 四、按段落性质挑规则块

| 段落类型 | 必备 |
|---|---|
| 任何段 | `[Clean frame]` `[Cast rule]` `[Language rule]` `[No voice-over]` `[Subtitle lock]` `[Pace rule]` `[Anatomy rule]` |
| 有承接 | `[First-frame rule]` / 新开镜 `[New-shot rule]` |
| 有台词 | `[Voice rule]`（逐句语气）+ `[One-mouth rule]` |
| 多人同框 | `[Position rule]` `[Hands rule]` `[Gaze rule]` `[Expression rule]` |
| 性爱 | `[Connection rule]` `[Target rule]` `[Hands rule]`（禁握）`[Framing limit rule]` |
| 有停顿/僵住 | `[Connection rule]` + 停在最深处 |
| 有身体动作幅度大 | `[Framing limit rule]`：`no macro, never look between the bodies` |
| 空镜 | `[No-cast rule]`：无人、无手、无脚 |
| 收尾 | `[End-frame rule]`（锚参考图）或 `[Camera rule]`（慢推） |

**规则全文**：`references/02-规则库.md`（§1–38，每条都有"现象 / 原因 / 怎么改"）。

---

## 五、个人风格（我的偏好，默认照此写）

| 项 | 我的选择 |
|---|---|
| **光** | 夜里但**顶灯全开、明亮**；只有走廊/卧室可暗 |
| **节奏** | **紧**。铺垫段一句话一个信息；床戏一段一个主动作 + 一次变速 |
| **对话** | 短、直、带"骚话"；**越脏说得越平**（不喊、不表演） |
| **承接** | 一律写死首帧；换体位必给"位移"单独一刀 |
| **细节** | 只写**能拍出来的东西**：谁的哪只手、碰哪里、用什么劲、从哪里到哪里 |
| **不写** | "性感 / 诱人 / 激烈 / 暧昧" 这类形容词 |
| **收尾** | 空镜或一句平话（"放到门口就行。"） |

---

## 六、验收（每段跑完）

```powershell
pwsh -File scripts/check.ps1 -Path 分镜.md
```

```
标签外中文 = 0
刀数 = 声明刀数
最后一刀结束时间 = 段时长
每条台词落在所属镜头区间内
```

**再加人工三看**：承接对不对得上、手有没有多出来、该露的露了没有。

清单：`references/06-验收清单.md`

---

## 七、文件索引

| 文件 | 内容 |
|---|---|
| `references/01-骨架.md` | 六段式逐字段写法 + 完整范例 |
| `references/02-规则库.md` | **§1–38 全部规则**（含成因与改法） |
| `references/03-提示词技巧.md` | 正向描述、否定词机制、朝向、衣物、体液、空镜 |
| `references/04-表演与情绪.md` | 微表情、语气写法、骚话、喘息 |
| `references/05-声音与后期.md` | 音效材质、配音表、口型策略 |
| `references/06-验收清单.md` | 自查表 + PSNR 验表情 |
| `templates/段模板.md` | 空白段模板 |
| `templates/四视图提示词.md` | 角色参考图提示词 |
| `scripts/check.ps1` | 自检脚本 |
| `scripts/配音表.py` | 从分镜 md 提取台词表 |
