# 《R语言实战》第4章：图形初阶 学习笔记

> 主题：使用 `ggplot2` 创建统计图形。  
> 核心数据：`mosaicData` 包中的 `CPS85` 数据框。  


---

## 0. 本章学习目标

本章围绕 `ggplot2` 的基本图形语法展开，重点包括：

1. 认识 `ggplot2` 的图层式绘图思想。
2. 创建简单散点图，并逐步加入点、趋势线、分组、标尺、刻面、标签和主题。
3. 理解 `aes()` 中“映射”和几何对象参数中“常量设置”的区别。
4. 学会将图形保存为 R 对象，并导出为不同格式的图片文件。
5. 熟悉常见错误：括号遗漏、把常量错误地写入 `aes()`。

---

## 1. 环境准备与数据

本章使用 `mosaicData` 包中的 `CPS85` 数据框，以及 `ggplot2` 绘图包。`CPS85` 包含 1985 年“当前人口调查”中的 534 个雇员样本，字段包括薪资、人口特征和工作年限等。

### 书中代码：安装包

```r
install.packages(c("mosaicData", "ggplot2"))
```

> 学习提示：安装包只需执行一次；每次开启新的 R 会话时，仍然需要用 `library()` 加载包。

---

## 2. 使用 `ggplot2` 包创建图形

`ggplot2` 的基本思想是：先创建一个画布，再逐层添加图形元素。常见层次包括：

- 数据层：指定数据框，例如 `CPS85`。
- 映射层：用 `aes()` 指定变量如何映射到 x 轴、y 轴、颜色、形状、线型等视觉属性。
- 几何对象层：用 `geom_*()` 指定要画什么，例如点、线、柱、箱线图。
- 标尺层：用 `scale_*()` 控制坐标轴、颜色、刻度和标签。
- 分面层：用 `facet_*()` 按分类变量拆分小图。
- 标签层：用 `labs()` 添加标题、坐标轴名、图例名等。
- 主题层：用 `theme_*()` 控制背景、网格线、字体、图例位置等。

---

## 3. `ggplot()`：创建图形基础框架

`ggplot()` 至少需要两个信息：

1. 数据框。
2. 变量到图形属性的映射，放在 `aes()` 中。

### 书中代码：创建一个只有坐标轴的图形

```r
library(ggplot2)
library(mosaicData)
ggplot(data = CPS85, mapping = aes(x = exper, y = wage))
```

这段代码指定：

- x 轴：`exper`，工作年限。
- y 轴：`wage`，薪资。

但此时没有添加任何几何对象，因此图中只有坐标轴和背景网格，没有数据点。

---

## 4. `geom_*()`：添加几何对象

`ggplot()` 只创建图形框架，真正显示数据需要添加几何对象。几何对象函数通常以 `geom_` 开头。

### 常见 `geom_*()` 函数

| 函数 | 用途 | 常见选项 |
|---|---|---|
| `geom_bar()` | 条形图 | `color`, `fill`, `alpha` |
| `geom_boxplot()` | 箱线图 | `color`, `fill`, `alpha`, `notch`, `width` |
| `geom_density()` | 密度图 | `color`, `fill`, `alpha`, `linetype` |
| `geom_histogram()` | 直方图 | `color`, `fill`, `alpha`, `linetype`, `binwidth` |
| `geom_hline()` | 水平线 | `color`, `alpha`, `linetype`, `size` |
| `geom_jitter()` | 抖动点 | `color`, `alpha`, `shape`, `size` |
| `geom_line()` | 折线图 | `color`, `alpha`, `linetype`, `size` |
| `geom_point()` | 散点图 | `color`, `alpha`, `shape`, `size` |
| `geom_rug()` | 地毯图 | `sides`, `color` |
| `geom_smooth()` | 拟合曲线 | `method`, `formula`, `color`, `fill`, `linetype`, `size` |
| `geom_text()` | 文本注释 | `label`, `size` 等 |
| `geom_violin()` | 小提琴图 | `color`, `fill`, `alpha`, `linetype` |

