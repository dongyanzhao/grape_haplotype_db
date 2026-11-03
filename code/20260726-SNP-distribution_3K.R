# Load the 'scales' library
library(scales)
library(ggplot2)

data <- read.csv("/Users/dongyan.zhao/PycharmProjects/BI/grape_rhAmpSeq_converstion_dartag/note/20260727-grape-3K-markers-rm5NonPN40024-forGraph.csv")
# Create custom breaks for the x-axis labels (every 13Mb)
x_breaks <- seq(0, 34000000, by = 10000000)
#x_breaks <- c(x_breaks, 34000000)  # Add 114Mb as a custom break

# Create custom labels for the x-axis using the 'Mb' suffix
x_labels <- comma_format()(x_breaks / 1000000)
x_labels <- paste0(x_labels, "Mb")

#sub <- subset(raw_snp_info, raw_snp_info$Copy==1 )
#png(filename = 'DAl22-7535_SNP_locations_filtered_recommended_bias_0.5-2_updog_2990_SNPs_no_maf.png',res=300,units = 'in',width = '7.5', height='3.2')
ggplot(data,
       mapping = aes(x = Pos, y = Chr, group = as.factor(Chr), color = Category)) +
       geom_point(shape = 108, size = 5) + 
       labs(x = "Position", y = "Chromosomes", title = "Grape 3K DArTag genotyping panel",) +
       theme(plot.title = element_text(hjust=0.5, vjust=0.5, size = 14, face = 'bold'),
              axis.text = element_text(size = 14, color = "black"),
              axis.text.x.top = element_text(size = 14, color = "black"),
              axis.title = element_text(size = 14, color = "black"),
              legend.key.size = unit(1, 'cm'),
              legend.key.height = unit(0.8, 'cm'), 
              legend.text = element_text(size = 12, color = "black"),
              legend.title = element_text(size=14, face = 'bold', color = "black"),
              axis.ticks.length.x = unit(-0.15, "cm"),
              axis.ticks.margin = unit(0.1, "cm"),
              axis.line.x.top = element_line(color="black"),
              axis.line.y.left = element_line(color = "black"),
              panel.background = element_rect(fill="white")
              #plot.margin = margin(10, 45, 10, 10)
              ) +
        scale_x_continuous(
          breaks = x_breaks,     # Set custom breaks for x-axis labels
          labels = x_labels,     # Set custom labels with "Mb" suffixes
          position = "top",       # Move x-axis labels and ticks to the top
          expand = c(0,0),
          limits = c(0,34000000)
        )


# Load necessary libraries
library(ggplot2)
library(dplyr)

# 1. Define the ideal Y-axis order (chr19 at top, chr00 at bottom)
y_axis_order <- c(paste0("chr", sprintf("%02d", 1:19)), "chr00")

# 2. Transform the data to create numeric Y coordinates with offsets
# Make sure the dataframe name 'data' matches your actual dataframe variable
plot_data <- data %>%
  # Convert Chr to a factor, reversing the order so chr00 is at the bottom (Y=1)
  mutate(Chr_factor = factor(Chr, levels = rev(y_axis_order))) %>%
  # Convert the factor to a strict numeric value (1 through 20)
  mutate(Chr_num = as.numeric(Chr_factor)) %>%
  # Apply vertical offsets to split the categories into two rows
  mutate(Y_pos = case_when(
    Category %in% c("rhAmpSeq", "QTL") ~ Chr_num + 0.15,           # Top row
    Category %in% c("Muscadinia", "V. vinifera") ~ Chr_num - 0.15, # Bottom row
    TRUE ~ Chr_num # Fallback
  ))

# [NEW STEP] 3. Create a summary dataframe for the row labels (marker counts)
label_data <- plot_data %>%
  # Count markers per category on each row
  group_by(Chr_num, Y_pos, Category) %>%
  summarise(count = n(), .groups = "drop") %>%
  # Combine the categories into a single formatted string per row (e.g., "rhAmpSeq: 150 | QTL: 2")
  group_by(Chr_num, Y_pos) %>%
  summarise(
    label_text = paste(paste0(Category, ": ", count), collapse = " | "),
    .groups = "drop"
  )

# 4. Define DISTINCTIVE custom colors
# Names are mapped exactly to your dataset strings
custom_colors <- c(
  "Muscadinia"  = "#D55E00",  # Vermillion (Deep Orange)
  "V. vinifera" = "#009E73",  # Bluish Green
  "rhAmpSeq"    = "#0072B2",  # Strong Blue
  "QTL"         = "#000000"   # Solid Black
)

