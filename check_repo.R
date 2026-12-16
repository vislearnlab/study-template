# Looks for common problems before you push. Run with: Rscript check_repo.R
# It catches common mistakes, not all of them. Look at your data files too.

problems <- character()
flag <- function(...) problems <<- c(problems, paste0(...))

# Every file that is on GitHub, or would be after `git add`
git_args <- c("-c", "core.quotepath=off", "ls-files", "--cached", "--others", "--exclude-standard")
run_git <- function(command, args) {
  out <- tryCatch(
    suppressWarnings(system2(command, args, stdout = TRUE, stderr = FALSE)),
    error = function(e) structure(character(), status = 1)
  )
  if (is.null(attr(out, "status"))) out else NULL
}
files <- run_git("git", git_args)
# An Intel build of R on an Apple Silicon Mac has to ask for the native git
if (is.null(files) && Sys.info()[["sysname"]] == "Darwin") {
  files <- run_git("arch", c("-arm64", "git", git_args))
}
if (is.null(files)) stop("Could not list files with git. Run this from inside the repository.")
files <- files[file.exists(files)]

# 1. Raw data
for (f in grep("^data/raw/", files, value = TRUE)) {
  if (basename(f) != "README.md") flag(f, ": raw data should not be on GitHub")
}

# 2. Passwords and very large files
for (f in files[basename(files) %in% c(".env", ".Renviron")]) flag(f, ": may contain passwords")
for (f in files[file.size(files) > 50e6]) flag(f, ": larger than 50 MB")

# 3. Paths that only work on one computer
code <- grep("\\.(R|Rmd|qmd|py|ipynb|sh|js|m)$", files, value = TRUE, ignore.case = TRUE)
for (f in setdiff(code, "check_repo.R")) {
  lines <- readLines(f, warn = FALSE)
  if (any(grepl("(/Users/|/home/|C:\\\\+Users)", lines, useBytes = TRUE))) {
    flag(f, ": has a path with a username in it; use here() instead")
  }
}

# 4. Identifying information in shared data
id_columns <- paste0(
  "(^|_)(name|first_?name|last_?name|full_?name|child_?name|parent_?name|email|e_?mail|phone|",
  "address|ip|ip_?address|dob|birth_?date|birth_?day|date_of_birth|test_?date|",
  "prolific_?(pid|id)|worker_?id|zip|zip_?code)($|_)"
)
id_values <- c(
  "an email address" = "[[:alnum:]._%+-]+@[[:alnum:].-]+\\.[[:alpha:]]{2,}",
  "a Prolific or CHS ID" =
    "\\b([0-9a-f]{24}|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\\b",
  "a full date" = "\\b((19|20)[0-9]{2}-[0-9]{2}-[0-9]{2}|[0-9]{1,2}/[0-9]{1,2}/([0-9]{2}|[0-9]{4}))\\b",
  "a path with a username" = "(/Users/|/home/)"
)
read_table <- function(f) {
  sep <- if (grepl("\\.tsv$", f, ignore.case = TRUE)) "\t" else ","
  read.csv(f, sep = sep, colClasses = "character", check.names = FALSE)
}

shared <- grep("^data/.*\\.(csv|tsv)$", files, value = TRUE, ignore.case = TRUE)
shared <- shared[!grepl("^data/raw/", shared) & shared != "data/data_dictionary.csv"]
for (f in shared) {
  d <- read_table(f)
  # snake_case version of each name, so birthDate and Birth Date are caught too
  snake <- gsub("[^a-z0-9]+", "_", tolower(gsub("([a-z])([A-Z])", "\\1_\\2", names(d))))
  for (column in names(d)[grepl(id_columns, snake)]) {
    flag(f, ": column `", column, "` may identify participants")
  }
  for (column in names(d)) {
    for (kind in names(id_values)) {
      if (any(grepl(id_values[[kind]], d[[column]], perl = TRUE, ignore.case = TRUE))) {
        flag(f, ": column `", column, "` contains ", kind)
      }
    }
  }
}

# Formats this script cannot look inside
for (f in grep("^data/.*\\.(rds|rdata|rda|xlsx?|json|zip|parquet|feather|pkl)$",
               files, value = TRUE, ignore.case = TRUE)) {
  if (!grepl("^data/raw/", f)) message("Not checked, look at it yourself: ", f)
}

# 5. Data dictionary matches the data
dictionary <- read.csv("data/data_dictionary.csv", colClasses = "character")
preprocessed <- grep("^data/preprocessed/", shared, value = TRUE)
in_data <- unlist(lapply(preprocessed, function(f) {
  paste(sub("^data/preprocessed/", "", f), names(read_table(f)), sep = " / ")
}))
in_dictionary <- paste(dictionary$file, dictionary$column, sep = " / ")
in_dictionary <- in_dictionary[nrow(dictionary) > 0]
for (x in setdiff(in_data, in_dictionary)) flag("data dictionary is missing: ", x)
for (x in setdiff(in_dictionary, in_data)) flag("data dictionary describes something that does not exist: ", x)

if (length(problems) > 0) {
  cat("Problems found:\n", paste0("- ", problems, "\n"), sep = "")
  quit(status = 1)
}
cat("No problems found in", length(files), "files.\n")
