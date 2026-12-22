# adestr (1.0.0)

* Email: <mailto:meis@imbi.uni-heidelberg.de>
* GitHub mirror: <https://github.com/cran/adestr>

Run `revdepcheck::revdep_details(, "adestr")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘IntervalEstimator-class.Rd’ ‘PValue-class.Rd’
         ‘PointEstimator-class.Rd’ ‘analyze.R’ ‘estimators.R’
         ‘evaluate_estimator.R’ ‘fisher_information.R’
         ‘integrate_over_sample_space.R’ ‘mle_distribution.R’ ‘n2c2_helpers.R’
         ‘plot.R’ ‘print.R’ ‘reference_implementation.R’
     ```

# AlpsNMR (4.16.0)

* GitHub: <https://github.com/sipss/AlpsNMR>
* Email: <mailto:sergioller@gmail.com>

Run `revdepcheck::revdep_details(, "AlpsNMR")` for more info

## In both

*   checking examples ... ERROR
     ```
     ...
     > plot(dataset_1D, chemshift_range = range_without_peaks)
     > baselineThresh <- nmr_baseline_threshold(dataset_1D, range_without_peaks = range_without_peaks)
     > # Plot to check the baseline estimations
     > nmr_baseline_threshold_plot(
     +     dataset_1D,
     +     baselineThresh,
     +     NMRExperiment = "all",
     +     chemshift_range = range_without_peaks
     + )
     > 
     > # 1.Peak detection in the dataset.
     > peak_data <- nmr_detect_peaks(
     +     dataset_1D,
     +     nDivRange_ppm = 0.1, # Size of detection segments
     +     scales = seq(1, 16, 2),
     +     baselineThresh = NULL, # Minimum peak intensity
     +     SNR.Th = 4, # Signal to noise ratio
     +     range_without_peaks = range_without_peaks, # To estimate
     + )
     Error: BiocParallel errors
       2 remote errors, element index: 1, 3
       1 unevaluated and other errors
       first remote error:
     Error: object ‘html_session’ is not exported by 'namespace:rvest'
     Execution halted
     ```

*   checking tests ...
     ```
     ...
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Error ('test-peak_detection.R:8:5'): nmr_detect_peaks & nmr_align_find_ref & nmr_align & nmr_integrate_peak_position works ──
       <bplist_error/bperror/error/condition>
       Error: BiocParallel errors
         2 remote errors, element index: 1, 3
         1 unevaluated and other errors
         first remote error:
       Error: object 'html_session' is not exported by 'namespace:rvest'
       
       Backtrace:
           ▆
        1. └─AlpsNMR::nmr_detect_peaks(...) at test-peak_detection.R:8:5
        2.   ├─BiocParallel::bpmapply(...) at AlpsNMR/R/nmr_detect_peaks_align.R:179:5
        3.   └─BiocParallel::bpmapply(...)
        4.     ├─BiocParallel::bpmapply(...)
        5.     └─BiocParallel::bpmapply(...)
        6.       ├─BiocParallel::bplapply(...)
        7.       └─BiocParallel::bplapply(...)
        8.         └─BiocParallel:::.bpinit(...)
       
       [ FAIL 1 | WARN 1 | SKIP 1 | PASS 86 ]
       Error:
       ! Test failures.
       Execution halted
     ```

*   checking re-building of vignette outputs ... WARNING
     ```
     ...
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     
     Error: processing vignette 'Vig01b-introduction-to-alpsnmr-old-api.Rmd' failed with diagnostics:
     BiocParallel errors
       2 remote errors, element index: 1, 3
       1 unevaluated and other errors
       first remote error:
     Error: object ‘html_session’ is not exported by 'namespace:rvest'
     
     --- failed re-building ‘Vig01b-introduction-to-alpsnmr-old-api.Rmd’
     
     --- re-building ‘Vig02-handling-metadata-and-annotations.Rmd’ using rmarkdown
     ! LaTeX Error: No counter 'none' defined.
     
     Error: processing vignette 'Vig02-handling-metadata-and-annotations.Rmd' failed with diagnostics:
     LaTeX failed to compile /scratch/hb/revdep/progressr/checks/AlpsNMR/new/AlpsNMR.Rcheck/vign_test/AlpsNMR/vignettes/Vig02-handling-metadata-and-annotations.tex. See https://yihui.org/tinytex/r/#debugging for debugging tips. See Vig02-handling-metadata-and-annotations.log for more info.
     --- failed re-building ‘Vig02-handling-metadata-and-annotations.Rmd’
     
     SUMMARY: processing the following files failed:
       ‘Vig01-introduction-to-alpsnmr.Rmd’
       ‘Vig01b-introduction-to-alpsnmr-old-api.Rmd’
       ‘Vig02-handling-metadata-and-annotations.Rmd’
     
     Error: Vignette re-building failed.
     Execution halted
     ```

