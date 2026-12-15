# Update the JSON files of data/software-review/: reviewers.json,
# guest-editors.json and authors.json, the lists of software peer reviewers,
# guest editors and authors shown on the software-review page, from Airtable.
# Run from the repository root: Rscript scripts/update-software-review-data.R
# Runs weekly in .github/workflows/update-software-review-data.yml, which opens a PR.
#
# Environment variables:
# - AIRTABLE_ID: the ID of the Airtable base ("app...").
# - AIRTABLE_API_KEY: an Airtable personal access token that can read it.
# - GITHUB_PAT (optional locally, as gh finds your Git credentials).
#
# - The reviewer field of the reviews table links to the reviewers table,
#   which holds the GitHub logins.
# - Guest editors are the people linked from the guest-editors table, which
#   lists the submissions they handled: guests without a submission there are
#   not listed. The software-review page leaves out those who are also
#   current or former editors in data/team/team.json.
# - Authors are the people linked from the author1 and author-others fields of
#   the packages table, with the submissions of their packages.
# - Package names and submission dates come from the packages table, matched
#   to reviews and submissions by issue number (ropensci/onboarding issues
#   became ropensci/software-review issues with the same number). A review or
#   submission without a matching package is shown without a package name.
# - A review can also be a whole issue in another ropensci repository (legacy
#   reviews, e.g. ropensci/rfishbase#49): it is matched to its package through
#   the packages field of the reviews table, and dated by the opening of the
#   issue. That package can be a legacy one, older than software review, with
#   neither submission URL nor date in the packages table (e.g. geojsonio).
# - The packages table also has withdrawn, rejected and ongoing submissions.
#   Reviews name their package whatever its status, but only approved
#   packages (issue labelled "6/approved" or a variant) have their authors
#   listed and are named for guest editors.
# - For guest editors, a submission without an approved package gets the
#   opening date of its GitHub issue, reused from the existing JSON so that
#   only new submissions need a GitHub API call.
# - Rows without a review URL (pending reviews) are skipped.
# - The review date is the Airtable date or, if empty, the date of the
#   review comment (or issue) on GitHub. Dates are reused from the existing JSON.
# - The author of each review comment (or issue) is fetched from GitHub on
#   every run, never cached, and compared with the reviewer's login in
#   Airtable: a mismatch (e.g. a renamed account, whose old login may now
#   belong to someone else, or "ghost" for a deleted account) is reported as
#   a warning, and the review is still shown. The warning names the review and
#   the current GitHub author only, never the Airtable login: the logs of the
#   weekly workflow are public, and an old login can be a deadname. Reviews
#   rightly posted by someone else are listed in reviews_written_by_others.
# - Names are fetched from GitHub profiles on every run, never reused from
#   the existing JSONs: people change their names, and an old name could
#   deadname someone. Without a profile name (or with one that is only the
#   login, e.g. "obrl_soil" for obrl-soil), the name field of the reviewers
#   table is shown if it has letters, and without that the GitHub login.
# - GitHub rate limit: the workflow's GITHUB_TOKEN allows 1,000 REST requests
#   per hour. A run makes one per review (for its author), one per new guest-editor
#   submission and one per 100 issues of ropensci/software-review; names are
#   fetched 100 people per GraphQL query. If GitHub refuses a request (e.g.
#   rate limit), the run fails rather than skipping reviews.

# Airtable table and field names ----
reviews_table <- "reviews"
reviews_fields <- c(
  reviewer = "github",
  review_url = "review_url",
  date = "review_date",
  package = "packages"
)
reviewers_table <- "reviewers-prod"
reviewers_fields <- c(github = "github", name = "name")
guest_editors_table <- "guest-editors"
guest_editors_fields <- c(editor = "guest-editor", submission = "submission")
packages_table <- "packages"
packages_fields <- c(
  name = "package-name",
  submission = "submission-url",
  date = "submission-date",
  author = "author1",
  other_authors = "author-others"
)
authors_table <- "authors"
authors_fields <- c(github = "github")

