---
title: "Third Cohort of the rOpenSci Champions Program: Project Summary"
author:
  - Yanina Bellini Saibene
editor: Steffi LaZerte
date: "2026-12-10"
slug: champions-program-projects-cohort3
description: A summary of the projects, achievements, and outreach activities of the
  third cohort of rOpenSci Champions.
tags:
  - community
  - champions program
  - packages
params:
  doi: 10.59350/dm7xz-edn42
---

Our third cohort of the rOpenSci Champions Program (2025–2026) has finished.

To wrap up and celebrate this group’s achievements, we organized an open conversation with the community: "[Beyond the Code](/es/commcalls/mas-alla-del-codigo-2026/)", where cohort members presented their projects and shared what they learned.

As is our custom, in this post we’ll share with you each participant's achievements.

## Projects at a glance

This table summarizes the projects that were successfully developed during this cohort.
Each participant had an individual mentor who supported them throughout this process.

  | Champion          | Project          | Type        | Topic                                                      | Mentor               |
  | ----------------- | ---------------- | ----------- | ---------------------------------------------------------- | -------------------- |
  | Diana García Cortez    | MBCp             | New package | Metastatic Breast Cancer Project Details                   | Geraldine Gómez Millán      |
  | Erick Navarro Delgado     | RAMEN            | Peer review | DNA Methylation and Genetic Variants                       | Paola Corrales       |
  | Guadalupe Pascal  | MatildaNLP       | New package | Corpus of Essays by Women in Engineering in Latin America  | Carolina Pradier     |
  | Valentina Clavijo Mesa | Hazard Maps      | New package | Spatial Dependency and Pseudo-Scenarios of Natural Hazards | Pablo Tiscornia      |
  | Monika Avila Márquez      | SelectRE4        | New package | Selection of Random Effects Using Conditional AIC          | Luis D. Verde Arregoitia           |
  | Soledad Araya Orrego     | votosCL          | New package | Chilean Election Data                                      | Elina Gómez          |
  | Mauro Loprete     | MetaSurveyCore   | Peer review | Reproducible Processing of Sample Surveys                  | Ronny Hernández Mora |
  | Ana Carolina Moreno      | geobr or censobr | Peer review | Pilot review in Portuguese                                 | Milagros Mendoza              |
  | Lucía Rodríguez Planes | metasurvey.Core | Peer review | Pilot group review | Elio Campitelli|

{{< figure src="rpackages.png" class="center" alt="7 hex files with the logos and names of the packages: metasurvey, votosCL, HazardMaps, MBCp, SelectRE4, RAMEN, matildaNLP" caption="Pakages developed and reviewed by the 2025-2026 cohort" >}}

### New packages