# baskexact (1.0.1)

* GitHub: <https://github.com/lbau7/baskexact>
* Email: <mailto:baumann@imbi.uni-heidelberg.de>
* GitHub mirror: <https://github.com/cran/baskexact>

Run `revdepcheck::revdep_details(, "baskexact")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespace in Imports field not imported from: ‘ggplot2’
       All declared Imports should be used.
     ```

# CrcBiomeScreen (1.2.0)

* GitHub: <https://github.com/omicsForestry/CrcBiomeScreen>
* Email: <mailto:ngzh5554@leeds.ac.uk>

Run `revdepcheck::revdep_details(, "CrcBiomeScreen")` for more info

## In both

*   checking package subdirectories ... NOTE
     ```
     Problems with news in ‘NEWS.md’:
       Cannot extract version info from the following section titles:
         Overview
         New Features
         Documentation and Testing
         Technical and Compliance Updates
         Future Plans
     ```

# crumble (0.1.2)

* Email: <mailto:ntwilliams.personal@gmail.com>
* GitHub mirror: <https://github.com/cran/crumble>

Run `revdepcheck::revdep_details(, "crumble")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.2.0 because package code uses the pipe
       placeholder syntax added in R 4.2.0.
       File(s) using such syntax:
         ‘helpers.R’
     ```

# cSEM (0.7.1)

* GitHub: <https://github.com/FloSchuberth/cSEM>
* Email: <mailto:f.schuberth@utwente.nl>
* GitHub mirror: <https://github.com/cran/cSEM>

Run `revdepcheck::revdep_details(, "cSEM")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespace in Imports field not imported from: ‘Rdpack’
       All declared Imports should be used.
     ```

# GSEAlens (1.0.0)

* GitHub: <https://github.com/DDL095/GSEAlens>
* Email: <mailto:sealgod@qq.com>

Run `revdepcheck::revdep_details(, "GSEAlens")` for more info

## In both

*   checking contents of ‘data’ directory ... WARNING
     ```
     Output for data("preprocessed_dds", package = "GSEAlens"):
       Warning: replacing previous import ‘S4Arrays::makeNindexFromArrayViewport’ by ‘DelayedArray::makeNindexFromArrayViewport’ when loading ‘SummarizedExperiment’
     Output for data("preprocessed_dds_se", package = "GSEAlens"):
       Warning: replacing previous import ‘S4Arrays::makeNindexFromArrayViewport’ by ‘DelayedArray::makeNindexFromArrayViewport’ when loading ‘SummarizedExperiment’
     ```

# pavo (2.10.0)

* GitHub: <https://github.com/rmaia/pavo>
* Email: <mailto:thomas.white026@gmail.com>
* GitHub mirror: <https://github.com/cran/pavo>

Run `revdepcheck::revdep_details(, "pavo")` for more info

## In both