# Reviews whose GitHub comment was rightly written by someone else than the
# reviewer, left out of the check of reviewer logins. Give the reason, never a
# login (an old login can be a deadname).
reviews_written_by_others <- c(
  # Committee review of sits: the meeting summary, posted by one member, is
  # the review of a member who posted no other comment.
  "https://github.com/ropensci/software-review/issues/596#issuecomment-2752429783",
  # Joint review of lingtypology by two reviewers, posted by one of them.
  "https://github.com/ropensci/onboarding/issues/95#issuecomment-288040371",
  # Posted from the reviewer's former, retired account; Airtable has the current one.
  "https://github.com/ropensci/software-review/issues/271#issuecomment-456149486",
  # Group pre-review assessment of metasurvey, posted by one member.
  "https://github.com/ropensci/software-review/issues/752#issuecomment-4974433480"
)

# The label of approved submissions: "6/approved", or a variant such as
# "6/approved-gold-v0.2".
approved_label_pattern <- "^6/approved"

reviewers_path <- "data/software-review/reviewers.json"
guest_editors_path <- "data/software-review/guest-editors.json"
authors_path <- "data/software-review/authors.json"
script_path <- "scripts/update-software-review-data.R"

if (!nzchar(Sys.getenv("AIRTABLE_ID")) || !nzchar(Sys.getenv("AIRTABLE_API_KEY"))) {
  cli::cli_abort(
    "Set the {.envvar AIRTABLE_ID} and {.envvar AIRTABLE_API_KEY} environment variables."
  )
}

# Helpers ----
# cli shortens vectors of more than 20 values in messages: show them all.
all_values <- function(x) cli::cli_vec(x, list("vec-trunc" = Inf))

# Airtable records ----
# Fails the run for a field found in no record: Airtable leaves empty fields
# out of each record, so such a field is probably misnamed.
fetch_records <- function(
  table,
  fields,
  base_id = Sys.getenv("AIRTABLE_ID"),
  token = Sys.getenv("AIRTABLE_API_KEY")
) {
  table_not_found <- function(e) {
    cli::cli_abort(
      c(
        "Airtable table {.val {table}} not found (or not readable with this token).",
        i = "Update the table names at the top of {.file {script_path}}."
      ),
      parent = e,
      call = NULL
    )
  }
  records <- list()
  offset <- NULL
  repeat {
    response <- httr2::request("https://api.airtable.com/v0") |>
      httr2::req_url_path_append(base_id, table) |>
      httr2::req_url_query(pageSize = 100, offset = offset) |>
      httr2::req_auth_bearer_token(token) |>
      httr2::req_retry(max_tries = 3) |>
      httr2::req_perform() |>
      tryCatch(
        httr2_http_403 = table_not_found,
        httr2_http_404 = table_not_found,
        # Any other failure: invalid token (401), server or network error.
        httr2_error = \(e) {
          cli::cli_abort(
            c(
              "Could not read the Airtable table {.val {table}}.",
              i = "Check the {.envvar AIRTABLE_ID} and {.envvar AIRTABLE_API_KEY} environment variables."
            ),
            parent = e,
            call = NULL
          )
        }
      ) |>
      httr2::resp_body_json()
    records <- c(records, response$records)
    offset <- response$offset
    if (is.null(offset)) break
  }
  cli::cli_inform("{length(records)} rows in the Airtable table {.val {table}}.")

  seen_fields <- unique(unlist(lapply(records, \(record) names(record$fields))))
  missing_fields <- setdiff(fields, seen_fields)
  if (length(missing_fields) > 0) {
    cli::cli_abort(c(
      "{cli::qty(length(missing_fields))}Field{?s} {.field {missing_fields}} not found in the Airtable table {.val {table}}.",
      i = "Fields found: {.field {all_values(sort(seen_fields))}}.",
      i = "Update the field names at the top of {.file {script_path}}."
    ))
  }
  records
}

# Linked records and lookup fields come as lists: keep the first value.
field_value <- function(record, field) {
  value <- unlist(record$fields[[field]])
  if (length(value) == 0) "" else trimws(as.character(value[[1]]))
}
field_values <- function(record, field) {
  trimws(as.character(unlist(record$fields[[field]])))
}

review_records <- fetch_records(reviews_table, reviews_fields)
reviewer_records <- fetch_records(reviewers_table, reviewers_fields)
guest_editor_records <- fetch_records(guest_editors_table, guest_editors_fields)
package_records <- fetch_records(packages_table, packages_fields)
author_records <- fetch_records(authors_table, authors_fields)

