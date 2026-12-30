#!/bin/bash
# STEP 10: compare the layer profiles of the time points (AFNI PTA, R)
#
# As in most layer-fMRI studies, the question is not how large the response is,
# but whether the DIFFERENCE between two conditions depends on the layer.
#
# Input:  statistics/time_course.tbl, statistics/time_points.tbl, statistics/time_windows.txt
# Output: profiles/rim_sulcus_time_points.png         response curves, layer profiles, differences,
#                                                     normalized profiles
#                                                     (mean and standard error of the 6 runs)
#         statistics/time_points_differences.txt      the numbers, with a paired t-test per layer.
#                                                     layer = slope: a line is fitted to the difference of
#                                                     each run, and its slope is tested against zero
#         statistics/PTA_{BOLD,VASO}_difference-stat.txt               early - late, see below
#         statistics/PTA_{BOLD,VASO}_difference_normalized-stat.txt    the same for normalized profiles
#
# Normalized: each profile is divided by the area under its curve (the sum of the 10 layers), run by run.
# This removes the overall response strength. What is left is the shape of the profile.
#
# How to read the PTA output:
#   (Intercept)   is there a difference between early and late, averaged over the layers?
#   s(layer)      does this difference depend on the layer?
# For normalized profiles only s(layer) is meaningful, the mean difference is zero by definition.
# PTA treats neighboring layers as independent, so its p-values can be too small. The slope test
# has one value per run and is more careful. Trust an effect if both agree.
#
# The 6 runs are from one participant. The errors show how reproducible the result is
# in this participant. They do not allow conclusions about other people.

cd "$(dirname "$0")/../statistics"

# the layers at which the fitted difference is evaluated
echo "run layer pred" > PTA_points.tbl
for layer in 1 2 3 4 5 6 7 8 9 10; do echo "R1 $layer difference"; done >> PTA_points.tbl

rm -f PTA_*_difference*.txt     # PTA does not replace existing results
for contrast in BOLD VASO; do for type in difference difference_normalized; do
  # early - late for each run and layer
  awk -v c=$contrast -v type=$type '
    BEGIN { print "run layer Value" }
    $2 == c { value[$3, $1, $4] = $5; area[$3, $1] += $5; runs[$1] = 1 }
    END {
      for (run in runs) for (layer = 1; layer <= 10; layer++) {
        e = value["early", run, layer]; l = value["late", run, layer]
        if (type == "difference_normalized") { e *= 100 / area["early", run]; l *= 100 / area["late", run] }
        print run, layer, e - l } }
  ' time_points.tbl > PTA_input.tbl

  PTA -prefix PTA_${contrast}_$type -input PTA_input.tbl  \
      -model 's(layer)+s(run,bs="re")' -vt run 's(run)' -Y Value \
      -prediction PTA_points.tbl
done; done
rm PTA_input.tbl PTA_points.tbl

Rscript - <<'EOF'
curve <- read.table("time_course.tbl", header = TRUE)
data  <- read.table("time_points.tbl", header = TRUE)
windows <- read.table("time_windows.txt", row.names = 1)     # first and last volume
get <- function(contrast, time) {        # matrix: 6 runs x 10 layers
  d <- data[data$contrast == contrast & data$timepoint == time, ]
  tapply(d$Value, list(d$run, d$layer), mean)
}
sem <- function(x) apply(x, 2, sd) / sqrt(nrow(x))
normalize <- function(x) 100 * x / rowSums(x)      # share of the area under the curve, for each run

plot_with_error <- function(x, sets, colors, title, xlab, ylab, stimulus = NULL) {
  symbols <- 14 + seq_along(sets)
  means <- sapply(sets, colMeans); errors <- sapply(sets, sem)
  limits <- range(0, means - errors, means + errors); limits[2] <- limits[2] + 0.18 * diff(limits)
  plot(NA, xlim = range(x), ylim = limits, main = title, xlab = xlab, ylab = ylab, las = 1)
  if (!is.null(stimulus)) rect(stimulus[1], par("usr")[3], stimulus[2], par("usr")[4], col = "gray92", border = NA)
  abline(h = 0, col = "gray60"); box()
  for (i in seq_along(sets)) {
    arrows(x, means[, i] - errors[, i], x, means[, i] + errors[, i], length = 0, col = colors[i])
    points(x, means[, i], type = "o", pch = symbols[i], col = colors[i], lwd = 2)
  }
  legend("topleft", names(sets), col = colors, pch = symbols, lwd = 2, bty = "n", ncol = length(sets),
         seg.len = 1.3, x.intersp = 0.5, text.width = max(strwidth(names(sets))))
}

png("../profiles/rim_sulcus_time_points.png", 2800, 1200, res = 150)
par(mfrow = c(2, 4), mar = c(4.5, 4.5, 2.5, 1), cex = 0.95)
result <- NULL
time_colors <- c("#d1495b", "#00798c", "#808080")
layer_axis <- "layer (1 = white matter, 10 = CSF)"
for (contrast in c("BOLD", "VASO")) {
  # response curves of three layer groups. Shaded: stimulus. Colored bars: the time points
  depth <- function(layers) {
    d <- curve[curve$contrast == contrast & curve$layer %in% layers, ]
    tapply(d$Value, list(d$run, d$volume), mean)
  }
  plot_with_error(1.844 * (0:31 + 0.5), list(deep = depth(1:3), middle = depth(4:6), upper = depth(7:9)),
                  c("#440154", "#21918c", "#e0a800"), paste(contrast, "response"), "time after stimulus onset (s)",
                  "signal change (%)", stimulus = c(0, 29.5))
  bottom <- par("usr")[3]
  segments(1.844 * windows[, 1], bottom, 1.844 * (windows[, 2] + 1), bottom, col = time_colors, lwd = 10, lend = 1)

  early <- get(contrast, "early"); late <- get(contrast, "late"); post <- get(contrast, "post")
  plot_with_error(1:10, list(early = early, late = late, post = post), time_colors,
                  paste(contrast, "layer profiles"), layer_axis, "signal change (%)")
  plot_with_error(1:10, list("early - late" = early - late), "black",
                  paste(contrast, "difference"), layer_axis, "difference (%)")
  plot_with_error(1:10, list(early = normalize(early), late = normalize(late)), time_colors[1:2],
                  paste(contrast, "normalized by the area"), layer_axis, "share of the area (%)")

  comparisons <- list("early-late" = early - late, "early-late_normalized" = normalize(early) - normalize(late), post = post)
  for (name in names(comparisons)) {
    x <- comparisons[[name]]
    x <- cbind(x, slope = apply(x, 1, function(run) coef(lm(run ~ seq_along(run)))[2]))
    result <- rbind(result, data.frame(contrast, comparison = name, layer = c(1:10, "slope"), mean = round(colMeans(x), 3),
                    sem = round(sem(x), 3), t = round(colMeans(x) / sem(x), 2),
                    p = signif(apply(x, 2, function(v) t.test(v)$p.value), 2)))
  }
}
invisible(dev.off())
write.table(result, "time_points_differences.txt", quote = FALSE, row.names = FALSE, sep = "\t")
EOF
