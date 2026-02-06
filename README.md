# Vectorized Exponential

This repository contains the implementation of the vectorized exponential functions with correct
rounding associated to the paper submitted to ARITH 2026 titled "Correctly rounded vector
implementation of the exponential function in binary64 arithmetic".

# Structure of the repository

This repository contains the source code for the newly implemented vectorized and correctly-rounded
exponential function.

In the folder `gappa`, the scripts used to prove the error bounds on the polynomial approximations are present.

# Reproducing the measurements

A [Nix](https://lix.systems/) shell is provided for the reviewers to benefit from the exact software
used to compile the tests for the measurements.
The instructions to install the required software is at [https://lix.systems/install/](https://lix.systems/install/#new-installs),
and then running `nix-shell` at the root of this repository brings the required tools in the
current environment.

A [R](https://www.r-project.org/) file is provided to recreate the analysis done to produce the
different graphs shown in the paper.

The command used to run the timing tests is the following:

```bash
for i in 256 512 1024 2048 4096 8192 16384; do
    taskset 01 ./vector_tester exp 8 $i 131072 1 1 3;
done
```

It will produce a series of binary file containing the measurements for each combination of `(library, vector size)` and can be launched via `make run-tests`.

The `Analysis.Rmd` notebook allows to visualize the mean cycle count per call of the implemented exponential according to the 3 implementations tested and also to recreate the timing histograms.

# License and copyright

For the duration of the review process, all the code contained in this repository, except when
marked explicitely otherwise, is not licensable, and all the rights associated are kept to the
authors.