login_by_record_id <- setNames(
  vapply(reviewer_records, field_value, "", reviewers_fields[["github"]]),
  vapply(reviewer_records, `[[`, "", "id")
)
airtable_name_by_login <- setNames(
  vapply(reviewer_records, field_value, "", reviewers_fields[["name"]]),
  tolower(sub("^@", "", login_by_record_id))
)
# Placeholders such as "???" are not names.
airtable_name_by_login <- airtable_name_by_login[
  grepl("[[:alpha:]]", airtable_name_by_login)
]
reviewer_ids <- vapply(
  review_records,
  field_value,
  "",
  reviews_fields[["reviewer"]]
)

reviews <- data.frame(
  github = unname(ifelse(
    reviewer_ids %in% names(login_by_record_id),
    login_by_record_id[reviewer_ids],
    ""
  )),
  review_url = vapply(
    review_records,
    field_value,
    "",
    reviews_fields[["review_url"]]
  ),
  date = vapply(review_records, field_value, "", reviews_fields[["date"]]),
  package_id = vapply(review_records, field_value, "", reviews_fields[["package"]])
)

# Clean the reviews ----
# Review URLs come in several shapes, e.g. "[<review-url>](https://...)"
# or with trailing characters: keep the comment URL itself or, for a review
# written as an issue of another ropensci repository, the issue URL.
first_match <- function(values, pattern) {
  url_match <- regexpr(pattern, values, perl = TRUE)
  ifelse(
    url_match > 0,
    substring(values, url_match, url_match + attr(url_match, "match.length") - 1),
    ""
  )
}
comment_url_pattern <- "https://github\\.com/[^/]+/[^/]+/issues/[0-9]+#issuecomment-[0-9]+"
review_issue_pattern <- "https://github\\.com/ropensci/(?!onboarding/|software-review/)[^/]+/issues/[0-9]+(?![0-9#])"
reviews$review_url <- ifelse(
  first_match(reviews$review_url, comment_url_pattern) != "",
  first_match(reviews$review_url, comment_url_pattern),
  first_match(reviews$review_url, review_issue_pattern)
)

no_login <- reviews$github == "" & reviews$review_url != ""
if (any(no_login)) {
  cli::cli_warn(
    "Review{?s} without a reviewer GitHub login in Airtable, skipped: {.url {all_values(reviews$review_url[no_login])}}."
  )
}
reviews <- reviews[reviews$github != "" & reviews$review_url != "", ]
reviews$github <- sub("^@", "", reviews$github)
if (any(grepl("^rec[A-Za-z0-9]{14}$", reviews$github))) {
  cli::cli_abort(c(
    "The field {.field {reviewers_fields[['github']]}} of the Airtable table {.val {reviewers_table}} contains record IDs (linked records), not GitHub logins.",
    i = "Update the field names at the top of {.file {script_path}}."
  ))
}
reviews <- reviews[
  !duplicated(data.frame(tolower(reviews$github), reviews$review_url)),
]

# Airtable dates may come with a time: keep the day.
reviews$date <- substr(reviews$date, 1, 10)

# Dates ----
known_dates <- character()
if (file.exists(reviewers_path)) {
  for (reviewer in jsonlite::read_json(reviewers_path)) {
    for (review in reviewer$reviews) {
      known_dates[[review$url]] <- review$date
    }
  }
}

# The comment or issue at `url` on GitHub: its author and creation date, both
# "" if it does not exist (any longer). Memoised in memory only, for this run:
# authors are checked for renamed accounts.
fetch_github_item <- memoise::memoise(function(url) {
  parts <- regmatches(
    url,
    regexec(
      "github\\.com/([^/]+)/([^/]+)/issues/([0-9]+)(#issuecomment-([0-9]+))?",
      url
    )
  )[[1]]
  owner <- parts[[2]]
  repo <- parts[[3]]
  comment_id <- parts[[6]]
  github_item <- tryCatch(
    if (nzchar(comment_id)) {
      gh::gh(
        "GET /repos/{owner}/{repo}/issues/comments/{comment_id}",
        owner = owner,
        repo = repo,
        comment_id = comment_id
      )
    } else {
      gh::gh(
        "GET /repos/{owner}/{repo}/issues/{issue_number}",
        owner = owner,
        repo = repo,
        issue_number = parts[[4]]
      )
    },
    http_error_404 = \(e) NULL,
    http_error_410 = \(e) NULL,
    error = \(e) {
      cli::cli_abort("Could not fetch {.url {url}} from GitHub.", parent = e, call = NULL)
    }
  )
  if (is.null(github_item)) {
    list(author = "", date = "")
  } else {
    list(
      # A deleted account shows as "ghost".
      author = github_item$user$login %||% "ghost",
      date = substr(github_item$created_at, 1, 10)
    )
  }
})

