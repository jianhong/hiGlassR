# hiGlassR: A shiny App of HiGlass

## Overview

Using HiGlass js to create a shiny App.

## Installaton

To install `hiGlassR` package, start R (version "4.4") and enter:

```{r}
if (!require("BiocManager", quietly = TRUE))
    install.packages("BiocManager")

BiocManager::install('jianhong/hiGlassR')
```

Development version are available by:

```{r}

```

The dependency of this package is R (>= 4.4.0).

## Documentation

To view documentation of `hiGlassR`, start R and enter:

```{r}
browseVignettes('hiGlassR')
```

### Contributions and Support

If you would like to contribute to this package, the standard workflow
is as follows:

1.  Check that there isn’t already an issue about your idea in the
    [jianhong/hiGlassR/issues](https://github.com/jianhong/hiGlassR/issues)
    to avoid duplicating work. If there isn’t one already, please create
    one so that others know you’re working on this
2.  [Fork](https://help.github.com/en/github/getting-started-with-github/fork-a-repo)
    the [jianhong/hiGlassR](https://github.com/jianhong/hiGlassR)
    to your GitHub account
3.  Make the necessary changes / additions within your forked repository
    following [Bioconductor
    contribution](https://contributions.bioconductor.org/)
4.  Use `devtools::build` and `devtools::check` to check the package
    work properly.
5.  Submit a Pull Request against the `main` or current
    `RELEASE_VERSION` branch and wait for the code to be reviewed and
    merged.

If you’re not used to this workflow with git, you can start with some
[docs from
GitHub](https://help.github.com/en/github/collaborating-with-issues-and-pull-requests)
or even their [excellent `git` resources](https://try.github.io/).

For further information or help, don’t hesitate to create a new issues at 
[jianhong/hiGlassR/issues](https://github.com/jianhong/hiGlassR/issues).

### Reporting bug/issues

Many thanks for taking an interest in improving this package. Please
report bug/issues at
[jianhong/hiGlassR/issues](https://github.com/jianhong/hiGlassR/issues).

