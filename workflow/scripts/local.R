library(lostruct)
f <- snakemake@input[['bcf']]
w <- vcf_windower(f, size=snakemake@params[['size']], type='snp')
p <- eigen_windows(w, k=snakemake@params[['k']])
r <- as.data.frame(win_ranges(w))
stopifnot(nrow(p)==nrow(r))
saveRDS(list(pcs=p, ranges=r, chrom=snakemake@wildcards[['chrom']]), snakemake@output[[1]])