for (i in which(reviews$date == "")) {
  url <- reviews$review_url[[i]]
  reviews$date[[i]] <- if (url %in% names(known_dates)) {
    known_dates[[url]]
  } else {
    fetch_github_item(url)$date
  }
}

no_date <- reviews$date == ""
if (any(no_date)) {
  cli::cli_warn(
    "Review{?s} without a date in Airtable whose GitHub comment could not be found, skipped: {.url {all_values(reviews$review_url[no_date])}}."
  )
}
reviews <- reviews[!no_date, ]

# Reviewer logins ----
review_authors <- vapply(
  reviews$review_url,
  \(url) fetch_github_item(url)$author,
  "",
  USE.NAMES = FALSE
)
not_fetched <- review_authors == ""
if (any(not_fetched)) {
  cli::cli_warn(
    "Review{?s} whose GitHub comment (or issue) could not be found, so the reviewer login was not checked: {.url {all_values(reviews$review_url[not_fetched])}}."
  )
}
login_mismatch <- !not_fetched &
  tolower(review_authors) != tolower(reviews$github) &
  !reviews$review_url %in% reviews_written_by_others
if (any(login_mismatch)) {
  # Only the current GitHub author: the Airtable login can be a deadname,
  # and the logs of the weekly workflow are public.
  mismatches <- sprintf(
    "%s (written by GitHub user \"%s\")",
    reviews$review_url[login_mismatch],
    review_authors[login_mismatch]
  )
  cli::cli_warn(c(
    "{cli::qty(length(mismatches))}Review{?s} written on GitHub by another account than the reviewer login in Airtable (renamed, reclaimed or deleted account, or wrong reviewer): {all_values(mismatches)}.",
    i = "Find each review in the Airtable table {.val {reviews_table}}; if the GitHub author is the reviewer, update the {.field {reviewers_fields[['github']]}} field of that reviewer in the Airtable table {.val {reviewers_table}}, and check its {.field {reviewers_fields[['name']]}} field for an outdated name."
  ))
}

# Packages ----
# The submission issue, as "https://github.com/ropensci/<repo>/issues/<number>",
# and its number, the key that matches reviews and submissions to packages.
submission_issue_url <- function(value) {
  pattern <- "https://github\\.com/ropensci/(onboarding|software-review)/issues/[0-9]+"
  url_match <- regmatches(value, regexpr(pattern, value))
  if (length(url_match) == 0) "" else url_match
}
submission_key <- function(url) {
  vapply(url, \(one_url) sub(".*/issues/", "", submission_issue_url(one_url)), "", USE.NAMES = FALSE)
}

# A review written as an issue of another repository gets the submission of
# the package it is linked to in the reviews table.
submission_by_package_id <- setNames(
  vapply(
    package_records,
    \(record) submission_issue_url(field_value(record, packages_fields[["submission"]])),
    ""
  ),
  vapply(package_records, `[[`, "", "id")
)
reviews$submission <- ifelse(
  submission_key(reviews$review_url) != "",
  sub("#.*", "", reviews$review_url),
  unname(submission_by_package_id[reviews$package_id])
)
reviews$submission[is.na(reviews$submission)] <- ""
# Such a review takes its package name from the linked row, which may have no
# submission (a legacy package such as geojsonio, older than software review).
name_by_package_id <- setNames(
  vapply(package_records, field_value, "", packages_fields[["name"]]),
  vapply(package_records, `[[`, "", "id")
)
reviews$linked_package_name <- ifelse(
  submission_key(reviews$review_url) == "",
  unname(name_by_package_id[reviews$package_id]),
  ""
)
reviews$linked_package_name[is.na(reviews$linked_package_name)] <- ""
unlinked_issue_reviews <- submission_key(reviews$review_url) == "" &
  reviews$linked_package_name == ""
