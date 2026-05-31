# chapter3_homework.R
# 《R语言实战》第三章：基本数据管理 课后作业

# 创建原始数据框
manager <- c(1, 2, 3, 4, 5)
date <- c("10/24/08", "10/28/08", "10/01/08", "10/12/08", "05/01/09")
country <- c("US", "US", "UK", "UK", "UK")
gender <- c("M", "F", "F", "M", "F")
age <- c(32, 45, 25, 39, 99)
q1 <- c(5, 3, 3, 3, 2)
q2 <- c(4, 5, 5, 3, 2)
q3 <- c(5, 2, 5, 4, 1)
q4 <- c(5, 5, 5, NA, 2)
q5 <- c(5, 5, 2, NA, 1)

leadership <- data.frame(manager, date, country, gender, age,
                         q1, q2, q3, q4, q5)

cat("\n原始数据框 leadership：\n")
print(leadership)

# 题目1
cat("\n题目1：查看前几行、数据结构和变量名称\n")
print(head(leadership))
str(leadership)
print(names(leadership))

# 题目2
cat("\n题目2：计算 q1 到 q5 的总分 total_score\n")
leadership$total_score <- rowSums(leadership[, c("q1", "q2", "q3", "q4", "q5")],
                                  na.rm = TRUE)
print(leadership[, c("manager", "q1", "q2", "q3", "q4", "q5", "total_score")])

# 题目3
cat("\n题目3：计算 q1 到 q5 的平均分 mean_score，忽略缺失值\n")
leadership$mean_score <- rowMeans(leadership[, c("q1", "q2", "q3", "q4", "q5")],
                                  na.rm = TRUE)
print(leadership[, c("manager", "total_score", "mean_score")])

# 题目4
cat("\n题目4：将 age 中等于 99 的值改为 NA\n")
leadership$age[leadership$age == 99] <- NA
print(leadership[, c("manager", "age")])

# 题目5
cat("\n题目5：根据 age 生成年龄分组变量 agecat\n")
leadership$agecat <- NA
leadership$agecat[leadership$age < 35] <- "Young"
leadership$agecat[leadership$age >= 35 & leadership$age <= 50] <- "Middle"
leadership$agecat[leadership$age > 50] <- "Senior"
print(leadership[, c("manager", "age", "agecat")])

# 题目6
cat("\n题目6：将 date 变量由字符型转换为日期型\n")
leadership$date <- as.Date(leadership$date, "%m/%d/%y")
print(leadership[, c("manager", "date")])
str(leadership$date)

# 题目7
cat("\n题目7：计算每条记录距离 2009-01-01 相差多少天\n")
leadership$days_to_2009 <- as.numeric(as.Date("2009-01-01") - leadership$date)
print(leadership[, c("manager", "date", "days_to_2009")])

# 题目8
cat("\n题目8：将 gender 转换为因子变量，并将 M 标记为 Male，将 F 标记为 Female\n")
leadership$gender <- factor(leadership$gender,
                            levels = c("M", "F"),
                            labels = c("Male", "Female"))
print(leadership[, c("manager", "gender")])
str(leadership$gender)

# 题目9
cat("\n题目9：统计每一列的缺失值数量\n")
missing_count <- colSums(is.na(leadership))
print(missing_count)

# 题目10
cat("\n题目10：删除含有缺失值的观测，生成 leadership_complete\n")
leadership_complete <- leadership[complete.cases(leadership), ]
print(leadership_complete)

# 题目11
cat("\n题目11：按照 age 从小到大排序，生成 leadership_age_order\n")
leadership_age_order <- leadership[order(leadership$age, na.last = TRUE), ]
print(leadership_age_order)

# 题目12
cat("\n题目12：按照 mean_score 从高到低排序，生成 leadership_score_order\n")
leadership_score_order <- leadership[order(leadership$mean_score, decreasing = TRUE), ]
print(leadership_score_order)

# 题目13
cat("\n题目13：筛选出年龄小于 40 岁的记录\n")
leadership_under40 <- leadership[!is.na(leadership$age) & leadership$age < 40, ]
print(leadership_under40)

# 题目14
cat("\n题目14：筛选出 gender 为 Female 且 mean_score 大于 4 的记录\n")
leadership_female_high <- leadership[leadership$gender == "Female" &
                                       leadership$mean_score > 4, ]
print(leadership_female_high)

# 题目15
cat("\n题目15：只保留指定变量，生成 leadership_sub\n")
leadership_sub <- leadership[, c("manager", "country", "gender", "age",
                                 "total_score", "mean_score")]
print(leadership_sub)

# 题目16
cat("\n题目16：将 manager 重命名为 managerID\n")
leadership_renamed <- leadership
names(leadership_renamed)[names(leadership_renamed) == "manager"] <- "managerID"
print(names(leadership_renamed))
print(leadership_renamed)

# 题目17
cat("\n题目17：加载 dplyr 包，使用管道完成数据整理\n")
if (!requireNamespace("dplyr", quietly = TRUE)) {
  install.packages("dplyr")
}
library(dplyr)

leadership_dplyr_basic <- leadership %>%
  mutate(
    age = ifelse(age == 99, NA, age),
    mean_score = rowMeans(across(q1:q5), na.rm = TRUE)
  ) %>%
  filter(!is.na(age)) %>%
  select(manager, country, gender, age, mean_score)

print(leadership_dplyr_basic)

# 题目18
cat("\n题目18：使用 mutate()、filter()、select() 和 arrange() 完成完整数据整理流程\n")
leadership_dplyr_result <- leadership %>%
  mutate(
    total_score = rowSums(across(q1:q5), na.rm = TRUE),
    mean_score = rowMeans(across(q1:q5), na.rm = TRUE)
  ) %>%
  filter(mean_score >= 4) %>%
  select(manager, gender, age, total_score, mean_score) %>%
  arrange(desc(mean_score))

print(leadership_dplyr_result)

# 题目19
cat("\n题目19：解释 mean(leadership$q4, na.rm = TRUE)\n")
cat("mean(leadership$q4, na.rm = TRUE) 表示计算 leadership 数据框中 q4 变量的平均值。\n")
cat("na.rm = TRUE 表示在计算平均值时删除或忽略 NA 缺失值；如果不写，结果通常会是 NA。\n")
print(mean(leadership$q4, na.rm = TRUE))

# 题目20
cat("\n题目20：说明 && 不能正确用于向量化判断，并给出正确写法\n")
cat("&& 只判断两个逻辑向量的第一个元素，适合单个 TRUE/FALSE 判断，不适合逐行筛选。\n")
cat("向量化判断应使用 &，这样可以对每一行分别进行判断。\n")
age_middle_logical <- leadership$age >= 35 & leadership$age <= 50
print(age_middle_logical)
leadership_middle_age <- leadership[!is.na(age_middle_logical) & age_middle_logical, ]
print(leadership_middle_age)

# 题目21
cat("\n题目21：将最终整理后的数据框保存为 CSV 文件 chapter3_result.csv\n")
write.csv(leadership_dplyr_result,
          file = "chapter3_result.csv",
          row.names = FALSE,
          fileEncoding = "UTF-8")
cat("CSV 文件已保存为 chapter3_result.csv\n")