**Diana García Cortez** , from Mexico, a computational biologist at the Dana-Farber Cancer Institute (Boston, USA), created the MBCp package.
  The package provides access to data from the [ Metastatic Breast Cancer Project](https://www.broadinstitute.org/news/metastatic-breast-cancer-project-posts-first-wave-genomic-clinical-and-patient-reported-data) , an initiative of [ Broad Institute](https://www.broadinstitute.org) and the [ Dana-Farber Cancer Institute](https://www.dana-farber.org), developed in collaboration with patients through the nonprofit organization [ Count Me In](https://joincountmein.org) .
  The clinical, genomic, and population data are stored in the [ Harvard Dataverse](https://dataverse.harvard.edu), and MBCp includes functions to import this data into R and clean it, to plot gene expression by tumor subtype, and to maintain consistent labels and colors, ensuring that the project’s analyses are reproducible.
  Her mentor was [ Geraldine Gómez Millán](/author/geraldine-gómez-millán/) from Colombia.


**Guadalupe Pascal**, from Argentina, created the MatildaNLP package, which facilitates linguistic and computational analysis of the book collection from the [Matilda Latin American Open Chair](https://www.catedramatilda.org) and Women in Engineering (CAL Matilda).
  The package provides access to a [corpus of six books written between 2019 and 2025](https://www.catedramatilda.org/libros-cal/), containing more than 200 autobiographical essays by women in engineering from 17 Latin American countries.
  The project has two repositories: a preparation repository, with a documented and reproducible pipeline that preserves idiomatic expressions and metadata such as the year, volume, and place of origin for each author; and an access repository, featuring the `get_matilda()` function to deliver the cleaned data in a *tidy* format, ready for use with tools such as tidytext.
  Guadalupe's mentor was [Carolina Pradier](/author/carolina-pradier/) from Argentina.
  This project also resulted in two articles: one on a workflow to evaluate the limitations of natural language processing models on underrepresented corpora, and another on the data cleaning pipeline and the creation of the package.


**Valentina Clavijo Mesa**, from Colombia, a Ph.D. student at the Polytechnic University of Milan (Italy), created the [HazardMaps](https://github.com/Valentina9619/HazardMaps), for modeling spatial dependence and generating pseudo-scenarios of natural disasters affecting critical infrastructure such as energy, transportation, water, and hydrocarbon networks.
  The package offers a unified workflow ranging from data collection and preparation, through the fitting of marginal distributions and the selection of spatial correlation models, to the generation of scenarios using copulas or stochastic fields.
  It works with various types of grids, such as rectangular and rotated grids.
  Valentina's mentor was [Pablo Tiscornia](/author/pablo-tiscornia/) from Argentina.
  The [package is open source on GitHub](https://github.com/Valentina9619/HazardMaps), has a [website with documentation](https://valentina9619.github.io/HazardMaps/) and a seven-step walkthrough, and has already begun [rOpenSci peer-review](https://github.com/ropensci/software-review/issues/814).


<div class="row">
<div class="col-md-6">

{{< figure src="cohort_meeting.png" alt="Zoom meeting with the participants in this cohort" caption="Zoom meeting with the participants in this cohort">}}

</div>

<div class="col-md-6">

{{< figure src="second_cohort_meeting.png" alt="Zoom meeting with the participants in this cohort" caption="Zoom meeting with the participants in this cohort">}}

</div>
</div>

**Monika Avila Márquez** from Bolivia created the SelectRE4 package as part of her postdoctoral research.
The package helps choose the random effects structure in mixed models with cross-over designs (for example, participants and items in psychology or psycholinguistics experiments), using the conditional Akaike information criterion.
Among its functions are `selectmodel()`, which identifies the best model from a family of candidates, and `getsafeAIC()`, which captures convergence errors that might otherwise lead to the silent selection of an incorrect model.
Monika's mentor's was [Luis D. Verde Arregoitia](/author/luis-d.-verde-arregoitia/) from Mexico.
The package is still under development, with a README, a vignette, and a pkgdown-generated website already in place and is expected to be released in January 2027 along with the publication of a corresponding paper.


**Soledad Araya Orrego**, from Chile, created the package [votosCL](https://github.com/snaraya/votosCL), which standardizes the electoral databases of the Chilean Electoral Service (Servel).
The original databases change format between elections, and the package adds missing variables—such as the gender of candidates and the municipal code—standardizes the names of parties and candidates, and allows for tracking reelections.
Soledad's mentor was [Elina Gómez](/author/elina-gómez/) from Uruguay. Soledad decided to publish the package—even though it hasn’t yet undergone peer review—so it could be used right away: she uses it in her courses, and her students and colleagues provide feedback that helps improve it. The leadership of the Chilean Electoral Service has also expressed interest in the work.

### Peer Review of existing packages

**Erick Navarro Delgado**, from Mexico, a Ph.D. candidate in bioinformatics at the University of British Columbia (Canada), submitted his [RAMEN package](https://github.com/ropensci/RAMEN) for peer review by rOpenSci.
  RAMEN enables the reproducible integration of DNA methylation data and genetic variants to understand how both factors influence methylation marks across the genome.
  The review process lasted from January to August 2026, with [Mauro Lepore as editor, and Lluís Revilla and Ulduz Vafadarshamasbi as reviewers](https://github.com/ropensci/software-review/issues/743).
  Erick's mentor was [Pao Corrales](/author/pao-corrales/), from Argentina.
  As a result of this review, the package incorporated many more tests, defensive programming, internal functions, better documentation, fewer dependencies, and continuous integration checks across various operating systems.
  After the rOpenSci review was approved, Erick submitted RAMEN to Bioconductor, a process which benefited from the rOpenSci review.

<div class="row">
<div class="col-md-6">

{{< figure src="Erik_LatinR.png" alt="Erick presenting RAMEN on LatinR" caption="Erick presenting RAMEN on LatinR" >}}

</div>

<div class="col-md-6">

{{< figure src="Diana_LatinR.png" alt="Diana teaching her course on targets at LatinR" caption="Diana teaching her course on targets at LatinR">}}

</div>
</div>


**Mauro Loprete**, from Uruguay holds a bachelor’s degree in Statistics from the University of the Republic, and submitted his MetaSurvey package—developed as part of his final undergraduate thesis—for review.
  The package is an engine for processing sample survey data that logs each transformation step along with the sampling design and allows the procedure to be exported as reusable “recipes.” He validated it using survey examples from Uruguay, Argentina, Brazil, Chile, and the United States.
  Mauro's mentor was [Ronny Hernández Mora](/author/ronny-hernandez-mora/) from Costa Rica.
  [In an initial submission](https://github.com/ropensci/software-review/issues/752), the team concluded that the package had many different objectives and that, from the perspective of maintainable, usable, and sustainable software, it would be advisable to split it into more than one package.
  As a result, Mauro split his package into smaller pieces and has already submitted the new [MetaSurveyCore for review](https://github.com/ropensci/software-review/issues/796).
  This submission also served as [an example of how to disclose the use of generative AI in package development](https://github.com/ropensci/software-review/issues/752#issuecomment-3938097125), an aspect of review which now has a dedicated section in the process.
  In addition, rOpenSci plans to test a group review format with this package: several people will do preliminary work and then meet for an hour and a half for a joint technical review.

**Ana Carolina Moreno** from Brazil is participating in the program to train as a reviewer.
  Her project involves carrying out the entire review process for an R package in Portuguese and as part of a group.
  To this end, Ana has been working with package developers in Brazil to select a package for this Portuguese-language pilot.
  Participants from previous Champions cohorts will also take part in this initiative and document their experiences so we can incorporate what they’ve learned into rOpenSci’s processes and guidelines. Her mentor is [Milagros Mendoza](/author/milagros-mendoza/) from Brazil.

**Lucía Rodríguez Planes** from Argentina is another participant in the program, training not only as a package developer but also as a software reviewer.
  Lucía is [joining the team leading the pilot for group package reviews](https://github.com/ropensci/software-review/issues/796).
  This pilot aims to design and document a collaborative review process involving 4 to 6 people, allowing us to perform this task efficiently without compromising rigor when reviewing large packages. Her mentor is [Elio Campitelli](/author/elio-campitelli/) from Argentina.

{{< figure src="poster_metasurvey.png" class="center" width="300" alt="The Metasurvey poster at useR! 2026" caption="The Metasurvey poster at useR! 2026" >}}

## Outreach activities

In addition to their main projects, all Champions also perform outreach activities, sharing what they have learned with their own communities.

**Diana** gave a lightning talk at R/Medicine titled "[The MBCproject R Package: Enabling reproducible analysis of multi-omic data in metastatic breast cancer](https://rconsortium.github.io/RMedicine_website/Abstracts.html#the-mbcproject-r-package-enabling-reproducible-analysis-of-m)", as well as at the R Consortium conference in May 2026, and a poster at the American Association for Cancer Research meeting.
She was also a panelist at the rOpenSci event "[Free Research Software in Latin America](https://ropensci.org/es/commcalls/champions-latino-2026/)".

**Erick** participated alongside Diana in the community discussions on “Free Research Software in Latin America,” sharing his experience with people who wanted to apply to the Champions Program.
He also [published a paper on RAMEN](https://link.springer.com/article/10.1186/s13059-025-03864-4) and presented RAMEN at [LatinR 2024](https://youtu.be/Xn7_q4vI3Uw?si=ZSbw5onUrce-xxIH) and at the [Epigenomics of Common Diseases conference](https://coursesandconferences.wellcomeconnectingscience.org/event/epigenomics-of-common-diseases-20261104/) in November.
Erick also plans to lead a mini-workshop on package development at his home university in Mexico in December.

**Guadalupe** presented the package’s contribution to the Matilda Chair’s publishing ecosystem at the launch of the seventh book in the collection and will present it at the [Latin American Symposium on Research and Innovation by Women in Engineering](https://www.siilmi-catedramatilda.com) in Mar del Plata, Argentina (December).
Thanks to her participation in the program, she received a scholarship to attend [posit::conf 2026](https://conf.posit.co/2026/).

**Valentina** presented her package at the ICRE Reliability Engineering conference in China and included it in her doctoral dissertation, which she will defend in late 2026.
Here are two papers related to this work: [A Modeling Framework for the Inoperability Assessment of Interdependent Critical Infrastructures Exposed to Spatially Distributed Natural Hazards](https://doi.org/10.1016/j.ress.2026.112830) and [Inoperability Assessment of Interdependent Critical Infrastructures Exposed to Natural Hazards Considering Climate Change](https://doi.org/10.1016/j.ijdrr.2026.106172)

**Mauro** gave a [talk about his package at LatinR 2025](https://youtu.be/Z1Xzm48juT4?si=hC0KLSz4pwrcd6IL) and presented a poster on the architecture of his package at [useR! 2026](https://user2026.r-project.org), in Warsaw.

<div class="row">
<div class="col-md-6">

{{< figure src="valentina_talk.png" alt="Valentina standing there giving her presentation, with her slides projected onto a monitor next to her" >}}

</div>

<div class="col-md-6">

{{< figure src="posit_conf.jpg" alt="Participants in the rOpenSci program attending Posit::Conf">}}

</div>
</div>

## Activities beyond the program

One of the program’s goals is to serve as a bridge to new opportunities, not only for those who participate directly in the program, but for rOpenSci as a whole.

**Diana** has embraced her role as ambassador and Champion with great enthusiasm: she served as a reviewer for the [ibger](https://github.com/ropensci/software-review/issues/787) package, which provides access to Brazilian census data, and is now part of the team of reviewers conducting [the group review pilot](https://github.com/ropensci/software-review/issues/796).
She also actively collaborated and participated in [LatinR 2025 by leading the workshop](https://youtu.be/6PGmtNjUUwQ?si=GfR1fu_EYWFUKwLy) "[Workflow Automation in R and Python with Targets and Snakemake](https://github.com/ddiannae/latinr-targets)" in Spanish; she has participated in the [mini-hackathons and translathons](/blog/2025/01/24/coworking-hackathons/) at rOpenSci and at [LatinR 2026](https://latinr.org/cronograma/hackear/) where she contributed to various packages.
Finally, she offered office hours for the 2026–2027 cohort of the Champions Program.

Further, **Erik**, **Monika**, and **Guadalupe** joined as [mentors for the 2026–2027 cohort of the program](/blog/2026/05/06/mentors-2026/)!

## Cohort achievements and next steps

This cohort delivered high-quality software focused on data, disciplines, and communities in Latin America and other regions: from cancer genomics and epigenetics to surveys, election data, and infrastructure engineering.

As we listened to their presentations during the cohort’s closing ceremony, one theme emerged repeatedly: the projects thrived thanks to the support of the mentors, feedback from peer review, and collaboration among peers.

Among the most frequently mentioned technical lessons are continuous integration and testing, defensive programming, reducing dependencies, documentation, and code modularization, as well as learning to release a package before it’s perfect and to collaborate within the community.

Many projects are still underway: several packages are in the process of being reviewed, submitted to CRAN or Bioconductor, or awaiting the publication of an academic article.

There are also new roles: some members of this cohort are already serving as reviewers, instructors, or mentors within rOpenSci.

It is a joy and a source of pride to accompany these individuals as they develop their projects and to witness the great progress and achievements they’ve made after a year of hard work.
**Congratulations!**

To stay up to date on the program’s latest news, visit our [events and talks](/events/) section, our [newsletter](https://news.ropensci.org) and our social media channels.