if (any(unlinked_issue_reviews)) {
  cli::cli_warn(
    "{cli::qty(sum(unlinked_issue_reviews))}Review{?s} outside ropensci/software-review not linked to a package in the {.field {reviews_fields[['package']]}} field of the Airtable table {.val {reviews_table}}, shown without a package name: {.url {all_values(reviews$review_url[unlinked_issue_reviews])}}."
  )
}

packages <- data.frame(
  record_id = vapply(package_records, `[[`, "", "id"),
  name = vapply(package_records, field_value, "", packages_fields[["name"]]),
  submission = vapply(
    package_records,
    \(record) submission_issue_url(field_value(record, packages_fields[["submission"]])),
    ""
  ),
  date = substr(
    vapply(package_records, field_value, "", packages_fields[["date"]]),
    1,
    10
  )
)
packages$key <- submission_key(packages$submission)
# Rows with neither a submission URL nor a date are legacy packages, older than
# software review (e.g. geojsonio): only their reviews can use them.
legacy_packages <- packages$key == "" & packages$date == ""
incomplete_packages <- !legacy_packages &
  (packages$name == "" | packages$key == "" | packages$date == "")
if (any(incomplete_packages)) {
  cli::cli_warn(
    "{cli::qty(sum(incomplete_packages))}Row{?s} of the Airtable table {.val {packages_table}} without a package name, a ropensci/software-review issue URL or a submission date, skipped: {.val {all_values(packages$name[incomplete_packages])}}."
  )
}
complete_packages <- packages[!incomplete_packages & !legacy_packages, ]

# Reviews name their package whatever its status. Authors and guest editors
# only get approved packages.
software_review_issues <- gh::gh(
  "GET /repos/ropensci/software-review/issues",
  state = "all",
  per_page = 100,
  .limit = Inf,
  .progress = FALSE
)
approved_keys <- as.character(unlist(lapply(software_review_issues, \(issue) {
  label_names <- vapply(issue$labels, `[[`, "", "name")
  if (any(grepl(approved_label_pattern, label_names))) issue$number
})))
if (length(approved_keys) == 0) {
  cli::cli_abort(c(
    "No issue of ropensci/software-review has a label matching {.val {approved_label_pattern}}.",
    i = "Update {.code approved_label_pattern} in {.file {script_path}}."
  ))
}
approved_without_package <- setdiff(approved_keys, complete_packages$key)
if (length(approved_without_package) > 0) {
  missing_urls <- paste0(
    "https://github.com/ropensci/software-review/issues/",
    sort(as.integer(approved_without_package))
  )
  cli::cli_warn(
    "{cli::qty(length(missing_urls))}Approved submission{?s} missing from the Airtable table {.val {packages_table}}, so their package names and authors are not shown: {.url {all_values(missing_urls)}}."
  )
}
approved_packages <- complete_packages[complete_packages$key %in% approved_keys, ]

# Several packages can share a submission, e.g. agroclimatico and agromet.
package_names <- function(url, packages) {
  as.list(sort(unique(packages$name[packages$key == submission_key(url)])))
}
package_date <- function(url, packages) {
  dates <- packages$date[packages$key == submission_key(url)]
  if (length(dates) == 0) "" else min(dates)
}

# Guest editors ----
linked_login <- function(record_id) {
  if (record_id %in% names(login_by_record_id)) {
    sub("^@", "", login_by_record_id[[record_id]])
  } else {
    ""
  }
}

submission_url <- function(record) {
  submission_url_pattern <- "https://github\\.com/[^/]+/[^/]+/issues/[0-9]+"

  value <- field_value(record, guest_editors_fields[["submission"]])
  url_match <- regmatches(value, regexpr(submission_url_pattern, value))
  if (length(url_match) == 0) "" else url_match
}
guest_submissions <- data.frame(
  github = vapply(
    guest_editor_records,
    \(record) linked_login(field_value(record, guest_editors_fields[["editor"]])),
    ""
  ),
  submission = vapply(guest_editor_records, submission_url, "")
)
incomplete <- guest_submissions$github == "" | guest_submissions$submission == ""
if (any(incomplete)) {
  cli::cli_warn(
    "{sum(incomplete)} row{?s} of the Airtable table {.val {guest_editors_table}} without a guest editor GitHub login or a submission URL, skipped."
  )
}
guest_submissions <- guest_submissions[!incomplete, ]

