# h3-vdrama · 我的 H3 竖屏短剧分镜法

个人定稿版的 H3 分镜 skill：**中文定稿 → 英文六段式 → 自检**。
换电脑 `git clone` 到 `~/.dsh/skills/` 即可用。

---

## 一、装到新电脑

```powershell
# 1) 克隆到 DSH 技能目录
git clone <你的仓库地址> "$env:USERPROFILE\.dsh\skills\h3-vdrama"

# 2) 验证（应该能看到 SKILL.md）
Get-ChildItem "$env:USERPROFILE\.dsh\skills\h3-vdrama"
```

**目录必须是**：

```
~/.dsh/skills/h3-vdrama/SKILL.md      ← 必须叫 SKILL.md，且这一层就是技能根
```

**在别的盘/别的工作目录用**（不移动文件）：

```powershell
# 用目录联接（Windows，需管理员或开发者模式）
New-Item -ItemType Junction -Path "$env:USERPROFILE\.dsh\skills\h3-vdrama" `
  -Target "F:\作品\h3-vdrama"
```

**首次启用**：重启会话，或在会话里提出「分镜」，skill 会自动出现在目录中。

---

## 二、日常用法

| 你说 | 我做什么 |
|---|---|
| 「分镜：<一段中文剧情>」 | 按三步流程出中文稿 |
| 「改：<哪里不对>」 | 只改指定处，保留其他 |
| 「定稿，转英文」 | 出六段式 + 中文对照 |
| 「自检」 | 跑 `scripts/check.ps1` |
| 「出配音表」 | 跑 `scripts/配音表.py` |

---

## 三、目录结构

```
h3-vdrama/
├─ SKILL.md                    主文件（工作流 / 十条铁律 / 索引）
├─ references/
│  ├─ 01-骨架.md                六段式逐字段写法
│  ├─ 02-规则库.md              §1–38 全部规则
│  ├─ 03-提示词技巧.md          正向描述 / 朝向 / 衣物 / 体液
│  ├─ 04-表演与情绪.md          微表情 / 语气 / 骚话 / 喘息
│  ├─ 05-声音与后期.md          音效 / 配音表 / 口型 / 混音
│  └─ 06-验收清单.md            自查表 / PSNR
├─ templates/
│  ├─ 段模板.md                 空白段模板
│  └─ 四视图提示词.md           角色参考图提示词
├─ scripts/
│  ├─ check.ps1                 分镜自检
│  └─ 配音表.py                 台词表提取
└─ README.md
```

---

## 四、版本与更新

```powershell
cd "$env:USERPROFILE\.dsh\skills\h3-vdrama"
git pull                      # 拉最新
git add -A; git commit -m "…" # 记新规则
git push
```

**加规则的方式**：在 `references/02-规则库.md` 末尾追加 `§39 ...`，格式照抄（现象 / 原因 / 怎么写），再在 `SKILL.md` 的铁律表里加一行指针。

---

## 五、注意

- 仓库请设为 **私有**（内容涉及成人创作规范）。
- 本 skill 只包含**写作方法**，不含任何参考图片；图片放在你自己的素材目录。
- `scripts/` 里两个脚本：`check.ps1` 需要 PowerShell；`配音表.py` 需要 Python 3（无需第三方库）。