# 5. Generate the Plot
ggplot(mapping = aes(x = Pos, color = Category)) +

  # Faint guide lines behind the markers to group the rows by chromosome
  geom_hline(yintercept = 1:length(y_axis_order), color = "gray90", linewidth = 0.5) +

  # Plot the background markers on their respective calculated rows
  geom_point(
    data = subset(plot_data, Category != "QTL"),
    aes(y = Y_pos),
    shape = 108,
    size = 4,      # Slightly reduced size so the two rows don't touch
    alpha = 0.8    # Increased alpha for better color pop
  ) +

  # Plot the QTL markers ON TOP of the top row
  geom_point(
    data = subset(plot_data, Category == "QTL"),
    aes(y = Y_pos),
    shape = 108,
    size = 5,      # Larger size for visibility
    alpha = 1
  ) +

  # [NEW STEP] Add text labels for the counts at the end of each row
  geom_text(
    data = label_data,
    aes(x = 34500000, y = Y_pos, label = label_text), # X position set just beyond the last marker
    hjust = 0,               # Left-align the text so it expands outward
    size = 3.5,              # Font size for the labels
    color = "black",         # Neutral text color
    inherit.aes = FALSE      # Prevent ggplot from seeking the 'Category' color mapping
  ) +

  # Labels and title
  labs(
    x = "Position",
    y = "Chromosome",
    title = "Grape 3K DArTag Genotyping Panel"
  ) +

  # Clean, minimalist theme baseline
  theme_classic() +

  # Custom theme adjustments
  theme(
    plot.title = element_text(hjust = 0.5, vjust = 0.5, size = 16, face = 'bold'),
    axis.text = element_text(size = 14, color = "black"),
    axis.text.x.top = element_text(size = 14, color = "black", margin = margin(b = 5)),
    axis.title = element_text(size = 14, face = 'bold', color = "black"),
    legend.key.size = unit(1, 'cm'),
    legend.text = element_text(size = 14, color = "black"),
    legend.title = element_text(size = 14, face = 'bold', color = "black"),
    axis.ticks.length = unit(0.15, "cm"),
    axis.line = element_line(color = "black")
  ) +

  # X-Axis formatting
  scale_x_continuous(
    breaks = x_breaks,
    labels = x_labels,
    position = "top",
    expand = expansion(mult = c(0.01, 0.01)),
    limits = c(0, 40000000) # [NEW STEP] Increased upper limit from 34M to 48M to make space for the text
  ) +

  # Y-Axis Formatting (Re-mapping the numbers back to the Chromosome names)
  scale_y_continuous(
    breaks = 1:length(y_axis_order),
    labels = rev(y_axis_order),
    expand = expansion(add = c(0.5, 0.5)) # Adds padding to the top and bottom of the plot
  ) +

  # 6. Legend and Color Formatting
  scale_color_manual(
    values = custom_colors,
    # This forces the legend to display all 4 items exactly as spelled
    breaks = c("QTL", "rhAmpSeq", "Muscadinia", "V. vinifera")
  ) +

  # This overrides the alpha transparency in the legend so the keys are solid and easily readable
  guides(color = guide_legend(override.aes = list(alpha = 1, size = 6, shape = 108)))

# [NEW STEP] Output generation: width expanded from 10 to 12 to fit the new text annotations, and added suffix to filename
ggsave("/Users/dongyan.zhao/PycharmProjects/BI/grape_rhAmpSeq_converstion_dartag/note/20260727-grape-3K-markers-rm5NonPN40024-forGraph_counts.png", width = 16, height = 10, dpi = 300)




# Load necessary libraries
library(ggplot2)
library(dplyr)

# 1. Define the ideal Y-axis order (chr19 at top, chr00 at bottom)
y_axis_order <- c(paste0("chr", sprintf("%02d", 1:19)), "chr00")

# 2. Transform the data to create numeric Y coordinates with offsets
# Make sure the dataframe name 'data' matches your actual dataframe variable
plot_data <- data %>%
  # Convert Chr to a factor, reversing the order so chr00 is at the bottom (Y=1)
  mutate(Chr_factor = factor(Chr, levels = rev(y_axis_order))) %>%
  # Convert the factor to a strict numeric value (1 through 20)
  mutate(Chr_num = as.numeric(Chr_factor)) %>%
  # Apply vertical offsets to split the categories into two rows
  mutate(Y_pos = case_when(
    Category %in% c("rhAmpSeq", "QTL") ~ Chr_num + 0.15,           # Top row
    Category %in% c("Muscadinia", "V. vinifera") ~ Chr_num - 0.15, # Bottom row
    TRUE ~ Chr_num # Fallback
  ))

