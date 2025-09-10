library(ggplot2)
library(patchwork)

pca_eigenvec_file <- "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pca_results/cogs_pca_results.eigenvec"

pca_data <- read.table(pca_eigenvec_file, header=FALSE, sep="\t", skip=1, stringsAsFactors=FALSE)

colnames(pca_data) <- c("FID", "IID", paste0("PC", 1:(ncol(pca_data)-2)))

plot_list <- list()

p1_p2 <- ggplot(pca_data, aes(x=PC1, y=PC2)) +
  geom_point(alpha=0.6, size=1.5) +
  labs(
    title="Principal Component 1 vs Principal Component 2",
    x="PC1",
    y="PC2"
  ) +
  theme_minimal()

plot_list[[1]] <- p1_p2

p1_p3 <- ggplot(pca_data, aes(x=PC1, y=PC3)) +
  geom_point(alpha=0.6, size=1.5) +
  labs(
    title="Principal Component 1 vs Principal Component 3",
    x="PC1",
    y="PC3"
  ) +
  theme_minimal()

plot_list[[2]] <- p1_p3

p1_p4 <- ggplot(pca_data, aes(x=PC1, y=PC4)) +
  geom_point(alpha=0.6, size=1.5) +
  labs(
    title="Principal Component 1 vs Principal Component 4",
    x="PC1",
    y="PC4"
  ) +
  theme_minimal()

plot_list[[3]] <- p1_p4

p1_p5 <- ggplot(pca_data, aes(x=PC1, y=PC5)) +
  geom_point(alpha=0.6, size=1.5) +
  labs(
    title="Principal Component 1 vs Principal Component 5",
    x="PC1",
    y="PC5"
  ) +
  theme_minimal()

plot_list[[4]] <- p1_p5

combined_plots <- wrap_plots(plot_list, ncol = 2)


output_pdf_file <- "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pca_results/pca_plots.pdf"
ggsave(output_pdf_file, combined_plots, width = 12, height = 10)