### 书中代码：添加散点

```r
library(ggplot2)
library(mosaicData)
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage)) +
  geom_point()
```

这一步用 `geom_point()` 添加散点图，每个点代表一名雇员。

### 书中代码：删除异常高薪值后重新绘图

```r
CPS85 <- CPS85[CPS85$wage < 40,]
ggplot(data = CPS85, mapping = aes(x = exper, y = wage)) +
  geom_point()
```

这里过滤掉 `wage >= 40` 的极端值，使大部分样本更清晰地显示在图中。

### 书中代码：自定义点的颜色、透明度、大小和主题

```r
ggplot(data = CPS85, mapping = aes(x = exper, y = wage)) +
  geom_point(color = "cornflowerblue", alpha = .7, size = 1.5) +
  theme_bw()
```

参数含义：

- `color = "cornflowerblue"`：点的颜色为矢车菊蓝。
- `alpha = .7`：透明度为 0.7，可缓解重叠点问题。
- `size = 1.5`：控制点大小。
- `theme_bw()`：使用白底黑线主题。

---

## 5. 添加趋势线：`geom_smooth()`

散点图能显示变量间的局部关系，但如果想看整体趋势，可以加入拟合线。

### 书中代码：加入线性回归趋势线

```r
ggplot(data = CPS85, mapping = aes(x = exper, y = wage)) +
  geom_point(color = "cornflowerblue", alpha = .7, size = 1.5) +
  geom_smooth(method = "lm") +
  theme_bw()
```

- `method = "lm"` 表示使用线性模型拟合。
- 默认情况下，`geom_smooth()` 会显示置信区间。

### 我的理解

这张图回答的是：“工作年限增加时，薪资是否整体上升？”  
从图中可以观察到：工作年限和薪资之间似乎有轻微正相关，但点的离散程度很大，仅靠视觉不能得出严格因果结论。

---

## 6. 分组：用颜色、形状、线型表示第三个变量

在二维散点图中，可以用颜色、形状和线型加入第三个变量。本章用 `sex` 区分性别。

### 书中代码：按性别分组

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7, size = 1.5) +
  geom_smooth(method = "lm", se = FALSE, size = 1.5) +
  theme_bw()
```

代码含义：

- `color = sex`：不同性别用不同颜色。
- `shape = sex`：不同性别用不同点形状。
- `linetype = sex`：不同性别用不同拟合线型。
- `se = FALSE`：不显示拟合线置信区间，让图形更简洁。

### 我的理解

将 `sex` 同时映射到颜色、形状和线型，可以提高可读性。特别是在黑白打印时，颜色可能丢失，此时形状和线型仍能区分类别。

---

## 7. 标尺：控制坐标轴、刻度、标签和颜色

标尺函数通常以 `scale_` 开头，用来修改坐标轴、颜色、形状等视觉属性的显示方式。

### 常见标尺函数

| 函数 | 用途 |
|---|---|
| `scale_x_continuous()` | 控制连续型 x 轴的刻度、标签、范围等 |
| `scale_y_continuous()` | 控制连续型 y 轴的刻度、标签、范围等 |
| `scale_x_discrete()` | 控制离散型 x 轴 |
| `scale_y_discrete()` | 控制离散型 y 轴 |
| `scale_color_manual()` | 手动指定分类变量映射的颜色 |

### 书中代码：自定义 x 轴、y 轴和颜色

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape=sex, linetype=sex)) +
  geom_point(alpha = .7, size = 3) +
  geom_smooth(method = "lm", se = FALSE, size = 1.5) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5)) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  theme_bw()
```

说明：

- `seq(0, 60, 10)` 生成 0 到 60、间隔为 10 的刻度。
- `seq(0, 30, 5)` 生成 0 到 30、间隔为 5 的刻度。
- `scale_color_manual()` 手动指定性别分组颜色。

