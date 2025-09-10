library(ggplot2)
library(patchwork)
library(dplyr)

GENES <- c("CYP1A2", "CYP2D6", "CYP2C19", "CYP3A4", "CYP3A5")
BASE_RESULTS_DIR <- "/home/c.c24101646/Home/Dissertation/Data2/genetic_analysis/pypgx_results"
OUTPUT_DIR <- file.path(BASE_RESULTS_DIR, "plots")

dir.create(OUTPUT_DIR, showWarnings = FALSE, recursive = TRUE)

all_plots <- list()

phenotype_plot_order <- c(
    "Ultrarapid Metabolizer",
    "Rapid Metabolizer",
    "Normal Metabolizer",
    "Intermediate Metabolizer",
    "Poor Metabolizer",
    "Indeterminate",
    "Unknown",
    "No Call"
)

for (gene in GENES) {
    actual_phenotype_file <- file.path(BASE_RESULTS_DIR, paste0(gene, ".tsv"))

    if (!file.exists(actual_phenotype_file)) {
        cat(paste0("Warning: '", gene, ".tsv' not found at expected path: ", actual_phenotype_file, ". Skipping plotting for this gene.\n"))
        next
    }

    df_pheno_raw <- tryCatch({
        read.table(actual_phenotype_file, header = FALSE, sep = "\t", stringsAsFactors = FALSE, fill = TRUE, skip = 1)
    }, error = function(e) {
        return(NULL)
    })

    if (is.null(df_pheno_raw) || ncol(df_pheno_raw) < 3) {
        next
    }

    df_pheno <- df_pheno_raw %>%
        select(Sample = V1, Phenotype = V3)

    df_pheno$Phenotype <- as.character(df_pheno$Phenotype)

    df_pheno <- df_pheno %>%
        filter(Phenotype != "" & Phenotype != "No Call" & Phenotype != "Indeterminate" & Phenotype != "Unknown")

    if (nrow(df_pheno) == 0) {
        next
    }

    phenotype_counts <- df_pheno %>%
        count(Phenotype) %>%
        mutate(percentage = n / sum(n) * 100)

    phenotype_counts$Phenotype <- factor(phenotype_counts$Phenotype,
                                         levels = intersect(phenotype_plot_order, unique(phenotype_counts$Phenotype)))

    p <- ggplot(phenotype_counts, aes(x = Phenotype, y = percentage)) + # Removed fill = Phenotype from here
        geom_bar(stat = "identity", width = 0.7, fill = "steelblue") + # Added fill = "steelblue" here
        geom_text(aes(label = sprintf("%.1f%%", percentage)), vjust = -0.5, size = 3, color = "black") +
        labs(
            title = paste0("Metabolizer Phenotype Distribution for ", gene, "\n(Total Samples: ", sum(phenotype_counts$n), ")"),
            x = "Phenotype",
            y = "Percentage (%)"
            # Removed fill = "Phenotype" from labs as it's no longer mapped to an aesthetic
        ) +
        scale_y_continuous(limits = c(0, max(phenotype_counts$percentage) * 1.15)) +
        theme_minimal() +
        theme(
            axis.text.x = element_text(angle = 45, hjust = 1, size = 9),
            axis.title.x = element_text(size = 10, margin = margin(t = 10)),
            axis.title.y = element_text(size = 10, margin = margin(r = 10)),
            plot.title = element_text(hjust = 0.5, size = 12, face = "bold", margin = margin(b = 10)),
            legend.position = "none",
            panel.grid.major.x = element_blank(),
            panel.grid.minor.x = element_blank(),
            panel.background = element_rect(fill = "white", colour = NA),
            plot.background = element_rect(fill = "white", colour = NA)
        )

    all_plots[[gene]] <- p

    output_file_png <- file.path(OUTPUT_DIR, paste0(gene, "_phenotype_distribution.png"))
    ggsave(output_file_png, p, width = 6, height = 5, dpi = 300)
}

if (length(all_plots) > 0) {
    num_plots <- length(all_plots)
    plot_ncol <- min(2, num_plots)
    plot_height <- max(5, ceiling(num_plots / plot_ncol) * 5)

    combined_plot <- wrap_plots(all_plots, ncol = plot_ncol)
    output_file_pdf <- file.path(OUTPUT_DIR, "all_genes_phenotype_distributions.pdf")
    ggsave(output_file_pdf, combined_plot, width = 12, height = plot_height, dpi = 300)
    cat(paste0("Combined phenotype plots created: ", output_file_pdf, "\n"))
}
