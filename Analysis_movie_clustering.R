# Movie Clustering Analysis in R
# Author: Divyanshi Mishra

# Install packages once if needed
# install.packages("tidyverse")
# install.packages("factoextra")
# install.packages("cluster")
# install.packages("dbscan")

library(tidyverse)
library(factoextra)
library(cluster)
library(dbscan)

# --------------------------------------------------
# 1. Load data
# --------------------------------------------------

# Replace this path with your actual csv file
# For example "millions_of_movies.csv"
movies_raw <- read.csv("movies.csv", header = TRUE, stringsAsFactors = FALSE)

# Quick look
glimpse(movies_raw)

# --------------------------------------------------
# 2. Basic cleaning and feature selection
# --------------------------------------------------

# Keep only the features used for clustering
# These column names assume a standard movies dataset structure
# Update them if your file uses slightly different names

movies <- movies_raw %>%
  select(
    title,
    popularity,
    budget,
    revenue,
    runtime,
    vote_average,
    vote_count
  )

# Remove rows with missing values in selected columns
movies <- movies %>%
  filter(
    !is.na(popularity),
    !is.na(budget),
    !is.na(revenue),
    !is.na(runtime),
    !is.na(vote_average),
    !is.na(vote_count)
  )

# Remove blank titles if present
movies <- movies %>%
  filter(title != "")

# Remove duplicate titles
movies <- movies %>%
  distinct(title, .keep_all = TRUE)

# --------------------------------------------------
# 3. Remove extreme outliers using IQR
# --------------------------------------------------

remove_iqr_outliers <- function(x) {
  q1 <- quantile(x, 0.25, na.rm = TRUE)
  q3 <- quantile(x, 0.75, na.rm = TRUE)
  iqr_val <- q3 - q1
  lower <- q1 - 1.5 * iqr_val
  upper <- q3 + 1.5 * iqr_val
  x >= lower & x <= upper
}

movies <- movies %>%
  filter(
    remove_iqr_outliers(popularity),
    remove_iqr_outliers(runtime)
  )

# --------------------------------------------------
# 4. Create numeric feature matrix and scale it
# --------------------------------------------------

num_vars <- c("popularity", "budget", "revenue", "runtime", "vote_average", "vote_count")

movies_num <- movies %>%
  select(all_of(num_vars))

# Replace non positive or clearly invalid values if needed
movies_num <- movies_num %>%
  mutate(
    budget      = ifelse(budget < 0, NA, budget),
    revenue     = ifelse(revenue < 0, NA, revenue),
    runtime     = ifelse(runtime <= 0, NA, runtime),
    vote_count  = ifelse(vote_count < 0, NA, vote_count)
  )

movies_num <- na.omit(movies_num)

# Standardize features
movies_scaled <- scale(movies_num)

# Keep a data frame version with matching rows
movies_scaled_df <- as.data.frame(movies_scaled)

# --------------------------------------------------
# 5. Sampling for clustering (if the dataset is very large)
# --------------------------------------------------

set.seed(123)

n_total <- nrow(movies_scaled_df)
sample_size <- min(5000, n_total)

sample_idx <- sample(seq_len(n_total), size = sample_size)

movies_sample <- movies_scaled_df[sample_idx, ]

# --------------------------------------------------
# 6. K means clustering
# --------------------------------------------------

# Determine number of clusters using total within sum of squares
wss <- numeric(10)
for (k in 1:10) {
  km <- kmeans(movies_sample, centers = k, nstart = 20)
  wss[k] <- km$tot.withinss
}

# Plot elbow curve
plot(
  1:10,
  wss,
  type = "b",
  xlab = "Number of clusters K",
  ylab = "Total within cluster sum of squares",
  main = "Elbow method for K means"
)

# Choose K equal to 5 based on elbow
set.seed(123)
km5 <- kmeans(movies_sample, centers = 5, nstart = 50)

# Visualize clusters on first two principal components
fviz_cluster(km5, data = movies_sample,
             geom = "point",
             main = "K means clustering with K equal to 5")

# Boxplots by cluster for one example feature
cluster_df <- movies_sample %>%
  mutate(cluster = factor(km5$cluster))

cluster_df %>%
  ggplot(aes(x = cluster, y = popularity)) +
  geom_boxplot(fill = "lightblue") +
  labs(
    title = "Popularity by K means cluster",
    x = "Cluster",
    y = "Scaled popularity"
  )

# --------------------------------------------------
# 7. Hierarchical clustering
# --------------------------------------------------

# Compute distance matrix on the same sample
dist_mat <- dist(movies_sample, method = "euclidean")

hc_complete <- hclust(dist_mat, method = "complete")

plot(hc_complete,
     labels = FALSE,
     main = "Hierarchical clustering   complete linkage")

# Cut tree into 4 clusters
hc4 <- cutree(hc_complete, k = 4)

# Visualize clusters on principal components
fviz_cluster(list(data = movies_sample, cluster = hc4),
             geom = "point",
             main = "Hierarchical clustering with 4 clusters")

# Compute silhouette width
sil_hc <- silhouette(hc4, dist_mat)
plot(sil_hc, main = "Silhouette plot   hierarchical clustering")

# --------------------------------------------------
# 8. DBSCAN clustering
# --------------------------------------------------

# Use k nearest neighbor distance plot to inspect eps
kNNdistplot(movies_sample, k = 7)
abline(h = 0.8, col = "red", lty = 2)  # example threshold, adjust after inspecting plot

# Run DBSCAN
db <- dbscan(movies_sample, eps = 0.8, minPts = 7)

# Summary of DBSCAN clusters
table(db$cluster)

# Visualize DBSCAN clusters on first two principal components
fviz_cluster(list(data = movies_sample, cluster = db$cluster),
             geom = "point",
             main = "DBSCAN clustering")

# --------------------------------------------------
# 9. Simple summary of cluster sizes
# --------------------------------------------------

cat("K means cluster sizes", "\n")
print(km5$size)

cat("Hierarchical cluster sizes", "\n")
print(table(hc4))

cat("DBSCAN cluster sizes", "\n")
print(table(db$cluster))
