# NAS 学习日志 · 16 周计划执行记录

> 配套手册：[W1 实操手册](E:\richang\NAS实操_W1_Shell基础.md)
> 设备档案：[NAS 专属对话文档](E:\richang\fnOS-NAS-专属对话-学习计划.md)
> 用途：记录**每天学了什么**和**踩了什么坑**。坑比知识更值钱，下次遇到能直接翻。
> 维护方式：每天结束时在文末追加一节，不要改写历史记录。

---

## 快速索引

- [W1 Day1 · 2026-12-14 · Linux 基础（练习 1–6）](#w1-day1--2026-12-14--linux-基础练习-16)
- [W1 Day2 · 2026-12-15 · 记录（练习 7–12）](#w1-day2--2026-12-15--记录练习-712)
- [W1 Day2 · 2026-12-15 · 计划（练习 7–11）](#w1-day2--2026-12-15--计划练习-711)
- [W1 Day3 · 2026-12-16 · 记录（脚本逻辑 + 进程服务）](#w1-day3--2026-12-16--记录脚本逻辑--进程服务)
- [明天（Day4）计划](#w1-day4--2026-12-17--计划)
- [问题库（按现象查）](#问题库按现象查)
- [命令速查表（持续补充）](#命令速查表持续补充)
- [每日记录模板](#每日记录模板)

---

# W1 Day1 · 2026-12-14 · Linux 基础（练习 1–6）

## 今日目标

打通 SSH，建立命令行操作习惯，啃下「重定向」这块最硬的骨头。

## 学习内容

| 练习 | 主题 | 掌握程度 |
|---|---|---|
| 1 | `pwd` / `ls` / `ls -l` / `ls -la` / `ls -lh` | ✅ 能读懂 `ls -l` 每一位 |
| 2 | `cd` 三种路径：绝对、相对、`~`、`-` | ✅ |
| 3 | `echo >` / `>>` / `cat` / `cp` / `mv` / `rm -r` | ✅ |
| 4 | `which` / `type` / `man` / `--help` | ✅ 理解 builtin |
| 5 | 重定向 `>` `>>` `2>` `2>&1` `<` `&>` | ✅ **重点掌握** |
| 6 | 管道 `\|` `head` `wc -l` `grep` `tee` | ✅ 基本掌握 |

## 关键理解（今天真正学到的东西）

### 1. 三个流模型

每个程序有三根管：

```
命令 ──┬── 0 号（stdin 输入）  ──> 默认：键盘
       ├── 1 号（stdout 正常） ──> 默认：屏幕
       └── 2 号（stderr 报错） ──> 默认：屏幕
```

- `> 文件` 只改 **1 号**
- `2> 文件` 只改 **2 号**
- `2>&1` = 「把 2 号接到 1 号**此刻**接的地方」

### 2. `2>&1` 的顺序陷阱

```bash
ls /不存在 > all.txt 2>&1     # ✅ 两个都进 all.txt
ls /不存在 2>&1 > trap.txt    # ❌ 报错仍在屏幕，trap.txt 为空
```

**原因**：`2>&1` 复制的是「当下」的目的地。写在前头时，1 号还指向屏幕。

### 3. 管道 vs 重定向

| 符号 | 输出交给谁 | 比喻 |
|---|---|---|
| `\|` | 另一个**命令** | 接力棒 |
| `>` | 一个**文件** | 终点线 |

### 4. builtin 与普通命令的区别

- `cd is a shell builtin` → 由 bash 自身实现，**没有对应文件**
- 所以 `which cd` 什么都不输出（不是报错）
- `type` 能区分三种：builtin / 文件路径 / 别名

### 5. `ls -l` 一行怎么读

```
-rw-r----- 1 root adm 5.9M Dec 14 10:10 syslog
│└┬┘└┬┘└┬┘ │  │    │   │      │      └── 文件名
│ │  │  │  │  │    │   │      └──────── 修改时间
│ │  │  │  │  │    │   └─────────────── 大小（-h 后带单位）
│ │  │  │  │  │    └─────────────────── 属组
│ │  │  │  │  └──────────────────────── 属主
│ │  │  │  └─────────────────────────── 硬链接数
│ │  │  └────────────────────────────── 其他人权限
│ │  └───────────────────────────────── 属组权限
│ └──────────────────────────────────── 属主权限
└────────────────────────────────────── 类型：- 文件 d 目录 l 链接
```

### 6. 日志轮转

`syslog`、`syslog.1`、`syslog.2.gz`…… 是日志写满后自动改名压缩的结果。
**查历史日志要去看 `.1` 和 `.gz` 文件**，不是只看主文件。

---

## 今日遇到的问题（重点）

### 问题 1 · `cd missing` 报 No such file or directory

**现象**
```bash
admin@J3160:/home$ cd missing
-bash: cd: missing: No such file or directory
```

**原因**：`/home` 下没有叫 `missing` 的目录。课程的 PDF 在 Windows 的 `E:\richang`，**没有上传到 NAS**。

**解决**：用 `pwd` → `ls` → `ls 目标路径` 三步确认，然后 `cd /vol2/lab/w1`。

**教训**：报错先查三件事——我在哪、这里有什么、那个路径到底存不存在。

---

### 问题 2 · `ls - */` 报 cannot access '-'

**现象**
```bash
$ ls - */
ls: cannot access '-': No such file or directory
```

**原因**：把 `-d` 打成了 `-`。单个 `-` 被 `ls` 当成「名叫 `-` 的文件」。

**解决**
```bash
ls -d */
```

---

### 问题 3 · `cd ../..` 的预期值我记错了（手册已修正）

从 `/vol2/lab/w1/docs` 往上两级，实际是 **`/vol2/lab`**，不是 `/vol2/lab/w1`。

```
/vol2/lab/w1/docs
        ↑    ↑
        │    └── w1（一级父目录）
        └─────── lab（二级父目录）← ../.. 到这
```

**教训**：一个 `..` 退一层，`../..` 退两层，数斜杠就行。手册里的错误已改。

---

### 问题 4 · 误解了 `>`，以为它只替换第一行

**我原来的想法**：`echo "覆盖测试" > notes.txt` 会变成「hello fnos 覆盖测试 / 第二行」两行。

**实际情况**：`>` 会**先清空整个文件**再写入，结果是**只剩一行** `覆盖测试`。

**验证命令**
```bash
echo "覆盖测试" > notes.txt
cat notes.txt        # 只有一行
```

**记牢**

| 符号 | 动作 | 比喻 |
|---|---|---|
| `>` | 清空后写入 | 把纸揉了重新写 |
| `>>` | 末尾追加 | 在纸后面续写 |

⚠️ 对已存在的重要文件用 `>` = 删掉重写。

---

### 问题 5 · `wc -1` 报 invalid option（数字 1 和字母 l 混淆）

**现象**
```bash
$ ls /var/log | wc -1
wc: invalid option -- '1'
```

**原因**：敲的是数字 `一`，应该是小写字母 `l`（lines 的首字母）。

**正确**
```bash
ls /var/log | wc -l
```

**同类坑**：`wc _l` 用了下划线 `_` 而不是连字符 `-`，选项必须 `-` 开头。

**教训**：终端字体里 `1` `l` `I` 几乎一样，敲选项时留意。

---

### 问题 6 · `cat /var/log/syslog` 报 Permission denied

**现象**
```bash
$ cat /var/log/syslog | grep -i error
cat: /var/log/syslog: Permission denied
```

**原因**：`syslog` 权限是 `-rw-r----- root adm`，即**属主 root 和 adm 组能读**。`admin` 用户不在 adm 组，所以读不了。

**解决**
```bash
sudo cat /var/log/syslog | grep -i error | tail -10
```
或者先 `sudo -i` 切 root。

**规律**：系统日志基本都在 `root:adm` 下，**看日志几乎都要 sudo**。

---

### 问题 7 · `ls -la` 里 `.`、`..` 权限显示 `d---------`

**现象**
```
d--------- 1 admin Users 0 Dec 14 10:06 .
d--------- 1 admin Users 4 Dec 14 10:06 ..
```

**原因**：昨天做过 **ACL 权限转换**（fnOS 1.2 起用 Windows ACL），老的 POSIX 权限位不再作为主要依据，所以 `ls -l` 读不到、显示成空。

**不影响使用**。真要查权限，去网页后台的文件权限页看，或者用 `ls -ld 目录`。

**教训**：fnOS 上看到 `d---------` 别慌，是 ACL 的显示特性。

---

## 今日待办收尾

- [x] 练习 1–5 完成
- [x] 练习 6 基本完成（修正 `wc -1` / `wc _l` 两个笔误）
- [x] 理解 `2>&1` 的顺序陷阱，并用 `cat trap.txt` 验证（空文件 = 铁证）
- [ ] 明天开始前重跑：
  ```bash
  ls /var/log | wc -l
  ls /var/log | tee list.txt | wc -l
  sudo cat /var/log/syslog | grep -i error | tail -10
  ```

---

# W1 Day2 · 2026-12-15 · 记录（练习 7–12）

## 今日目标

通配符与引号、环境变量与退出码、find/grep/管道串联，最后写出第一个可执行脚本。

## 学习内容

| 练习 | 主题 | 掌握程度 |
|---|---|---|
| 7 | 通配符 `*`、花括号 `{}`、单双引号、带空格文件名 | ✅ |
| 8 | `$HOME` `$PATH` `$?` `&&` `\|\|` `;` `export` | ✅ |
| 9 | `find` 的 `-name` `-type` `-size` `-maxdepth` `-exec` | ✅ |
| 10 | `grep` 的 `-i` `-c` `-r` `-n` `-v` `-E` | ✅ |
| 11 | 管道串联：日志统计与时间分布分析 | ✅ |
| 12 | heredoc 写脚本、`chmod +x`、`./` 运行、`bash -n` | ✅ |

## 关键理解

### 1. 通配符无匹配时不会消失

```bash
ls *.md          # 目录里没有 .md 文件
ls: cannot access '*.md': No such file or directory
```

匹配不到时 bash **不展开**，把 `*.md` 原样交给 `ls`，`ls` 就去找一个叫 `*.md` 的文件。

### 2. 单引号 vs 双引号

| 写法 | `$HOME` | `$(date)` |
|---|---|---|
| `"双引号"` | 替换成 `/home/admin` | 替换成真实时间 |
| `'单引号'` | 原样 `$HOME` | 原样 `$(date)` |

### 3. heredoc 必须带引号

```bash
cat > t1.sh << 'EOF'    # ✅ 原样保存 $(date)
cat > t2.sh << EOF      # ❌ 写入那一刻就被替换死
```
实测：`t2.sh` 里永远是 `Tue Dec 15 11:01:51 AM CST 2026`，不会变。

### 4. `$?` 只看紧挨着的那条命令

```
ls /不存在        → 失败
echo hi          → 成功（echo 永远成功）
echo $?          → 0   ← 反映的是 echo，不是 ls
```

### 5. `export` 不跨会话

`export MY_NAME="fnos"` 关掉 SSH 就没了。要持久化得写进 `~/.bashrc`：
```bash
echo 'export MY_NAME="fnos"' >> ~/.bashrc
source ~/.bashrc
```

### 6. `bash 脚本` 与 `./脚本` 的区别

| 方式 | 谁在执行 | 需要 x 权限吗 |
|---|---|---|
| `bash hello.sh` | **bash 本身**（已在 PATH），脚本只是它的参数 | 不需要 |
| `./hello.sh` | **内核直接执行该文件**，靠 shebang 找解释器 | **需要** |

### 7. `./` 为什么不能省

`$PATH` 里**不包含当前目录**。直接敲 `hello.sh`，系统只会在 PATH 的目录里找，找不到就报 `command not found`。
设计原因：防止误运行下载目录里的恶意同名程序。

---

## 今日遇到的问题

### 问题 1 · `cb glob` 和 `tounch` 两个拼写错误

**现象**
```bash
$ cb glob
-bash: cb: command not found
$ tounch a.txt b.txt c.log
-bash: tounch: command not found
```

**原因**：`cd` 打成 `cb`，`touch` 打成 `tounch`。**文件夹其实已经建成功了**（`mkdir` 没报错）。

**关键分辨**
| 报错 | 含义 |
|---|---|
| `command not found` | 命令名打错 / 没安装 |
| `No such file or directory` | 路径不存在 |

**解决**：用 Tab 补全（`cd gl<Tab>`、`tou<Tab>`），或用 `↑` 调出上一条改错。

---

### 问题 2 · `promtf "[%s]\"` 卡在续行状态 `>`

**现象**
```bash
$ promtf "[%s]\" my photos
>
> \back
> /bakc
> ^C
```

**原因**
1. `promtf` 拼错（应为 `printf`）
2. 末尾 `\"` 中的反斜杠把引号转义了，**字符串没有闭合**，bash 进入续行等待

**解决**：按 `Ctrl+C` 中断整条命令。

**概念区分**
| 位置 | 符号 | 含义 |
|---|---|---|
| **行首** | `>` | 续行等待符（命令没写完） |
| 命令中间 | `>` | 输出重定向 |
| 行首 | `#` | root 提示符的一部分 |

**教训**：命令敲到一半发现错了，先 `Ctrl+C` 取消，别硬着头皮往下敲。

---

### 问题 3 · 全角符号

- 把 `$` 打成全角 `￥`
- 字符串结尾用了中文引号 `“` 而不是 `"`，导致再次进入续行状态

**教训**：敲命令前**切英文输入法**。

---

### 问题 4 · `cut -d'"' -f2` 对没有引号的行会输出整行

**现象**：统计错误信息时，结果全是 `1`，每个字段都是完整日志行。

**原因**：GNU `cut` 的规则——**行里找不到分隔符时，原样输出整行**。`dockermgr` 打印的进程树里没有双引号，于是被整行吐出。

**解决**：改用 awk，并过滤字段数
```bash
awk -F'"' 'NF>1 {print $2}'
```
`NF>1` = 只有字段数大于 1（即真的含引号）才处理。

**同时理解 `-f2` 的真正含义**：日志结构是 `... level=error msg="错误内容"`，用 `"` 切分后第 2 段才是引号里的错误正文。

---

### 问题 5 · `find . -type f -size +1k` 没结果

**原因**：文件都太小（21、13、53 字节），`+1k` 是“大于 1024 字节”，无匹配 = 无输出，**命令没错**。

**验证方法**
```bash
dd if=/dev/zero of=big.bin bs=1M count=2
find . -type f -size +1M     # 能找到 ./big.bin
```

**单位后缀**：`+1k`（KB）、`+1M`（MB）、`+1G`（GB，找大文件直接用这个）。

---

### 问题 6 · `/vol/lab/w1` 路径笔误，还被 `2>/dev/null` 掩盖了

```bash
grep -r "fnos" /vol/lab/w1 2>/dev/null    # 什么都不输出，看不出问题
grep -r "fnos" /vol/lab/w1                # 报错直接指出路径错
```

**教训**：`2>/dev/null` 是给“已知且无害”的报错用的，**调试阶段先把报错亮出来**。

---

### 问题 7 · 实战发现：Docker 没有运行（**重要**）

**发现过程**：练习 10 搜日志时，看到每 5~10 秒刷一条：

```
level=error msg="runStats err:Cannot connect to the Docker daemon
 at unix:///var/run/docker.sock. Is the docker daemon running?"
```

**原因**：12/13 做 ACL 权限转换时停了 Docker，之后没有重新启动。`dsmgr` 一直重试、一直失败，往 syslog 灌了 **12865 条错误**。

**解决**
```bash
sudo systemctl start docker
systemctl is-active docker
docker info | grep "Docker Root Dir"
```

**验证故障是否真的停止**
```bash
sudo grep -c "Cannot connect to the Docker daemon" /var/log/syslog
sleep 60
sudo grep -c "Cannot connect to the Docker daemon" /var/log/syslog   # 数字不变 = 已修复
```

**附带发现**
- `/var/log/syslog.1` 已涨到 **51M**（日志轮转的历史文件）
- 错误时间分布：昨晚 23:5x 每分钟 12 条，今早 10:24 有 13 条 → 与 Docker 停机时间吻合

**意义**：**这是日志分析的第一个真实战果——不是去找问题，是数据把问题指出来。**

---

### 问题 8 · 权限显示异常

```bash
$ ls -l hello.sh
---x--x--x 1 admin Users 121 Dec 15 10:54 hello.sh
```

`chmod +x` 后只显示 `x`，其他位是 `-`。这是 **fnOS ACL 机制**的显示特性（和之前 `d---------` 同源），实际权限由 ACL 决定，不影响使用。

---

## 今日数据

| 项目 | 数值 |
|---|---|
| 错误总数（syslog） | 12865 条，主要由 Docker 停机产生 |
| 最大的日志文件 | `syslog.1` 51M |
| 脚本产出 | `hello.sh`、`t1.sh`、`t2.sh`、`args.sh`（待写） |
| 速查表条目 | 39 → 已补到 50 条 |

## 今日待办收尾

- [x] 练习 7–12 全部完成
- [x] 修复 Docker 未运行的故障
- [x] 搞清楚 `cut` 与 `awk` 在切分上的差别
- [ ] 明天开始前确认：`systemctl is-active docker` 显示 `active`
- [ ] 明天开始前确认：Docker 报错计数不再增长

---

# W1 Day2 · 2026-12-15 · 计划（练习 7–11）

## 要看的资料（20 分钟，不看视频）

| 资料 | 看哪几节 |
|---|---|
| [Shell 工具和脚本](https://missing-semester-cn.github.io/2020/shell-tools/) | 「查找文件」「查找代码」 |
| [课程概览与 shell](https://missing-semester-cn.github.io/2020/course-shell/) | 「通配符」「引号」「环境变量」 |

跳过：正则详解、脚本函数进阶、课后难题。

## 要做的实操（90 分钟）

| 时段 | 练习 | 内容 |
|---|---|---|
| 15 分钟 | 7 | 通配符 `*`、`{1..5}`、单双引号、带空格文件名 |
| 15 分钟 | 8 | `$PATH` `$?` `&&` `\|\|` `export` |
| 15 分钟 | 9 | `find` 按名字/类型/大小找 |
| 15 分钟 | 10 | `grep` 的 `-i -c -r -n -v -E` |
| 15 分钟 | 11 | 管道串联做一次日志统计 |
| 15 分钟 | 速查表 | 补到 20 条（W1 验收物） |

## 验收标准

- [ ] 能批量处理带空格的文件名
- [ ] 能解释 `&&` 和 `||` 的执行时机
- [ ] 能用 `find` 找出大于 1G 的文件
- [ ] 能用 `grep` 在日志里定位报错并统计条数
- [ ] 能说出「哪个时间段报错最多」
- [ ] 速查表 ≥ 20 条

---

# W1 Day3 · 2026-12-16 · 记录（脚本逻辑 + 进程服务）

## 今日目标

写出能用的脚本（参数、判断、循环、报告输出），并掌握进程与服务管理。

## 学习内容

| 模块 | 主题 | 掌握程度 |
|---|---|---|
| 练习 13 | 变量、`$1` 参数、`if`、`for`、`${1:-默认值}` | ✅ |
| 练习 14 | `bash -n` 语法检查、`bash -x` 逐行追踪 | ✅ |
| 综合项目 | `check-nas.sh` 巡检脚本（磁盘/Docker/Web/内存） | ✅ 跑通并生成报告 |
| 段 A | `ps aux`、`top`、`pgrep`、`kill`、`systemctl`、`ss -tlnp` | ✅（kill 待重做） |

## 今日产出

| 文件 | 作用 |
|---|---|
| `args.sh` | 演示 `$0 $1 $2 $# $@` |
| `check.sh` | `if [ -d ]` 判断目录是否存在 |
| `loop.sh` | `for` 循环遍历列表与数字区间 |
| `ping.sh` | 带默认值参数 + `curl` 检测 Web 服务 |
| `debug.sh` / `bug.sh` | 演示 `bash -x` 与空变量陷阱 |
| **`check-nas.sh`** | **巡检脚本：磁盘、Docker、Web、内存，输出到 report.txt** |

## 关键理解

### 1. `${1:-默认值}` 参数兜底

```bash
HOST="${1:-192.168.5.18}"
```
有传参用传的，没传或为空用默认值。实测：
```
./check-nas.sh 10.0.0.5   → HOST=10.0.0.5，PORT=5666（第 2 个没传，走默认）
```

### 2. `if [ -d "$DIR" ]` 的三条规矩

1. `[` 和 `]` **两边都要空格**（写成 `[-d` 或 `"$DIR"]` 会报 `missing ]`）
2. 变量**必须加双引号**，否则路径含空格会拆成两个参数
3. **变量为空时不加引号，判断结果会反过来**（`[ -d ]` 返回真！）

### 3. `{ ... } | tee 文件` 命令分组

`{ }` 把多条命令的输出合成一股，整体走管道；**普通管道只作用于紧挨着的那一条命令**。
去掉 `{ }` 的话，`report.txt` 里只会剩最后一行的内容。

### 4. 管道只搬 stdout，stderr 会绕过

实测现象：`docker ps` 那个模板报错**出现在屏幕上，却没进 `report.txt`**。

```
正常输出 → 1 号流 → 管道 → tee → 屏幕 + 文件
报错     → 2 号流 → 直接到屏幕（不经过管道）
```
想让报错也进报告：`} 2>&1 | tee "$REPORT"`

### 5. `bash -n` 与 `bash -x` 的分工

| 工具 | 解决 | 何时用 | 特点 |
|---|---|---|---|
| `bash -n` | 语法错（漏 `fi`、引号括号不配） | 脚本根本跑不起来 | 不执行，秒出 |
| `bash -x` | 逻辑错（变量为空、分支走错） | 能跑但结果不对 | 真执行，输出每步 |

口诀：**跑不起来用 -n，结果不对用 -x。**

`-x` 输出里的 `+` 只是**追踪前缀**，不代表语法正确。它的价值是显示**展开后的真实命令**：
```
脚本原文：if [ -d $TARGET ]; then
-x 输出： + '[' -d ']'         ← 变量是空的，一眼看穿 → 错误地走进"目录存在"分支
```

### 6. `kill` 的两个信号

| 命令 | 信号 | 行为 | 使用顺序 |
|---|---|---|---|
| `kill <PID>` | `-15` TERM | 礼貌请求退出，进程可保存数据 | **优先** |
| `kill -9 <PID>` | KILL | 强制杀死，无清理机会 | 前者无效时 |

**尖括号是占位符**，实际敲的是数字：`kill 45123`，不是 `kill <45123>`。

### 7. 排序里的 `-` 表示降序

| 写法 | 结果 |
|---|---|
| `ps aux --sort=-%mem \| head -6` | 内存**最多**的 6 个 ✅ |
| `ps aux --sort=%mem \| head -6` | 内存**最少**的 6 个（全反了） |

### 8. 端口的两种监听地址

| 地址 | 含义 |
|---|---|
| `0.0.0.0:5666` | 监听所有网卡，局域网可访问 |
| `127.0.0.1:5432` | 只有本机能连，外部访问不到（更安全） |

本机实测：80 / 443 / 5666 / 5667（nginx，fnOS Web）、22（sshd）、111（rpcbind）、49152（UPnP）对外开放；**PostgreSQL 5432 只绑本机**，这是正确做法。

### 9. `/dev/sdX` 名字会变

前天 `df` 显示根分区是 `/dev/sda2`，今天变成 `/dev/sdb2`——**重启后内核分配的设备名可能改变**。
所以 `/etc/fstab` 要用 **UUID** 而不是 `/dev/sdX`，否则重启后可能挂错盘。

### 10. `systemctl status` 会进分页模式

不加 `--no-pager` 时会进入 `less`，卡在 `(END)` 等你按 **`q`**。和 `man` 是同一个坑。

---

## 今日遇到的问题

### 问题 1 · `for i in {1..}` 少了结束值

**现象**
```bash
for i in {1..}; do echo "第 $i 次"; done
第 {1..} 次              ← 只循环一次，i 是字符串
```
**原因**：花括号展开需要「起点..终点」两个值，只有起点时不展开，`{1..}` 被当成普通字符串。
**解决**：`{1..3}`。**教训**：花括号两端都要有值。

### 问题 2 · `ping` 报 Operation not permitted（**重要**）

**现象**
```bash
$ ping -c 1 127.0.0.1
ping: socket: Operation not permitted
ping: => missing cap_net_raw+p capability or setuid?
```
**原因**：`ping` 需要原始套接字（特权操作），fnOS 上的 `/usr/bin/ping` 没有 setuid 位、也没有 `cap_net_raw` 能力，普通用户跑不了。

**影响**：`ping.sh` 把「没权限」（退出码 2）误判成「网络不通」，报了假警。

**解决**
```bash
sudo setcap cap_net_raw+ep $(which ping)
ping -c 1 -W 2 192.168.5.18     # 不加 sudo 也能通
```
（`getcap` 未安装，用实际 ping 效果验证即可）

**教训**
- **排错先拿到原始报错**，全丢进 `/dev/null` 就看不到原因
- 检查“服务是否活着”用 `curl` 比 `ping` 更准（ICMP 通 ≠ 服务在跑），而且不需要特权

### 问题 3 · 脚本第 2 行少个引号，报错却指向第 8 行

**现象**
```bash
HOST="${1:-192.168.5.18}      ← 少了结尾的 "
...
./ping.sh: line 8: syntax error near unexpected token `)'
```
**原因**：第 2 行的引号没闭合，把第 3 行的引号“吃掉”了，引号配对整体错位，bash 在第 8 行才撞到语法错误。
**教训**：**报错位置常常不是真正的错误位置**。引号/括号不配，错误会漂移。
排查方法：`cat -n 文件`，逐行数双引号是否为偶数个。

### 问题 4 · Docker 模板字段大小写

**现象**
```
failed to execute template: ... can't evaluate field status in type *formatter.ContainerContext
```
**原因**：写了 `{{.status}}`，正确是 `{{.Status}}`（Docker 模板字段**区分大小写**）。
**解决**：`sed -i 's/{{.status}}/{{.Status}}/' check-nas.sh` + 补 `chmod +x`。
**教训**：看到 `can't evaluate field xxx` → 第一反应查大小写。

### 问题 5 · `sed -i` 改脚本后执行权限丢失（**再次踩到**）

```bash
sed -i '...' check.sh
./check.sh
-bash: ./check.sh: Permission denied
```
**原因**：`sed -i` 是「新建临时文件 + 替换原文件」，新文件按默认权限 644 创建，**`x` 位丢了**。
**解决**：`chmod +x check.sh`。
**规律**：改完脚本跑不了 → 先 `ls -l` 看有没有 `x`。

### 问题 6 · 把占位符尖括号当命令敲

```bash
kill<45079>          → syntax error near unexpected token `45079'
kill -9 <45079>      → 同样报错
```
**原因**：教程里的 `<PID>` 是「请替换成实际数字」的占位符；`<` 在 bash 里还是输入重定向符号。
**解决**：`kill 45079`。
**教训**：以后见到 `<用户名>` `<文件名>` `<端口>` 这类写法，都是填空提示，不要照抄符号。

### 问题 7 · `grep -v grep` 单独执行会卡住

**现象**：只敲 `grep -v grep` 后终端不动，最后用 `Ctrl+C` 退出。
**原因**：`grep` 没给文件名时会从**标准输入**读，于是等着键盘。
**正确用法**：接在管道里 —— `ps aux | grep sleep | grep -v grep`。

### 问题 8 · 用 Ctrl+C 打断了 `systemctl restart docker`

**原因**：重启服务要 5~30 秒，期间无输出，看起来像卡住。
**教训**：`systemctl restart` 不要中断；想确认结果，另开窗口或稍后跑 `systemctl is-active docker`。

### 问题 9 · 若干笔误

| 敲的 | 应该是 | 报错 |
|---|---|---|
| `./ check-nas.sh` | `./check-nas.sh` | `./: Is a directory` |
| `car report.txt` | `cat report.txt` | `car: command not found` |
| `./debug` | `./debug.sh` | `No such file or directory` |
| `gprep` | `pgrep` | `command not found` |
| `if [ -d "$DIR"]` | `if [ -d "$DIR" ]` | `missing ]` |

**减少笔误的办法**：Tab 补全 + `↑` 调历史命令改错。

### 问题 10 · `grep -c` 因大小写返回 0

```bash
sudo grep -c "cannot connect to the docker daemon" /var/log/syslog
0
```
**原因**：日志里是 `Cannot`（大写），`grep` 默认区分大小写。
**解决**：加 `-i`。**教训**：`grep` 不加 `-i` 会漏，而且漏得悄无声息。

---

## 今日数据

| 项目 | 数值 |
|---|---|
| 系统负载 | load average 0.05（基本空闲） |
| 内存 | 总计 7.2G，已用 1.5G，可用 5.7G |
| Swap | 4.0G，使用 0 |
| 根分区 | 20G，已用 13G（69%） |
| /vol2 | 2.8T，已用 57G（3%） |
| 最占内存的进程 | `trim-photos` 183MB（2.4%） |
| 最占 CPU 的进程 | `trim` / `trim-photos` 各约 2% |

## 今日待办收尾

- [x] 练习 13、14 完成
- [x] `check-nas.sh` 项目跑通，报告写入 `report.txt`
- [x] 修复 ping 权限（setcap）
- [x] 修掉 Docker 模板大小写 bug
- [ ] **待补**：`kill` 练习重做（用正确写法 `kill 数字`）
- [ ] **待补**：段 B（`less`、`tail -f`）、段 C（`scp`、`vim`、`chmod 数字`）

---

# W1 Day4 · 2026-12-17 · 计划

## 上午：补完 W1 剩余知识点（60 分钟）

| 时段 | 内容 | 命令 |
|---|---|---|
| 15 分钟 | 补做 kill 练习 | `sleep 300 &` → `pgrep sleep` → `kill 数字` |
| 15 分钟 | 分页看文件 | `less /var/log/syslog`（`q` 退出、`/` 搜索、`G` 到底） |
| 15 分钟 | 实时看日志 | `tail -f /var/log/syslog`（另开窗口制造事件观察滚动） |
| 15 分钟 | 数字权限 | `chmod 644` / `755` / `600`，用 `ls -l` 验证 |

## 下午：传文件与编辑（60 分钟）

| 内容 | 命令 | 用途 |
|---|---|---|
| 传文件 | `scp 文件 admin@192.168.5.18:/vol2/` | Windows ↔ NAS |
| 下载文件 | `scp admin@192.168.5.18:/vol2/x.txt .` | 反向 |
| 编辑文件 | `vim` 基础：`i` 输入、`Esc`、`:wq` 保存、`:q!` 放弃 | 改配置文件 |
| 查看大文件 | `head` / `tail` / `wc -l` 组合 | 快速了解文件 |

## 验收标准

- [ ] 能用 `kill` 正确终止进程（不用尖括号）
- [ ] 能用 `less` 打开大日志并搜索关键词
- [ ] 能用 `tail -f` 实时观察日志变化
- [ ] 能说出 `chmod 600` 和 `chmod 644` 的区别
- [ ] 能双向 `scp` 传文件
- [ ] 会用 `vim` 修改并保存一个文件

## 周复盘提醒

W1 共 7 天（12/14–12/20），已完成 3 天。周日（12/20）要对照 W1 验收标准打勾，并整理速查表定稿。

---

# 问题库（按现象查）

| 现象 | 原因 | 解决 |
|---|---|---|
| `No such file or directory` | 路径不存在 / 拼写错 / 大小写错 | `pwd` → `ls` → `ls 目标路径` |
| `cannot access '-'` | 把 `-d` 打成 `-` | 用 `ls -d */` |
| `Permission denied` | 权限不够（常见 root:adm 的日志） | 加 `sudo` |
| `invalid option` | 选项名打错（`1` vs `l`，`_` vs `-`） | 核对字母 |
| `command not found` | 没装 / 不在 PATH / 拼写错 | `which` `type` 查 |
| `Is a directory` | 把目录当文件用 | 补具体文件名 |
| `cannot remove ... Is a directory` | 用 `rm` 删目录 | 改 `rm -r` |
| `d---------` 权限全空 | fnOS ACL 机制导致的显示特性 | 正常，去网页后台看权限 |
| 终端像死机 | `man`/`less` 在等 `q` | 按 `q`，再不行 `Ctrl+C` |
| 密码输入无显示 | SSH 正常行为 | 输完直接回车 |

---

# 命令速查表（持续补充）

> W1 验收物，目标 20 条。练到哪补到哪。

| 命令 | 作用 | 记忆点 |
|---|---|---|
| `pwd` | 看当前目录 | print working directory |
| `ls` | 列目录 | list |
| `ls -l` | 长格式：权限/属主/大小/时间 | l = long |
| `ls -lh` | 长格式 + 易读大小 | h = human |
| `ls -la` | 含隐藏文件 | a = all |
| `ls -d */` | 只看目录本身 | d = directory |
| `cd -` | 回上一个目录 | 像返回键 |
| `cd ~` | 回家目录 | ~ = 家 |
| `cd ../..` | 往上两级 | 数斜杠 |
| `cat 文件` | 看小文件 | concatenate |
| `echo "x" > 文件` | 清空后写入 | 揉纸重写 |
| `echo "x" >> 文件` | 末尾追加 | 续写 |
| `cp 源 目标` | 复制 | copy |
| `mv 源 目标` | 移动/改名 | move |
| `rm 文件` | 删文件（无回收站） | remove |
| `rm -r 目录` | 递归删目录 | r = recursive |
| `which 命令` | 查程序路径（builtin 查不到） | 只找文件 |
| `type 命令` | 区分 builtin / 文件 / 别名 | 比 which 准 |
| `man 命令` | 看手册，`q` 退出 | manual |
| `命令 --help` | 简版帮助 | 轻量 |
| `tail -f 文件` | 实时跟踪日志 | f = follow |
| `grep -i 词 文件` | 搜内容忽略大小写 | i = ignore case |
| `grep -c` | 只数匹配行数 | c = count |
| `grep -n` | 显示行号 | n = number |
| `grep -v` | 反向匹配 | v = invert |
| `grep -r` | 递归搜目录 | r = recursive |
| `wc -l` | 数行数（字母 l） | l = lines |
| `head -5` | 前 5 行 | 头 |
| `tail -10` | 后 10 行 | 尾 |
| `tee 文件` | 一边存文件一边往下传 | 三通接头 |
| `find . -name "*.txt"` | 按名字找（引号必加） | name 要引号 |
| `find . -type f -size +1G` | 找大文件 | + 大于 |
| `du -sh 目录` | 目录占多大 | s = sum |
| `df -h` | 磁盘剩余空间 | f = filesystem |
| `ss -tlnp` | 查端口占用 | t tcp / l listen / n 数字 / p 进程 |
| `chmod +x 文件` | 加执行权限 | x = execute |
| `bash -n 脚本` | 只查语法 | n = noexec |
| `bash -x 脚本` | 逐行追踪调试 | x = xtrace |
| `bash 脚本` | 用 bash 执行，不需要 x 权限 | 脚本只是参数 |
| `./脚本` | 内核直接执行，需要 x 权限 | ./ 不能省 |
| `echo {1..5}` | 花括号展开成序列 | bash 功能，不依赖文件 |
| `echo "..."` | 双引号：变量会被替换 | 会解析 `$` |
| `echo '...'` | 单引号：原样输出 | 不解析 `$` |
| `cat > 文件 << 'EOF'` | heredoc 多行写入 | **引号必须加** |
| `chmod +x 文件` | 加执行权限 | x = execute |
| `chmod -x 文件` | 去掉执行权限 | 用来做对照实验 |
| `find . -size +1G` | 找大于 1G 的文件 | 单位后缀直接用，不用换算 |
| `find . -maxdepth 2` | 限制搜索深度 | 防止翻太深变慢 |
| `find . -exec ls -l {} \;` | 对结果执行命令 | `\;` 反斜杠必须有 |
| `awk -F'"' 'NF>1{print $2}'` | 按引号切分并跳过无引号行 | 比 cut 稳 |
| `cut -d'"' -f2` | 按字符切分取第 2 段 | **无分隔符时输出整行** |
| `sort \| uniq -c` | 统计重复次数 | **必须先 sort** |
| `sort -rn` | 数字倒序排列 | r = reverse, n = numeric |
| `du -h /var/log/* \| sort -hr` | 找出最占空间的文件 | 清理前必看 |
| `systemctl is-active docker` | 查服务是否在跑 | active / inactive |
| `systemctl start docker` | 启动服务 | 也可用 restart |
| `export 变量=值` | 定义环境变量 | **关窗口就失效** |
| `source ~/.bashrc` | 让配置立刻生效 | 不用重新登录 |
| `printf '[%s]\n' 参数` | 按格式打印，看清参数边界 | 调试验证参数 |
| `HOST="${1:-默认值}"` | 参数兜底：没传就用默认 | `:-` 是默认值语法 |
| `if [ -d "$DIR" ]; then` | 判断目录存在 | `[ ]` 两边要空格，变量要引号 |
| `fi` / `done` | if / for 的结束标记 | 漏了就语法错 |
| `{ ... } \| tee 文件` | 命令分组后整体输出 | 不分组则只有最后一条进管道 |
| `ps aux --sort=-%mem` | 按内存降序 | `-` 表示倒序 |
| `ps aux \| grep 关键词 \| grep -v grep` | 查进程并排除自身 | `-v` 反向匹配 |
| `pgrep 名字` | 按名字查 PID | 比 ps+grep 干净 |
| `kill 数字` | 礼貌终止进程（TERM） | 尖括号是占位符，别照抄 |
| `kill -9 数字` | 强制杀死（KILL） | 最后手段，数据库慎用 |
| `top` | 实时监控，`q` 退出 | M 按内存排 / P 按 CPU 排 |
| `systemctl status 服务` | 看服务状态 | 加 `--no-pager` 免分页 |
| `systemctl is-active 服务` | 只输出 active/inactive | 脚本里好用 |
| `systemctl is-enabled 服务` | 是否开机自启 | enabled / disabled |
| `sudo systemctl restart 服务` | 重启服务 | 等 5~30 秒，别 Ctrl+C |
| `ss -tlnp` | 查监听端口 | 0.0.0.0 = 全网卡，127.0.0.1 = 仅本机 |
| `sudo setcap cap_net_raw+ep 路径` | 给程序加能力（修 ping） | 系统更新可能重置 |
| `date` / `$(date)` | 当前时间，命令替换 | 写报告常用 |
| `lsblk -f` | 看 UUID | fstab 用 UUID 而非 /dev/sdX |
| `sleep 300 &` | 后台跑，`&` 放后台 | 练习 kill 用 |
| `ctrl+c` | 中断当前命令 | 卡住时的第一反应 |
| `q` | 退出 man / less / top / 分页 | 终端"死机"多半是这个 |

---

# 每日记录模板

> 复制下面这段，改日期后追加到本文件末尾。

```markdown
# W1 DayN · 2026-12-XX · 主题

## 今日目标
（一句话）

## 学习内容
| 练习 | 主题 | 掌握程度 |
|---|---|---|
| N | xxx | ✅ / ⚠️ / ❌ |

## 关键理解
（今天真正搞懂的那件事，用一句话+一个例子）

## 今日遇到的问题
### 问题 X · 现象标题
**现象**
```bash
（原始报错，原样粘贴）
```
**原因**
（为什么会这样）
**解决**
（正确命令）
**教训**
（下次怎么避免）

## 今日待办收尾
- [ ] xxx

## 明天计划
（3~5 行）
```