# 3. Define DISTINCTIVE custom colors
# Names are mapped exactly to your dataset strings
custom_colors <- c(
  "Muscadinia"  = "#D55E00",  # Vermillion (Deep Orange)
  "V. vinifera" = "#009E73",  # Bluish Green
  "rhAmpSeq"    = "#0072B2",  # Strong Blue
  "QTL"         = "#000000"   # Solid Black
)

# 4. Generate the Plot
ggplot(mapping = aes(x = Pos, color = Category)) +

  # Faint guide lines behind the markers to group the rows by chromosome
  geom_hline(yintercept = 1:length(y_axis_order), color = "gray90", linewidth = 0.5) +

  # Plot the background markers on their respective calculated rows
  geom_point(
    data = subset(plot_data, Category != "QTL"),
    aes(y = Y_pos),
    shape = 108,
    size = 4,      # Slightly reduced size so the two rows don't touch
    alpha = 0.8    # Increased alpha for better color pop
  ) +

  # Plot the QTL markers ON TOP of the top row
  geom_point(
    data = subset(plot_data, Category == "QTL"),
    aes(y = Y_pos),
    shape = 108,
    size = 5,      # Larger size for visibility
    alpha = 1
  ) +


  # Labels and title
  labs(
    x = "Position",
    y = "Chromosome",
    title = "Grape 3K DArTag Genotyping Panel"
  ) +

  # Clean, minimalist theme baseline
  theme_classic() +

  # Custom theme adjustments
  theme(
    plot.title = element_text(hjust = 0.5, vjust = 0.5, size = 16, face = 'bold'),
    axis.text = element_text(size = 14, color = "black"),
    axis.text.x.top = element_text(size = 14, color = "black", margin = margin(b = 5)),
    axis.title = element_text(size = 14, face = 'bold', color = "black"),
    legend.key.size = unit(1, 'cm'),
    legend.text = element_text(size = 14, color = "black"),
    legend.title = element_text(size = 14, face = 'bold', color = "black"),
    axis.ticks.length = unit(0.15, "cm"),
    axis.line = element_line(color = "black")
  ) +

  # X-Axis formatting
  scale_x_continuous(
    breaks = x_breaks,
    labels = x_labels,
    position = "top",
    expand = expansion(mult = c(0.01, 0.01)),
    limits = c(0, 34000000)
  ) +

  # Y-Axis Formatting (Re-mapping the numbers back to the Chromosome names)
  scale_y_continuous(
    breaks = 1:length(y_axis_order),
    labels = rev(y_axis_order),
    expand = expansion(add = c(0.5, 0.5)) # Adds padding to the top and bottom of the plot
  ) +

  # 5. Legend and Color Formatting
  scale_color_manual(
    values = custom_colors,
    # This forces the legend to display all 4 items exactly as spelled
    breaks = c("QTL", "rhAmpSeq", "Muscadinia", "V. vinifera")
  ) +

  # This overrides the alpha transparency in the legend so the keys are solid and easily readable
  guides(color = guide_legend(override.aes = list(alpha = 1, size = 6, shape = 108)))

ggsave("/Users/dongyan.zhao/PycharmProjects/BI/grape_rhAmpSeq_converstion_dartag/note/20260727-grape-3K-markers-rm5NonPN40024-forGraph.png", width = 10, height = 10, dpi = 300)






##################
## Subset "rhAmpSeq" markers
##################
sub_rh <- subset(sub, sub$Category=='rhAmpSeq' )
ggplot(sub_rh, 
       mapping = aes(x = Pos, y = Chr, group = as.factor(Chr))) +
       geom_point(shape = 108, size = 5, color="cyan3") + 
       labs(x = "Position", y = "Chromosomes", title = "rhAmpSeq SNPs",) +
       theme(plot.title = element_text(hjust=0.5, vjust=0.5, size = 14, face = 'bold'),
              axis.text = element_text(size = 14, color = "black"),
              axis.text.x.top = element_text(size = 14, color = "black"),
              axis.title = element_text(size = 14, color = "black"),
              legend.key.size = unit(1, 'cm'),
              legend.key.height = unit(0.8, 'cm'), 
              legend.text = element_text(size = 12, color = "black"),
              legend.title = element_text(size=14, face = 'bold', color = "black"),
              axis.ticks.length.x = unit(-0.15, "cm"),
              axis.ticks.margin = unit(0.1, "cm"),
              axis.line.x.top = element_line(color="black"),
              axis.line.y.left = element_line(color = "black"),
              panel.background = element_rect(fill="white")
              #plot.margin = margin(10, 45, 10, 10)
              ) +
        scale_x_continuous(
          breaks = x_breaks,     # Set custom breaks for x-axis labels
          labels = x_labels,     # Set custom labels with "Mb" suffixes
          position = "top",       # Move x-axis labels and ticks to the top
          expand = c(0,0),
          limits = c(0,34000000)
        )