known_submission_dates <- character()
if (file.exists(guest_editors_path)) {
  for (guest_editor in jsonlite::read_json(guest_editors_path)) {
    for (submission in guest_editor$submissions) {
      # Older versions of the file have URLs without dates.
      if (is.list(submission) && nzchar(submission$date %||% "")) {
        known_submission_dates[[submission$url]] <- submission$date
      }
    }
  }
}
submission_urls <- unique(guest_submissions$submission)
submission_dates <- vapply(
  submission_urls,
  \(url) {
    approved_date <- package_date(url, approved_packages)
    if (nzchar(approved_date)) {
      approved_date
    } else if (url %in% names(known_submission_dates)) {
      known_submission_dates[[url]]
    } else {
      fetch_github_item(url)$date
    }
  },
  ""
)
no_submission_date <- submission_dates == ""
if (any(no_submission_date)) {
  cli::cli_warn(
    "Submission{?s} whose GitHub issue could not be found, skipped: {.url {all_values(submission_urls[no_submission_date])}}."
  )
}
guest_submissions <- guest_submissions[
  !guest_submissions$submission %in% submission_urls[no_submission_date],
]

guest_logins <- guest_submissions$github[!duplicated(tolower(guest_submissions$github))]

# Authors ----
author_login_by_record_id <- setNames(
  sub("^@", "", vapply(author_records, field_value, "", authors_fields[["github"]])),
  vapply(author_records, `[[`, "", "id")
)
author_ids_by_package_id <- setNames(
  lapply(package_records, \(record) {
    c(
      field_values(record, packages_fields[["author"]]),
      field_values(record, packages_fields[["other_authors"]])
    )
  }),
  vapply(package_records, `[[`, "", "id")
)
authorships <- do.call(
  rbind,
  lapply(seq_len(nrow(approved_packages)), function(i) {
    author_ids <- author_ids_by_package_id[[approved_packages$record_id[[i]]]]
    data.frame(
      github = unname(ifelse(
        author_ids %in% names(author_login_by_record_id),
        author_login_by_record_id[author_ids],
        ""
      )),
      submission = rep(approved_packages$submission[[i]], length(author_ids)),
      date = rep(approved_packages$date[[i]], length(author_ids)),
      package = rep(approved_packages$name[[i]], length(author_ids))
    )
  })
)
# Placeholders ("github_handle1"), several logins or template text in one
# cell are not GitHub logins.
invalid_login <- !grepl("^[A-Za-z0-9][A-Za-z0-9-]*$", authorships$github)
if (any(invalid_login)) {
  # The cell itself is not shown: it can hold a name (e.g. pasted template
  # text), and the logs of the weekly workflow are public.
  invalid_packages <- unique(sprintf(
    "%s (%s)",
    authorships$package[invalid_login],
    authorships$submission[invalid_login]
  ))
  cli::cli_warn(c(
    "{cli::qty(sum(invalid_login))}Author{?s} whose {.field {authors_fields[['github']]}} field in the Airtable table {.val {authors_table}} is not a GitHub login, skipped, for the {cli::qty(length(invalid_packages))}package{?s}: {all_values(invalid_packages)}.",
    i = "Find them in the {.field {packages_fields[c('author', 'other_authors')]}} fields of these packages."
  ))
}
authorships <- authorships[!invalid_login, ]
authorships <- authorships[
  !duplicated(data.frame(tolower(authorships$github), authorships$package)),
]

# Names ----
# The names of GitHub profiles, by lowercase login ("" without a name or a
# profile), 100 logins per GraphQL query: one REST request per person would
# exceed the rate limit of the workflow's GITHUB_TOKEN.
fetch_profile_names <- function(logins) {
  batches <- split(logins, ceiling(seq_along(logins) / 100))
  names_by_batch <- lapply(batches, function(batch) {
    variables <- setNames(as.list(batch), paste0("login", seq_along(batch)))
    query <- sprintf(
      "query(%s) { %s }",
      toString(sprintf("$%s: String!", names(variables))),
      paste(
        sprintf("%s: user(login: $%s) { name }", names(variables), names(variables)),
        collapse = " "
      )
    )
    response <- gh::gh_gql(query, variables = variables)
    # Renamed or deleted accounts are not found: the fallbacks apply.
    errors <- Filter(\(error) !identical(error$type, "NOT_FOUND"), response$errors)
    if (length(errors) > 0) {
      cli::cli_abort(
        "GitHub GraphQL error when fetching profile names: {errors[[1]]$message}"
      )
    }
    vapply(
      names(variables),
      \(alias) trimws(response$data[[alias]]$name %||% ""),
      ""
    )
  })
  setNames(as.character(unlist(names_by_batch, use.names = FALSE)), logins)
}
github_name_by_login <- fetch_profile_names(unique(tolower(c(
  reviews$github,
  guest_submissions$github,
  authorships$github
))))

