# 🎬 Movie Clustering Analysis in R

This project applies multiple clustering techniques to identify meaningful groupings in a large movies dataset.  
Using popularity, budget, revenue, runtime, vote average, and vote count, the analysis performs data cleaning, feature engineering, normalization, sampling, and clustering evaluation.

---

## 📌 Problem Statement

The goal is to cluster movies based on their numerical characteristics in order to uncover hidden data patterns.  
The dataset used is the **Millions of Movies** dataset from Kaggle.

Objective:  
**Process the dataset and apply clustering algorithms to identify meaningful movie segments.**

---

## 🔍 Key Steps

### **1. Data Cleaning**
- Removed blank titles  
- Removed duplicate movie IDs  
- Removed rows with missing runtime  
- Identified and removed outliers using the IQR method  
- Normalized all selected numerical features  

---

### **2. Feature Selection**
The following numerical features were used for clustering:  
`popularity`, `budget`, `revenue`, `runtime`, `vote_average`, `vote_count`

---

### **3. Sampling**
Because the dataset is extremely large, a representative sample of **5,000 movies** was used for clustering.

---

## 🤖 Clustering Methods

### **K-Means Clustering**
- Used SSE elbow plot to determine optimal number of clusters  
- Selected **5 clusters**  
- Visualized clusters across different feature combinations  
- Created boxplots to compare feature distributions between clusters  

---

### **Hierarchical Clustering**
- Used complete linkage method  
- Cut the dendrogram at **4 clusters**  
- Evaluated cluster quality using silhouette analysis  
- Included dissimilarity plots to study distance patterns  

---

### **DBSCAN**
- Used kNN-distance plot to determine epsilon  
- Identified dense regions and outlier points  
- Visualized DBSCAN clusters across feature scatter plots  

---

## 🧰 Tools Used
- **R**  
- ggplot2  
- dbscan  
- factoextra  
- cluster  
- seriation  

---

## 📈 Summary

This analysis reveals underlying structure in movie data using unsupervised learning methods.  
Each clustering technique provides unique insights into how movies group based on popularity, ratings, financial metrics, and runtime.

The results help illustrate how data-driven segmentation can reveal trends that may support decision-making in areas like production planning, marketing strategy, or viewer analytics.


