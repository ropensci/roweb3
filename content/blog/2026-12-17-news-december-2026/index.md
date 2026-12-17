---
slug: "news-december-2026"
title: rOpenSci News Digest, December 2026
author:
  - The rOpenSci Team
date: "2026-12-17"
tags:
  - newsletter
description: Welcome Mauro, fundraising campaign, 2025-2026 Champions cohort wrap-up, Yani fellowship, new packages and package news
params:
  last_newsletter: "2026-11-26"
  doi: "10.59350/wshhn-qp429"
rmd_hash: a9190f3dd9bb8902

---

<!-- Before sending DELETE THE INDEX_CACHE and re-knit! -->

Dear rOpenSci friends, it's time for our monthly news roundup! You can read this post [on our blog](/blog/2026/12/17/news-december-2026). Now let's dive into the activity at and around rOpenSci!

## rOpenSci HQ

### Welcome Mauro!

Welcome aboard [Mauro Lepore](/author/mauro-lepore/) as our new Peer Review Manager!  
Mauro is a long-running contributor to the rOpenSci community, as a Software Peer-Review editor and editor-in-chief, and Champions program instructor and mentor.

### #OpenTechFTW Year-End Fundraising Campaign

rOpenSci is joining with other open-source software, hardware, and community groups for the [Open Tech FTW: Fund The Work](https://opentechftw.org/) year-end fundraising campaign. The community-led project aims to direct some of the extraordinary value of tech back to the people and projects that it is built on.

Please contribute and share! Especially to your employer if your team builds on open source. Donors can split their contribution across projects, including rOpenSci, or give to the pooled fund. Appreciated stock, DAFs, and cash all accepted, and tax-deductible for 2026 if donated by December 31.

### rOpenSci Champions Program: 2025--2026 Cohort Wrap-up

As the 2025--2026 Champions cohort comes to a close, we've published a blog post highlighting the activities, learning experiences, and achievements throughout the program. The post offers a look back at the cohort's journey, the projects developed by Champions, and the community activities that brought participants together.

[Read the blog post](/blog/2026/12/10/champions-program-projects-cohort3/) to learn more!

### rOpenSci Community Manager Selected for 2027 Fellowship

Yanina Bellini Saibene, rOpenSci Community Manager, has been selected as part of the 2027 Fellowship cohort of the Institute for Research Software. Through this fellowship, she will explore ways to evaluate and communicate the long-term impact of community programs and map pathways between open communities.

[Read the announcement](https://www.software.ac.uk/blog/introducing-2027-fellowship-cohort-insights-and-celebrations) to learn more!

### Quinceañera

We continue to uncover the stories of the people behind rOpenSci. This month, you can read about:

- [Julia Silge on Building and Maintaining R Packages](/blog/2026/12/03/15yo-julia-silge/).

Stay tuned for more rOpenSci stories.

### Software peer review

As we approach the end of the year, we want to thank all authors, reviewers, and editors for your contributions to [software peer review](/software-review/). As part of our efforts to highlight all the amazing people who contribute to this process, we've added 'walls of fame' to our [software-review page](/software-review/) listing all reviewers and authors! :trophy:

It's been a good year over which we've learned a lot, and we'll now take a short break. We'll pause work on new submissions on December 18, 2026, and will resume on January 4, 2027.

### Bioconductor 3.24 builds on R-Universe

:dna: The [Bioconductor 3.24](https://bioconductor.org/news/bioc_3_24_release/) release last month marks another step in our collaboration, as Bioconductor continues to move its daily build, review, and release workflows onto the R-Universe infrastructure we now share. New package submissions now go through the [BiocContributions](https://github.com/Bioconductor/BiocContributions) workflow, where GitHub Actions drives the review milestones and R-Universe is the build and check backend. Just before the release, the data experiment, workflow and book packages were added to both [bioc.r-universe.dev](https://bioc.r-universe.dev) (devel) and [bioc-release.r-universe.dev](https://bioc-release.r-universe.dev) (release), and Bioconductor is now testing the generation and propagation of source and binary packages through R-Universe. The [builds page](https://bioc-release.r-universe.dev/builds) shows BiocCheck and `R CMD check` results for every package in the release. Read more about the progress, and about Bioconductor's new best practices for data in packages, in the [Bioconductor R-universe Collaboration Update](https://blog.bioconductor.org/posts/2026-12-16-r-universe-collaboration-update/) on the Bioconductor blog.

### useR! and LatinR join forces in Santiago, Chile, in 2027!

For the first time, the annual [useR! conference](https://user2027.r-project.org/) will come to South America, joining forces with LatinR for a special event in Santiago, Chile, July 20--23, 2027. This will also mark the 10th edition of [LatinR](https://latinr.org), bringing together the global and Latin American R communities to celebrate R, share knowledge, and strengthen connections across the ecosystem.

The call for proposals opens December 15, 2026. More details coming soon!

### Coworking

Read [all about coworking](/blog/2023/06/21/coworking/)!

- Tuesday January 19th, 2027 17:00 (UTC) ["Getting to know PREreview"](/events/coworking-2027-01/), with [Steffi LaZerte](/author/steffi-lazerte) and co-hosts [Vanessa Fairhurst](/author/vanessa-fairhurst/) and [Daniela Saderi](/author/daniela-saderi/).
  - [Visit PREreview](https://prereview.org/)
  - Meet co-hosts, Vanessa Fairhurst and Daniela Saderi, and learn more about PREreview and how you might get involved

And remember, you can always cowork independently on work related to R, work on packages that tend to be neglected, or work on what ever you need to get done!

## Software :package:

The following fourteen packages have had an update since the last newsletter: [DataSpaceR](https://docs.ropensci.org/DataSpaceR "Interface to the CAVD DataSpace") ([`v1.0.4`](https://github.com/ropensci/DataSpaceR/releases/tag/v1.0.4)), [brapiR2](https://docs.ropensci.org/brapiR2 "A Tidyverse-Native Client for the BrAPI v2 (Breeding API) Specification") ([`v0.2.2`](https://github.com/ropensci/brapiR2/releases/tag/v0.2.2)), [ckanr](https://docs.ropensci.org/ckanr "Client for the Comprehensive Knowledge Archive Network (CKAN)") ([`v1.0.0`](https://github.com/ropensci/ckanr/releases/tag/v1.0.0)), [tsbox](https://docs.ropensci.org/tsbox "Class-Agnostic Time Series") ([`v0.4.3`](https://github.com/ropensci/tsbox/releases/tag/v0.4.3)), [circle](https://docs.ropensci.org/circle "R Client Package for Circle CI") ([`v0.7.4`](https://github.com/ropensci/circle/releases/tag/v0.7.4)), [sits](https://docs.ropensci.org/sits "Satellite Image Time Series Analysis for Earth Observation Data Cubes") ([`v2.0.0`](https://github.com/e-sensing/sits/releases/tag/v2.0.0)), [spatsoc](https://docs.ropensci.org/spatsoc "Group Animal Relocation Data by Spatial and Temporal Relationship and Measure Intragroup Social Dynamics") ([`v0.2.14`](https://github.com/ropensci/spatsoc/releases/tag/v0.2.14)), [tidyhydat](https://docs.ropensci.org/tidyhydat "Extract and Tidy Canadian Hydrometric Data") ([`1.0.2`](https://github.com/ropensci/tidyhydat/releases/tag/1.0.2)), [prism](https://docs.ropensci.org/prism "Access Data from the Oregon State Prism Climate Project") ([`v0.4.0-beta.1`](https://github.com/ropensci/prism/releases/tag/v0.4.0-beta.1)), [ibger](https://docs.ropensci.org/ibger "Access the IBGE Aggregate Data API from R") ([`v0.2.2`](https://github.com/ropensci/ibger/releases/tag/v0.2.2)), [lingtypology](https://docs.ropensci.org/lingtypology "Linguistic Typology and Mapping") ([`v1.1.28`](https://github.com/ropensci/lingtypology/releases/tag/v1.1.28)), [rebird](https://docs.ropensci.org/rebird "R Client for the eBird Database of Bird Observations") ([`v1.4.0`](https://github.com/ropensci/rebird/releases/tag/v1.4.0)), [parzer](https://docs.ropensci.org/parzer "Parse Messy Geographic Coordinates") ([`v0.6.1`](https://github.com/ropensci/parzer/releases/tag/v0.6.1)), and [RAMEN](https://docs.ropensci.org/RAMEN "Regional Association of Methylome variability with the Exposome and geNome") ([`v3.0.0`](https://github.com/ropensci/RAMEN/releases/tag/v3.0.0)).

## Software Peer Review

There are sixteen recently closed and active submissions and 6 submissions on hold. Issues are at different stages:

- One at ['5/awaiting-reviewer(s)-response'](https://github.com/ropensci/software-review/issues?q=is%3Aissue+is%3Aopen+sort%3Aupdated-desc+label%3A%225/awaiting-reviewer(s)-response%22):

  - [RAQSAPI](https://github.com/ropensci/software-review/issues/744), A Simple Interface to the US EPA Air Quality System Data Mart API. Submitted by [mccroweyclinton-EPA](https://github.com/mccroweyclinton-EPA).

- Two at ['4/review(s)-in-awaiting-changes'](https://github.com/ropensci/software-review/issues?q=is%3Aissue+is%3Aopen+sort%3Aupdated-desc+label%3A%224/review(s)-in-awaiting-changes%22):

  - [corila](https://github.com/ropensci/software-review/issues/808), Sparse modelling with grouped and correlated features allowing for privileged information. Submitted by [Armin Rauschenberger](https://rauschenberger.github.io). (Stats).

  - [grumpy](https://github.com/ropensci/software-review/issues/775), Read NumPy .npy and .npz Files. Submitted by [Hugo Gruson](https://hugogruson.fr/).

- Six at ['3/reviewer(s)-assigned'](https://github.com/ropensci/software-review/issues?q=is%3Aissue+is%3Aopen+sort%3Aupdated-desc+label%3A%223/reviewer(s)-assigned%22):

  - [GeneExprLupusMx](https://github.com/ropensci/software-review/issues/824), Lupus RNA-Seq Data from Mexican Women with Bilingual Lessons. Submitted by [Evelia Lorena Coss-Navarrete](https://eveliacoss.github.io/).

  - [dyadicMarkov](https://github.com/ropensci/software-review/issues/810), Pattern Estimation and Identification for Dyadic Sequences Using Transition Matrices in R. Submitted by [Mattia Böllenrücher](https://github.com/BoellenruecherM). (Stats).

  - [emodnet.wcs](https://github.com/ropensci/software-review/issues/809), Access EMODnet Web Coverage Service data through R. Submitted by [Maëlle Salmon](https://masalmon.eu/).

  - [qualtdict](https://github.com/ropensci/software-review/issues/807), Generate Variable Dictionaries and Labelled Survey Data for Qualtrics Surveys. Submitted by [lyh970817](https://github.com/lyh970817).

  - [metasurvey.core](https://github.com/ropensci/software-review/issues/796), Local Engine for Reproducible Survey Data Processing. Submitted by [Mauro Loprete](https://github.com/mauroloprete).

  - [tezr](https://github.com/ropensci/software-review/issues/774), Access Thesis Metadata from Turkiye's National Thesis Center. Submitted by [Emrah Er](https://github.com/emraher).

- Three at ['2/seeking-reviewer(s)'](https://github.com/ropensci/software-review/issues?q=is%3Aissue+is%3Aopen+sort%3Aupdated-desc+label%3A%222/seeking-reviewer(s)%22):

  - [csquares](https://github.com/ropensci/software-review/issues/830), Concise Spatial Query and Representation System (c-Squares). Submitted by [Pepijn de Vries](https://pepijn-devries.github.io).

  - [tarpolyglot](https://github.com/ropensci/software-review/issues/805), Run Python, Julia, Rust, and C++ Inside targets Pipeline Steps. Submitted by [Pierre9344](https://github.com/Pierre9344).

  - [seasight](https://github.com/ropensci/software-review/issues/786), Tools for Seasonal Adjustment Diagnostics and Reporting. Submitted by [Philipp Wegmueller](https://p-wegmueller.github.io). (Stats).

- Four at ['1/editor-checks'](https://github.com/ropensci/software-review/issues?q=is%3Aissue+is%3Aopen+sort%3Aupdated-desc+label%3A%221/editor-checks%22):

  - [datasusr](https://github.com/ropensci/software-review/issues/843), Fast Access to Brazilian Public Health Data from DATASUS. Submitted by [Andre Leite Wanderley](https://castlab.org).

  - [bridgr](https://github.com/ropensci/software-review/issues/791), Bridging Data Frequencies for Timely Economic Forecasts. Submitted by [Marc Burri](https://marcburri.github.io). (Stats).

  - [OptSurvCutR](https://github.com/ropensci/software-review/issues/777), Optimal Survival Cut-Point Discovery for Time-to-Event Analysis with OptSurvCutR. Submitted by [Payton Yau](https://github.com/paytonyau). (Stats).

  - [ReliaGrowR](https://github.com/ropensci/software-review/issues/747), Reliability Growth Analysis. Submitted by [Paul Govan](https://paulgovan.com). (Stats).

Find out more about [Software Peer Review](/software-review) and how to get involved.

## On the blog

<!-- Do not forget to rebase your branch! -->

- [From Newcomer to Steward: Julia Silge on Building and Maintaining R Packages](/blog/2026/12/03/15yo-julia-silge) by Yanina Bellini Saibene. Julia Silge shares her experience as an R package author and maintainer with rOpenSci, from the 2016 unconference to long-term stewardship.

- [Third Cohort of the rOpenSci Champions Program: Project Summary](/blog/2026/12/10/champions-program-projects-cohort3) by Yanina Bellini Saibene. A summary of the projects, achievements, and outreach activities of the third cohort of rOpenSci Champions.

## Calls for contributions

New Maintainer Wanted: [robotstxt](https://docs.ropensci.org/robotstxt/), R package for parsing and checking `robots.txt` files. [Issue for volunteering](https://github.com/ropensci/robotstxt/issues/96).

Also refer to our [help wanted page](/help-wanted/) -- before opening a PR, we recommend asking in the issue whether help is still needed.

## Package development corner

Some useful information for R package developers. :eyes:

### Wrapping command-line tools from R

Athanasia Monika Mowinckel is running an [Advent Calendar](https://drmowinckels.io/advent/2026/) about wrapping command-line tools (CLIs) from R. Day 4 includes tips on [finding the executable](https://drmowinckels.io/advent/2026/day04/). Maybe one of the later days will include Athanasia's [ventro](https://drmowinckels.io/ventro/), to show a command-line tool's own help inside R documentation, generated when the help page is viewed.

### Pre-compile vignettes with rawvignette

The package [rawvignette](https://matthewkling.github.io/rawvignette/) by Matthew Kling offers a streamlined workflow for pre-compiled R package vignettes and pkgdown articles. Jeroen Ooms had posted about a [similar approach on the rOpenSci blog](/blog/2019/12/08/precompute-vignettes/). The README of rawvignette explains the [differences](https://matthewkling.github.io/rawvignette/#comparison-to-other-pre-compilation-approaches).

Thanks Elio Campitelli for sharing!

### covr 4.0.0

Jim Hester announced the [release of covr 4.0.0](https://www.jimhester.com/post/covr-4-0-0/) in November. Highlights include:

- [`covr::package_coverage()`](https://covr.r-lib.org/reference/package_coverage.html) and [`covr::report()`](https://covr.r-lib.org/reference/report.html) are now faster.
- the coverage of Rust code is now measured.

The release features *many* changes, so make sure to skim the [release post](https://www.jimhester.com/post/covr-4-0-0/)!

### Learning with AI: Nic Crane's LatinR 2026 keynote

Nic Crane shared a write-up of their [LatinR 2026 keynote](https://niccrane.com/posts/learning-with-ai-latinr/). It includes this great analogy on boundaries for open-source maintainers:

> So I went back to AI and asked: how do prominent maintainers say no on pull requests that get closed without merging? The answer is that they thank the person, explain why, and move on with their lives. The most useful thing I got from it was the final sentence of the summary: a pull request is a proposal, not a gift.

> A proposal is my friend saying "I've got a spare ticket for a concert tonight, do you want to come?" I might go, I might not, depending on whether I like the artist. A gift is my dad knitting me a horrible jumper for Christmas, and I have to accept it, pretend I like it, and make the best of it.

## Last words

Thanks for reading! If you want to get involved with rOpenSci, check out our [Contributing Guide](https://contributing.ropensci.org). This guide will help direct you to the right place, whether you want to make code contributions, non-code contributions, or contribute in other ways such as through sharing use cases. You can also support our work through [donations](https://opentechftw.org/?initiative=56d8d867-71fe-4759-9009-d67b94474297).

If you haven't subscribed to our newsletter yet, you can [do so through our signup form](/news/). Until it's time for our next newsletter, you can keep in touch with us through our [website](/), [Mastodon](https://hachyderm.io/@rOpenSci), or [LinkedIn](https://www.linkedin.com/company/ropensci/). See you soon!