# Spaces count: "Roman Flury" is a name, even for the login romanflury.
only_login <- function(name, login) {
  normalize <- \(x) chartr("_", "-", tolower(x))
  normalize(name) == normalize(login)
}
profile_name <- function(login) {
  github_name <- github_name_by_login[[tolower(login)]]
  airtable_name <- airtable_name_by_login[tolower(login)]
  if (nzchar(github_name) && !only_login(github_name, login)) {
    github_name
  } else if (!is.na(airtable_name)) {
    unname(airtable_name)
  } else {
    login
  }
}

reviewer_keys <- unique(tolower(reviews$github))
reviewers <- lapply(reviewer_keys, function(key) {
  own_reviews <- reviews[tolower(reviews$github) == key, ]
  own_reviews <- own_reviews[order(own_reviews$date, own_reviews$review_url), ]
  login <- own_reviews$github[[1]]
  list(
    github = login,
    name = profile_name(login),
    reviews = lapply(seq_len(nrow(own_reviews)), function(i) {
      list(
        url = own_reviews$review_url[[i]],
        date = own_reviews$date[[i]],
        packages = if (nzchar(own_reviews$linked_package_name[[i]])) {
          list(own_reviews$linked_package_name[[i]])
        } else {
          package_names(own_reviews$submission[[i]], complete_packages)
        }
      )
    })
  )
})

issue_number <- function(url) as.integer(sub(".*/issues/", "", url))
guest_editors <- lapply(guest_logins, function(login) {
  own_submissions <- unique(
    guest_submissions$submission[tolower(guest_submissions$github) == tolower(login)]
  )
  list(
    github = login,
    name = profile_name(login),
    submissions = lapply(
      own_submissions[order(issue_number(own_submissions))],
      \(url) {
        list(
          url = url,
          date = submission_dates[[url]],
          packages = package_names(url, approved_packages)
        )
      }
    )
  )
})

authors <- lapply(unique(tolower(authorships$github)), function(key) {
  own_packages <- authorships[tolower(authorships$github) == key, ]
  own_packages <- own_packages[
    order(own_packages$date, own_packages$submission, own_packages$package),
  ]
  login <- own_packages$github[[1]]
  list(
    github = login,
    name = profile_name(login),
    submissions = lapply(unique(own_packages$submission), function(url) {
      same_submission <- own_packages$submission == url
      list(
        url = url,
        date = own_packages$date[same_submission][[1]],
        packages = as.list(own_packages$package[same_submission])
      )
    })
  )
})

# Write, sorted by name (ignoring case and accents) ----
sort_key <- function(x) tolower(iconv(x, "UTF-8", "ASCII//TRANSLIT", sub = ""))
write_people <- function(people, path) {
  names_and_logins <- vapply(
    people,
    \(person) paste(sort_key(person$name), tolower(person$github)),
    ""
  )
  dir.create(dirname(path), showWarnings = FALSE, recursive = TRUE)
  jsonlite::write_json(
    people[order(names_and_logins, method = "radix")],
    path,
    auto_unbox = TRUE,
    pretty = TRUE
  )
}

write_people(reviewers, reviewers_path)
cli::cli_inform(
  "{length(reviewers)} reviewers, {nrow(reviews)} reviews written to {.file {reviewers_path}}."
)
write_people(guest_editors, guest_editors_path)
cli::cli_inform(
  "{length(guest_editors)} guest editors, {nrow(guest_submissions)} submissions written to {.file {guest_editors_path}}."
)
write_people(authors, authors_path)
cli::cli_inform(
  "{length(authors)} authors, {nrow(authorships)} packages written to {.file {authors_path}}."
)