##################
## Subset "vinifera" markers
##################
sub_vv <- subset(sub, sub$Category=='V. vinifera')
ggplot(sub_vv, 
       mapping = aes(x = Pos, y = Chr, group = as.factor(Chr))) +
       geom_point(shape = 108, size = 5, color="purple") + 
       labs(x = "Position", y = "Chromosomes", title = "V. vinifera SNPs",) +
       theme(plot.title = element_text(hjust=0.5, vjust=0.5, size = 14, face = 'bold'),
              axis.text = element_text(size = 14, color = "black"),
              axis.text.x.top = element_text(size = 14, color = "black"),
              axis.title = element_text(size = 14, color = "black"),
              legend.key.size = unit(1, 'cm'),
              legend.key.height = unit(0.8, 'cm'), 
              legend.text = element_text(size = 12, color = "black"),
              legend.title = element_text(size=14, face = 'bold', color = "black"),
              axis.ticks.length.x = unit(-0.15, "cm"),
              axis.ticks.margin = unit(0.1, "cm"),
              axis.line.x.top = element_line(color="black"),
              axis.line.y.left = element_line(color = "black"),
              panel.background = element_rect(fill="white")
              #plot.margin = margin(10, 45, 10, 10)
              ) +
        scale_x_continuous(
          breaks = x_breaks,     # Set custom breaks for x-axis labels
          labels = x_labels,     # Set custom labels with "Mb" suffixes
          position = "top",       # Move x-axis labels and ticks to the top
          expand = c(0,0),
          limits = c(0,34000000)
        )


##################
## Subset "Muscadine" markers
##################
sub_m <- subset(sub, sub$Category=='Muscadine')
ggplot(sub_m, 
       mapping = aes(x = Pos, y = Chr, group = as.factor(Chr))) +
       geom_point(shape = 108, size = 5, color="red") + 
       labs(x = "Position", y = "Chromosomes", title = "Muscadine SNPs",) +
       theme(plot.title = element_text(hjust=0.5, vjust=0.5, size = 14, face = 'bold'),
              axis.text = element_text(size = 14, color = "black"),
              axis.text.x.top = element_text(size = 14, color = "black"),
              axis.title = element_text(size = 14, color = "black"),
              legend.key.size = unit(1, 'cm'),
              legend.key.height = unit(0.8, 'cm'), 
              legend.text = element_text(size = 12, color = "black"),
              legend.title = element_text(size=14, face = 'bold', color = "black"),
              axis.ticks.length.x = unit(-0.15, "cm"),
              axis.ticks.margin = unit(0.1, "cm"),
              axis.line.x.top = element_line(color="black"),
              axis.line.y.left = element_line(color = "black"),
              panel.background = element_rect(fill="white")
              #plot.margin = margin(10, 45, 10, 10)
              ) +
        scale_x_continuous(
          breaks = x_breaks,     # Set custom breaks for x-axis labels
          labels = x_labels,     # Set custom labels with "Mb" suffixes
          position = "top",       # Move x-axis labels and ticks to the top
          expand = c(0,0),
          limits = c(0,34000000)
        )


##################
## Subset "QTL" markers
##################
sub_mv <- subset(sub, sub$Category=='QTL')
ggplot(sub_mv, 
       mapping = aes(x = Pos, y = Chr, group = as.factor(Chr))) +
       geom_point(shape = 108, size = 5, color="darkgreen") + 
       labs(x = "Position", y = "Chromosomes", title = "QTL SNPs",) +
       theme(plot.title = element_text(hjust=0.5, vjust=0.5, size = 14, face = 'bold'),
              axis.text = element_text(size = 14, color = "black"),
              axis.text.x.top = element_text(size = 14, color = "black"),
              axis.title = element_text(size = 14, color = "black"),
              legend.key.size = unit(1, 'cm'),
              legend.key.height = unit(0.8, 'cm'), 
              legend.text = element_text(size = 12, color = "black"),
              legend.title = element_text(size=14, face = 'bold', color = "black"),
              axis.ticks.length.x = unit(-0.15, "cm"),
              axis.ticks.margin = unit(0.1, "cm"),
              axis.line.x.top = element_line(color="black"),
              axis.line.y.left = element_line(color = "black"),
              panel.background = element_rect(fill="white")
              #plot.margin = margin(10, 45, 10, 10)
              ) +
        scale_x_continuous(
          breaks = x_breaks,     # Set custom breaks for x-axis labels
          labels = x_labels,     # Set custom labels with "Mb" suffixes
          position = "top",       # Move x-axis labels and ticks to the top
          expand = c(0,0),
          limits = c(0,34000000)
        )
