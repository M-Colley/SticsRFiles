# first test from 10 to 11------------------------------------------------------

starting_version <- "V10.0"
target_version <- "V11.0"

context(paste("Upgrading xml files to", target_version))

path_from <- get_examples_path("xml", stics_version = starting_version)

# Copy example to test in tempdir since the files will be modified by set_param
path <- file.path(tempdir(), paste0("upgrade_to_", target_version))
if (!dir.exists(path)) dir.create(path)
file.copy(
  from = file.path(path_from, list.files(path_from)),
  to = file.path(path, list.files(path_from)),
  overwrite = TRUE
)


out_path <- file.path(path, paste0("out_xml_", target_version))
if (!dir.exists(out_path)) dir.create(out_path)

#
par_gen <- file.path(path, "param_gen.xml")
par_new <- file.path(path, "param_newform.xml")

upgrade_ini_xml(
  file = file.path(path, "file_ini.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_plt_xml(
  file = file.path(path, "file_plt.xml"),
  out_dir = out_path,
  param_gen_file = par_gen,
  param_newform_file = par_new,
  warning = FALSE
)

upgrade_sta_xml(
  file = file.path(path, "file_sta.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_tec_xml(
  file = file.path(path, "file_tec.xml"),
  out_dir = out_path,
  param_gen_file = par_gen,
  param_newform_file = par_new
)


upgrade_param_gen_xml(
  file = par_gen,
  out_dir = out_path
)

upgrade_param_newform_xml(
  file = par_new,
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_sols_xml(
  file = file.path(path, "sols.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_usms_xml(
  file = file.path(path, "usms.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

target_path <- get_examples_path("xml", stics_version = target_version)
for (file_path in list.files(out_path, full.names = TRUE)) {
  file_name <- basename(file_path)
  # loading files
  out_xml <- xmldocument(file_path)
  target_xml <- xmldocument(file.path(target_path, file_name))

  test_that(paste(file_name, "XML documents match"), {
    expect_equal(out_xml@content, target_xml@content)
  })
}

# second test from 9 to 10------------------------------------------------------
starting_version <- "V9.2"
target_version <- "V10.0"

context(paste("Upgrading xml files to", target_version))

path_from <- get_examples_path("xml", stics_version = starting_version)

# Copy example to test in tempdir since the files will be modified by set_param
path <- file.path(tempdir(), paste0("upgrade_to_", target_version))
if (!dir.exists(path)) dir.create(path)
file.copy(
  from = file.path(path_from, list.files(path_from)),
  to = file.path(path, list.files(path_from)),
  overwrite = TRUE
)


out_path <- file.path(path, paste0("out_xml", target_version))
if (!dir.exists(out_path)) dir.create(out_path)

par_gen <- file.path(path, "param_gen.xml")
par_new <- file.path(path, "param_newform.xml")

upgrade_ini_xml(
  file = file.path(path, "file_ini.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_plt_xml(
  file = file.path(path, "file_plt.xml"),
  out_dir = out_path,
  param_gen_file = par_gen,
  param_newform_file = par_new,
  warning = FALSE
)

upgrade_sta_xml(
  file = file.path(path, "file_sta.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_tec_xml(
  file = file.path(path, "file_tec.xml"),
  out_dir = out_path,
  param_gen_file = par_gen,
  param_newform_file = par_new
)


upgrade_param_gen_xml(
  file = par_gen,
  out_dir = out_path
)

upgrade_param_newform_xml(
  file = par_new,
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_sols_xml(
  file = file.path(path, "sols.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

upgrade_usms_xml(
  file = file.path(path, "usms.xml"),
  out_dir = out_path,
  param_gen_file = par_gen
)

target_path <- get_examples_path("xml", stics_version = target_version)
for (file_path in list.files(out_path, full.names = TRUE)) {
  file_name <- basename(file_path)
  # loading files
  out_xml <- xmldocument(file_path)
  target_xml <- xmldocument(file.path(target_path, file_name))

  test_that(paste(file_name, "XML documents match"), {
    expect_equal(out_xml@content, target_xml@content)
  })
}

# third test from 9.0 to 10 (missing residue incorporation in param_newform.xml)
test_that("upgrade_tec_xml handles V9.0 without residue incorporation", {
  path_v90 <- get_examples_path("xml", stics_version = "V9.0")
  work_dir <- file.path(tempdir(), "upgrade_v90_to_v10")
  out_dir <- file.path(work_dir, "out")
  on.exit(unlink(work_dir, recursive = TRUE), add = TRUE)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

  par_gen_v90 <- file.path(work_dir, "param_gen.xml")
  par_new_v90 <- file.path(work_dir, "param_newform.xml")
  tec_v90 <- file.path(work_dir, "file_tec.xml")
  file.copy(file.path(path_v90, "param_gen.xml"), par_gen_v90, overwrite = TRUE)
  file.copy(
    file.path(path_v90, "param_newform.xml"),
    par_new_v90,
    overwrite = TRUE
  )
  file.copy(file.path(path_v90, "file_tec.xml"), tec_v90, overwrite = TRUE)

  # Modify non-residue-incorporation values to verify positional alignment
  set_param_xml(
    par_new_v90,
    param = c("codetempfauche", "datedeb_irrigauto"),
    values = list(2, 150),
    overwrite = TRUE
  )

  expect_error(
    upgrade_tec_xml(
      file = tec_v90,
      out_dir = out_dir,
      param_gen_file = par_gen_v90,
      param_newform_file = par_new_v90,
      overwrite = TRUE
    ),
    NA
  )

  out_tec <- file.path(out_dir, "file_tec.xml")
  expect_true(file.exists(out_tec))
  expect_equal(get_xml_file_version(out_tec), "V10.0.0")

  vals <- get_param_xml(
    out_tec,
    param = c(
      "codetempfauche",
      "code_auto_profres",
      "resk",
      "resz",
      "codedate_irrigauto",
      "datedeb_irrigauto"
    )
  )[[1]]
  expect_equal(vals$codetempfauche, 2)
  expect_equal(vals$code_auto_profres, 1)
  expect_equal(vals$resk, 0.14)
  expect_equal(vals$resz, 5)
  expect_equal(vals$codedate_irrigauto, 3)
  expect_equal(vals$datedeb_irrigauto, 150)
})

test_that("upgrade_tec_xml transfers residue incorporation when present", {
  path_v92 <- get_examples_path("xml", stics_version = "V9.2")
  work_dir <- file.path(tempdir(), "upgrade_v92_res_incorp")
  out_dir <- file.path(work_dir, "out")
  on.exit(unlink(work_dir, recursive = TRUE), add = TRUE)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

  par_gen_v92 <- file.path(work_dir, "param_gen.xml")
  par_new_v92 <- file.path(work_dir, "param_newform.xml")
  tec_v92 <- file.path(work_dir, "file_tec.xml")
  file.copy(file.path(path_v92, "param_gen.xml"), par_gen_v92, overwrite = TRUE)
  file.copy(
    file.path(path_v92, "param_newform.xml"),
    par_new_v92,
    overwrite = TRUE
  )
  file.copy(file.path(path_v92, "file_tec.xml"), tec_v92, overwrite = TRUE)

  set_param_xml(
    par_new_v92,
    param = c("code_auto_profres(1)", "resk(1)", "resz(1)"),
    values = list(2, 0.25, 7),
    overwrite = TRUE
  )

  upgrade_tec_xml(
    file = tec_v92,
    out_dir = out_dir,
    param_gen_file = par_gen_v92,
    param_newform_file = par_new_v92,
    overwrite = TRUE
  )

  out_tec <- file.path(out_dir, "file_tec.xml")
  vals <- get_param_xml(
    out_tec,
    param = c("code_auto_profres", "resk", "resz")
  )[[1]]
  expect_equal(vals$code_auto_profres, 2)
  expect_equal(vals$resk, 0.25)
  expect_equal(vals$resz, 7)
})