### 书中代码：用 `scales` 包把薪资标签显示为美元格式

```r
install.packages("scales")
```

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape=sex, linetype=sex)) +
  geom_point(alpha = .7, size = 3) +
  geom_smooth(method = "lm", se = FALSE, size = 1.5) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     label = scales::dollar) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  theme_bw()
```

> 兼容性备注：书中代码使用 `label = scales::dollar`。在较新的 `ggplot2` 版本中，如果出现参数警告或报错，可以改为 `labels = scales::dollar`。

---

## 8. 刻面：按分类变量拆分多个小图

当一个图中信息过多时，可以用刻面把数据按某个变量分成多个小图。本章用 `sector` 表示职业/行业类别。

### 常见刻面函数

| 语法 | 结果 |
|---|---|
| `facet_wrap(~var, ncol=n)` | 将变量 `var` 的每个水平排列成 n 列小图 |
| `facet_wrap(~var, nrow=n)` | 将变量 `var` 的每个水平排列成 n 行小图 |
| `facet_grid(rowvar~colvar)` | 按行变量和列变量组成二维刻面 |
| `facet_grid(rowvar~.)` | 只按行变量刻面 |
| `facet_grid(.~colvar)` | 只按列变量刻面 |

### 书中代码：按 `sector` 刻面

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     label = scales::dollar) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  facet_wrap(~sector) +
  theme_bw()
```

### 我的理解

刻面让我们看到：不同职业类别中，工作年限和薪资的关系可能不同。例如，一些行业中男性薪资随经验增长更明显，而某些服务类职业中这种关系并不明显。刻面的价值在于避免把所有类别混在一张图中造成误读。

---

## 9. 标签：让图形更容易解释

`labs()` 用于设置标题、副标题、图注、坐标轴标签、图例标题等。