*   checking whether package ‘pavo’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/hb/revdep/progressr/checks/pavo/new/pavo.Rcheck/00install.out’ for details.
     ```

# powRICLPM (0.2.1)

* GitHub: <https://github.com/JeroenDMulder/powRICLPM>
* Email: <mailto:j.d.mulder@uu.nl>
* GitHub mirror: <https://github.com/cran/powRICLPM>

Run `revdepcheck::revdep_details(, "powRICLPM")` for more info

## In both

*   checking DESCRIPTION meta-information ... NOTE
     ```
       Missing dependency on R >= 4.1.0 because package code uses the pipe
       |> or function shorthand \(...) syntax added in R 4.1.0.
       File(s) using such syntax:
         ‘save.R’
     ```

# PWIR (0.0.3.1)

* Email: <mailto:R.Haunschild@fkf.mpg.de>
* GitHub mirror: <https://github.com/cran/PWIR>

Run `revdepcheck::revdep_details(, "PWIR")` for more info

## In both

*   checking dependencies in R code ... NOTE
     ```
     Namespace in Imports field not imported from: ‘progressr’
       All declared Imports should be used.
     ```

# Rarr (2.2.2)

* GitHub: <https://github.com/Huber-group-EMBL/Rarr>
* Email: <mailto:hugo.gruson@embl.de>

Run `revdepcheck::revdep_details(, "Rarr")` for more info

## In both

*   checking for hidden files and directories ... NOTE
     ```
     ...
       inst/extdata/zarr_examples/metadata/consolidated.zarr/c/.zarray
       inst/extdata/zarr_examples/metadata/consolidated.zarr/c/.zattrs
       inst/extdata/zarr_examples/metadata/empty_consolidated.zarr/.zmetadata
       inst/extdata/zarr_examples/metadata/invalid_mixed.zarr/.zarray
       inst/extdata/zarr_examples/metadata/invalid_mixed.zarr/.zattrs
       inst/extdata/zarr_examples/metadata/invalid_mixed_consolidated.zarr/.zmetadata
       inst/extdata/zarr_examples/row-first/float16.zarr/.zarray
       inst/extdata/zarr_examples/row-first/float32.zarr/.zarray
       inst/extdata/zarr_examples/row-first/float64.zarr/.zarray
       inst/extdata/zarr_examples/row-first/int16.zarr/.zarray
       inst/extdata/zarr_examples/row-first/int32.zarr/.zarray
       inst/extdata/zarr_examples/row-first/int64.zarr/.zarray
       inst/extdata/zarr_examples/row-first/int64.zarr/.zattrs
       inst/extdata/zarr_examples/row-first/int8.zarr/.zarray
       inst/extdata/zarr_examples/row-first/other.zarr/.zarray
       inst/extdata/zarr_examples/row-first/string.zarr/.zarray
       inst/extdata/zarr_examples/row-first/uint32.zarr/.zarray
       inst/extdata/zarr_examples/row-first/uint64.zarr/.zarray
       inst/extdata/zarr_examples/row-first/uint8.zarr/.zarray
       inst/extdata/zarr_examples/scalar/scalar_v2.zarr/.zarray
       inst/extdata/zarr_examples/structured/common_type.zarr/.zarray
       inst/extdata/zarr_examples/structured/inconsistent_endian.zarr/.zarray
       inst/extdata/zarr_examples/structured/unicode.zarr/.zarray
     These were most likely included in error. See section ‘Package
     structure’ in the ‘Writing R Extensions’ manual.
     ```

*   checking files in ‘vignettes’ ... NOTE
     ```
     The following directory looks like a leftover from 'knitr':
       ‘figure’
     Please remove from your package.
     ```

# remiod (1.0.2)

* GitHub: <https://github.com/xsswang/remiod>
* Email: <mailto:xwang@imedacs.com>
* GitHub mirror: <https://github.com/cran/remiod>

Run `revdepcheck::revdep_details(, "remiod")` for more info

## In both

*   checking S3 generic/method consistency ... NOTE
     ```
     Mismatches for apparent methods not registered:
     rep:
       function(x, ...)
     rep.data.frame:
       function(x, times)
     See section ‘Registering S3 methods’ in the ‘Writing R Extensions’
     manual.
     ```

# stppSim (1.3.4)

* GitHub: <https://github.com/Manalytics/stppSim>
* Email: <mailto:monsuur2010@yahoo.com>
* GitHub mirror: <https://github.com/cran/stppSim>

Run `revdepcheck::revdep_details(, "stppSim")` for more info

## In both

*   checking whether package ‘stppSim’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/hb/revdep/progressr/checks/stppSim/new/stppSim.Rcheck/00install.out’ for details.
     ```

# vmeasur (0.1.4)

* Email: <mailto:jhuc964@aucklanduni.ac.nz>
* GitHub mirror: <https://github.com/cran/vmeasur>

Run `revdepcheck::revdep_details(, "vmeasur")` for more info

## In both

*   checking whether package ‘vmeasur’ can be installed ... WARNING
     ```
     Found the following significant warnings:
       Warning: no DISPLAY variable so Tk is not available
     See ‘/scratch/hb/revdep/progressr/checks/vmeasur/new/vmeasur.Rcheck/00install.out’ for details.
     ```