### 书中代码：添加标题、副标题、图注、坐标轴名和图例名

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape=sex, linetype=sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     label = scales::dollar) +
  scale_color_manual(values = c("indianred3",
                                "cornflowerblue")) +
  facet_wrap(~sector) +
  labs(title = "Relationship between wages and experience",
       subtitle = "Current Population Survey",
       caption = "source: http://mosaic-web.org/",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender", shape = "Gender", linetype = "Gender") +
  theme_bw()
```

### 我的理解

一个合格的统计图不仅要“能画出来”，还要让读者不看代码也能理解：

- 图形研究的问题是什么？
- 数据来自哪里？
- 横轴、纵轴、图例分别代表什么？
- 单位是什么？

`labs()` 就是把这些解释信息写进图形本身。

---

## 10. 主题：控制图形外观

主题函数以 `theme_` 开头，控制背景、字体、网格线、图例位置等。书中前面使用 `theme_bw()`，最后演示了更简洁的 `theme_minimal()`。

### 书中代码：使用简洁主题

```r
ggplot(data = CPS85,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape=sex, linetype=sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     label = scales::dollar) +
  scale_color_manual(values = c("indianred3",
                                "cornflowerblue")) +
  facet_wrap(~sector) +
  labs(title = "Relationship between wages and experience",
       subtitle = "Current Population Survey",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender", shape = "Gender", linetype = "Gender") +
  theme_minimal()
```

### 我的理解

主题不是“装饰”，而是信息表达的一部分。对于正式报告，主题应服务于可读性，而不是为了炫技。`theme_minimal()` 常适合展示型图形，`theme_bw()` 常适合论文、报告或黑白打印。

---

## 11. `ggplot2` 包的三个重要细节

书中在 4.2 节强调了三个重要问题：

1. `data` 和 `mapping` 的位置。
2. 将图形作为 R 对象使用。
3. 保存图形。

---

## 12. `aes()` 放在哪里：全局映射与局部映射

### 12.1 全局映射：影响后续所有图层

如果把 `aes(color = sex)` 放在 `ggplot()` 中，那么后面的 `geom_point()` 和 `geom_smooth()` 都会按性别分组。

### 书中代码：全局映射颜色

```r
ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point(alpha = .7, size = 1.5) +
  geom_smooth(method = "lm", se = FALSE, size = 1) +
  scale_color_manual(values = c("lightblue", "midnightblue")) +
  theme_bw()
```

效果：点和趋势线都会按性别分组，因此会出现男性和女性各自的拟合线。

### 12.2 局部映射：只影响某一层

如果把 `aes(color = sex)` 放在 `geom_point()` 中，那么只有点按性别着色，趋势线仍然针对全部数据拟合一条线。

### 书中代码：局部映射颜色

```r
ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(aes(color = sex), alpha = .7, size = 1.5) +
  geom_smooth(method = "lm", se = FALSE, size = 1) +
  scale_color_manual(values = c("lightblue", "midnightblue")) +
  theme_bw()
```

### 我的理解

这部分非常关键：

- 放在 `ggplot()` 里的映射是“全局规则”。
- 放在某个 `geom_*()` 里的映射是“局部规则”。

如果想让所有层都按性别分组，就写在 `ggplot()` 里；如果只想让点分组、拟合线不分组，就写在 `geom_point()` 里。

---

## 13. 将图形作为 R 对象使用

`ggplot2` 图形可以保存为对象，再继续修改或打印。

### 书中代码清单 4-1：将 ggplot2 图形用作对象

```r
data(CPS85, package = "mosaicData")
CPS85 <- CPS85[CPS85$wage < 40,]

myplot <- ggplot(data = CPS85,
                 aes(x = exper, y = wage)) +
  geom_point()

myplot

myplot2 <- myplot + geom_point(size = 3, color = "blue")
myplot2

myplot + geom_smooth(method = "lm") +
  labs(title = "Mildly interesting graph")
```

代码步骤：

1. 准备数据并删除异常值。
2. 创建散点图并保存为 `myplot`。
3. 输入 `myplot` 显示图形。
4. 在 `myplot` 基础上修改点大小和颜色，保存为 `myplot2`。
5. 在原图基础上临时添加趋势线和标题。

### 我的理解

把图形保存为对象非常适合迭代式探索：

- 先保存基础图。
- 后续不断叠加图层。
- 可以保留不同版本，便于比较。
- 不必每次从头写完整代码。

---

## 14. 保存图形

可以通过 RStudio 图形窗口导出，也可以用 `ggsave()` 在代码中保存图形。代码方式更可复现。

### 书中代码：保存指定图形对象

```r
ggsave(file="mygraph.png", plot=myplot, width=5, height=4)
```

说明：

- `file`：文件名和格式。
- `plot`：要保存的图形对象。
- `width` 和 `height`：图片宽高，单位通常为英寸。

### 常见图片格式

| 扩展名 | 格式 | 特点 |
|---|---|---|
| `pdf` | 便携式文档格式 | 矢量格式，适合论文和报告 |
| `jpeg` | JPEG | 适合照片 |
| `tiff` | 标签图像文件格式 | 常用于高质量图片 |
| `png` | 便携式网络图片 | 网页常用格式 |
| `svg` | 可伸缩矢量图形 | 矢量格式，适合网页和编辑 |
| `wmf` | Windows 元文件 | 适合 Microsoft Office 中缩放 |

### 书中代码：保存最近创建的图形

```r
ggplot(data=mtcars, aes(x=mpg)) + geom_histogram()
ggsave(file="mygraph.pdf")
```

### 书中代码：查看帮助

```r
help(ggsave)
```

### 我的理解

保存图形时要先想清楚用途：

- 论文或报告：优先考虑 `pdf` 或 `svg`。
- 网页或普通展示：优先考虑 `png`。
- Office 文档：可以考虑 `wmf`，但跨平台兼容性要注意。

---

## 15. 常见错误

### 错误 1：漏写括号

### 书中错误代码

```r
ggplot(CPS85, aes(x = exper, y = wage, color = sex) +
  geom_point()
```

问题在于第一行末尾少了一个右括号。正确的写法应是：

```r
ggplot(CPS85, aes(x = exper, y = wage, color = sex)) +
  geom_point()
```

### 错误 2：把常量写进 `aes()`

### 书中错误代码

```r
ggplot(CPS85, aes(x = exper, y = wage, color = "blue")) +
  geom_point()
```

这段代码的问题是：`aes()` 用于变量映射，而不是常量设置。`color = "blue"` 放进 `aes()` 后，`ggplot2` 会把字符串 `"blue"` 当成一个分类变量的水平，而不是直接把点画成蓝色。

### 书中正确代码

```r
ggplot(CPS85, aes(x = exper, y = wage)) +
  geom_point(color = "blue")
```

### 我的理解

区分映射和设置是学习 `ggplot2` 的关键：

| 需求 | 写法 | 位置 |
|---|---|---|
| 根据变量改变颜色 | `aes(color = sex)` | `aes()` 内 |
| 所有点都设为蓝色 | `color = "blue"` | `aes()` 外 |
| 根据变量改变点形状 | `aes(shape = sex)` | `aes()` 内 |
| 所有点大小固定 | `size = 1.5` | `aes()` 外 |

一句话记忆：**变量映射放进 `aes()`，常量设置放在 `aes()` 外。**

---

## 16. 本章知识小结

本章可以概括为一条 `ggplot2` 绘图流水线：

```r
ggplot(data = 数据框,
       mapping = aes(x = x变量, y = y变量, 其他映射)) +
  geom_几何对象() +
  scale_标尺函数() +
  facet_刻面函数() +
  labs(标签设置) +
  theme_主题函数()
```

核心结论：

1. `ggplot2` 是基于图层的绘图系统。
2. 散点图可以描述两个定量变量之间的关系。
3. 趋势线可以帮助观察总体关系，但不能替代统计检验。
4. 颜色、形状、线型、透明度、大小可以表达更多变量或改善可读性。
5. 刻面适合比较多个类别中的相同关系。
6. 标签和主题决定图形是否能被读者快速理解。
7. 图形对象可以继续修改，也可以保存为多种格式。
8. `aes()` 内是变量映射，`aes()` 外是固定设置。

---

## 17. 附加练习题

### 练习 1：复现基础散点图

使用 `CPS85` 数据，绘制工作年限和薪资的散点图。

要求：

- x 轴为 `exper`。
- y 轴为 `wage`。
- 使用 `geom_point()`。

参考代码框架：

```r
library(ggplot2)
library(mosaicData)

ggplot(data = CPS85, mapping = aes(x = exper, y = wage)) +
  geom_point()
```

思考：为什么只写 `ggplot()` 不会显示数据点？

---

### 练习 2：处理异常值

过滤掉 `wage >= 40` 的观测值，再重新绘制散点图。

参考代码框架：

```r
CPS85_clean <- CPS85[CPS85$wage < 40,]

ggplot(data = CPS85_clean, mapping = aes(x = exper, y = wage)) +
  geom_point()
```

思考：删除异常值会让图形更清晰，但是否可能丢失重要信息？什么时候应该保留异常值？

---

### 练习 3：调整散点外观

在散点图中设置：

- 点颜色为 `cornflowerblue`。
- 透明度为 `.6`。
- 点大小为 `2`。
- 使用 `theme_bw()`。

参考代码框架：

```r
ggplot(data = CPS85_clean, mapping = aes(x = exper, y = wage)) +
  geom_point(color = "cornflowerblue", alpha = .6, size = 2) +
  theme_bw()
```

思考：在点大量重叠时，`alpha` 为什么有用？

---

### 练习 4：添加趋势线

在散点图上添加线性拟合线。

要求：

- 使用 `geom_smooth(method = "lm")`。
- 尝试分别设置 `se = TRUE` 和 `se = FALSE`，比较图形差异。

参考代码框架：

```r
ggplot(data = CPS85_clean, mapping = aes(x = exper, y = wage)) +
  geom_point(alpha = .6) +
  geom_smooth(method = "lm", se = FALSE) +
  theme_bw()
```

思考：趋势线斜率为正是否等于“工作年限导致薪资上涨”？为什么？

---

### 练习 5：按性别分组

把 `sex` 映射到颜色、形状和线型。

参考代码框架：

```r
ggplot(data = CPS85_clean,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7, size = 1.5) +
  geom_smooth(method = "lm", se = FALSE) +
  theme_bw()
```

思考：在黑白打印的情况下，为什么只用颜色区分性别可能不够？

---

### 练习 6：自定义标尺

设置：

- x 轴刻度从 0 到 60，间隔 10。
- y 轴刻度从 0 到 30，间隔 5。
- y 轴标签显示为美元格式。

参考代码框架：

```r
ggplot(data = CPS85_clean,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7, size = 2) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     labels = scales::dollar) +
  theme_bw()
```

思考：坐标轴刻度会不会影响读者对趋势强弱的判断？

---

### 练习 7：按职业/行业刻面

使用 `facet_wrap(~sector)` 按 `sector` 拆分小图。

参考代码框架：

```r
ggplot(data = CPS85_clean,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~sector) +
  theme_bw()
```

思考：哪些行业中工作年限和薪资关系更明显？哪些行业中关系较弱？

---

### 练习 8：添加完整标签

为刻面图添加：

- 主标题。
- 副标题。
- 数据来源。
- x、y 轴标签。
- 图例标题。

参考代码框架：

```r
ggplot(data = CPS85_clean,
       mapping = aes(x = exper, y = wage,
                     color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~sector) +
  labs(title = "Relationship between wages and experience",
       subtitle = "Current Population Survey",
       caption = "source: mosaicData::CPS85",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender", shape = "Gender", linetype = "Gender") +
  theme_minimal()
```

思考：标题应该描述“图里有什么”，还是描述“你想让读者看到什么结论”？

---

### 练习 9：图形对象迭代

创建一个基础图对象 `p`，然后分别添加：

1. 蓝色大点。
2. 线性趋势线。
3. 标题。

参考代码框架：

```r
p <- ggplot(data = CPS85_clean, aes(x = exper, y = wage)) +
  geom_point()

p_blue <- p + geom_point(size = 3, color = "blue")

p_lm <- p +
  geom_smooth(method = "lm") +
  labs(title = "Wage and Experience")
```

思考：为什么把图保存成对象比一次性写很长的代码更方便？

---

### 练习 10：保存图形

把上一题的 `p_lm` 保存为 PNG 和 PDF。

参考代码框架：

```r
ggsave(file = "wage_experience.png", plot = p_lm, width = 6, height = 4)
ggsave(file = "wage_experience.pdf", plot = p_lm, width = 6, height = 4)
```

思考：什么时候选择位图格式，什么时候选择矢量格式？

---

### 练习 11：调试错误

指出下面代码的问题，并改正。

```r
ggplot(CPS85_clean, aes(x = exper, y = wage, color = "blue")) +
  geom_point()
```

参考答案：

```r
ggplot(CPS85_clean, aes(x = exper, y = wage)) +
  geom_point(color = "blue")
```

思考：为什么 `"blue"` 写在 `aes()` 里不会直接让点变蓝？

---

### 练习 12：拓展探索

请在 `CPS85_clean` 上尝试以下图形：

1. `wage` 的直方图。
2. 按 `sex` 分组的 `wage` 密度图。
3. 按 `sector` 展示 `wage` 分布的箱线图。
4. 工作年限与薪资的散点图，但用 `jitter` 缓解重叠。

参考代码示例：

```r
# 1. 薪资直方图
ggplot(CPS85_clean, aes(x = wage)) +
  geom_histogram(binwidth = 2) +
  theme_bw()

# 2. 按性别分组的薪资密度图
ggplot(CPS85_clean, aes(x = wage, fill = sex)) +
  geom_density(alpha = .4) +
  theme_bw()

# 3. 按行业展示薪资分布
ggplot(CPS85_clean, aes(x = sector, y = wage)) +
  geom_boxplot() +
  theme_bw()

# 4. 抖动散点图
ggplot(CPS85_clean, aes(x = exper, y = wage)) +
  geom_jitter(alpha = .5, width = .2, height = 0) +
  theme_bw()
```

思考：不同图形回答的问题有什么不同？散点图关注变量关系，直方图关注单变量分布，箱线图关注组间差异。

---

## 18. 进一步思考

### 18.1 可视化是探索，不是结论本身

本章通过图形看到了工作年限、薪资、性别和行业之间的可能关系。但图形主要用于发现模式和提出问题，不能直接替代统计建模和假设检验。

### 18.2 分组变量会改变解释角度

如果不分性别，只能看到总体关系；加入性别后，能看到不同群体的差异；再加入行业刻面后，又能看到行业结构对薪资关系的影响。这说明可视化分析中“分组方式”会直接影响结论。

### 18.3 图形设计应服务于读者理解

一个完整图形至少应回答：

- 数据是什么？
- 横轴和纵轴是什么？
- 单位是什么？
- 分组变量是什么？
- 读者应该关注什么模式？

因此，标签、图例、主题和刻度并不是可有可无的装饰，而是统计沟通的一部分。

### 18.4 写代码时要不断区分“映射”和“设置”

这是本章最容易犯错的地方：

- `aes(color = sex)`：颜色由变量 `sex` 决定。
- `color = "blue"`：颜色固定为蓝色。

理解这一点后，`ggplot2` 的大多数代码都会更容易读懂。

---

## 19. 本章复习清单

学习完本章后，可以用下面的问题检查自己是否掌握：

- [ ] 我能解释 `ggplot()`、`aes()`、`geom_*()` 各自的作用。
- [ ] 我能画出 `exper` 和 `wage` 的散点图。
- [ ] 我能用 `geom_smooth(method = "lm")` 添加线性趋势线。
- [ ] 我能用颜色、形状、线型表示分类变量。
- [ ] 我能用 `scale_x_continuous()` 和 `scale_y_continuous()` 控制坐标轴刻度。
- [ ] 我能用 `facet_wrap()` 创建刻面图。
- [ ] 我能用 `labs()` 添加标题、坐标轴名、图例名和图注。
- [ ] 我能用 `theme_bw()` 或 `theme_minimal()` 改变主题。
- [ ] 我能把图保存为对象，并用 `ggsave()` 导出。
- [ ] 我能判断什么时候该把参数写进 `aes()`，什么时候该写在 `aes()` 外。

---

## 20. 一份最终整合代码


```r
library(ggplot2)
library(mosaicData)

# 准备数据
CPS85 <- CPS85[CPS85$wage < 40,]

# 完整图形
p <- ggplot(data = CPS85,
            mapping = aes(x = exper, y = wage,
                          color = sex, shape = sex, linetype = sex)) +
  geom_point(alpha = .7) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_x_continuous(breaks = seq(0, 60, 10)) +
  scale_y_continuous(breaks = seq(0, 30, 5),
                     labels = scales::dollar) +
  scale_color_manual(values = c("indianred3", "cornflowerblue")) +
  facet_wrap(~sector) +
  labs(title = "Relationship between wages and experience",
       subtitle = "Current Population Survey",
       caption = "source: mosaicData::CPS85",
       x = "Years of Experience",
       y = "Hourly Wage",
       color = "Gender", shape = "Gender", linetype = "Gender") +
  theme_minimal()

p

ggsave(file = "cps85_wage_experience.png", plot = p, width = 8, height = 6)
```


