# shellcheck disable=SC2030,SC2031

# cSpell: ignore abcbca dadjn dnawdjka kdadjn kdawnj kdawnjd nawdjka nkdadjn noooooo somevalue

bats_require_minimum_version '1.10.0'

load 'bats_support/load'
load 'bats_assert/load'

# shellcheck disable=SC2034
BATS_TEST_NAME_PREFIX='40-utils            :: '

function setup_file() {
  export LOG_LEVEL='debug'
}

# shellcheck source=../libbash
function setup() { source libbash 'log' 'utils' ; }

@test "module is correctly sourced" {
  run bash -c "( source libbash 'utils' ; )"
  assert_success
}

@test "module is correctly sourced with other modules" {
  run bash -c "( source libbash 'errors' 'log' 'utils' ; )"
  assert_success

  run bash -c "( source libbash 'utils' 'errors' 'log' ; )"
  assert_success
}

@test "'libbash::utils::split_into_array' works correctly" {
  run libbash::utils::split_into_array
  assert_failure
  assert_output --partial 'array name is required'

  run libbash::utils::split_into_array FOO
  assert_failure
  assert_output --partial 'string to split is required'

  local prefix="export LOG_LEVEL=error ; source libbash 'log' 'utils' ; libbash::utils::split_into_array FOO"
  # shellcheck disable=SC2016
  local suffix='; echo "${FOO[*]}"'

  run bash -c "${prefix} 'a:b:c:d' ${suffix}"
  assert_success
  assert_output 'a b c d'

  run bash -c "${prefix} 'a:b:c:d' 'x' ${suffix}"
  assert_success
  assert_output 'a:b:c:d'

  run bash -c "${prefix} 'a:b:c:d' 'a' ${suffix}"
  assert_success
  assert_output ':b:c:d'

  run bash -c "${prefix} 'a:b:c:d' 'b' ${suffix}"
  assert_success
  assert_output 'a: :c:d'

  run bash -c "${prefix} 'a:b:c:d' 'd' ${suffix}"
  assert_success
  assert_output 'a:b:c:'

  run bash -c "${prefix} '/usr/local/bin' '\/' ${suffix}"
  assert_success
  assert_output 'usr local bin'

  run bash -c "${prefix} 'a: b: c: d' ': ' ${suffix}"
  assert_success
  assert_output 'a b c d'

  run bash -c "${prefix} ' :a :b :c :d' ' :' ${suffix}"
  assert_success
  assert_output 'a b c d'

  run bash -c "${prefix} ':a :b :c :d' ' :' ${suffix}"
  assert_success
  assert_output ':a b c d'

  run bash -c "${prefix} '[a[b[c[d' '\[' ${suffix}"
  assert_success
  assert_output 'a b c d'

  run bash -c "${prefix} 'a b c d' ' ' ${suffix}"
  assert_success
  assert_output 'a b c d'

  run bash -c "${prefix} 'a lol b lol c lol d' ' lol ' ${suffix}"
  assert_success
  assert_output 'a b c d'

  local delimiter
  for delimiter in '.' '*' '|' '^' '$' '&' '[' ']'; do
    run bash -c "${prefix} 'a${delimiter}b${delimiter}c' '${delimiter}' ${suffix}"
    assert_success
    assert_output 'a b c'
  done

  local array
  for array in delimiter string array_name; do
    run bash -c "source libbash 'utils' ; libbash::utils::split_into_array ${array} 'a:b' ; echo \"\${${array}[*]}\""
    assert_success
    assert_output 'a b'
  done

  # shellcheck disable=SC1003
  run libbash::utils::split_into_array FOO 'a\b' '\'
  assert_failure
  assert_output --partial 'Delimiter must not consist of backslashes only'
}

@test "'libbash::utils::line_is_comment_or_blank' works correctly" {
  run libbash::utils::line_is_comment_or_blank '# nkdadjn'
  assert_success
  run libbash::utils::line_is_comment_or_blank '    # nkdadjn'
  assert_success
  run libbash::utils::line_is_comment_or_blank '    #### nk#dadjn #'
  assert_success
  run libbash::utils::line_is_comment_or_blank '#### nkdadjn'
  assert_success
  run libbash::utils::line_is_comment_or_blank '// kdawnjd' '//'
  assert_success
  run libbash::utils::line_is_comment_or_blank '   // kdawnjd' '//'
  assert_success
  run libbash::utils::line_is_comment_or_blank '// kdawnj//d' '//'
  assert_success
  run libbash::utils::line_is_comment_or_blank '//' '//'
  assert_success
  run libbash::utils::line_is_comment_or_blank ''
  assert_success

  run libbash::utils::line_is_comment_or_blank 'nkdadjn'
  assert_failure
  run libbash::utils::line_is_comment_or_blank 'n#kdadjn'
  assert_failure
  run libbash::utils::line_is_comment_or_blank 'nkdadjn #'
  assert_failure
  run libbash::utils::line_is_comment_or_blank '/' '//'
  assert_failure

  run libbash::utils::line_is_comment_or_blank ' '
  assert_success

  run libbash::utils::line_is_comment_or_blank '# '
  assert_success

  run libbash::utils::line_is_comment_or_blank ' #    '
  assert_success

  run libbash::utils::line_is_comment_or_blank ' # ' '//'
  assert_failure

  run libbash::utils::line_is_comment_or_blank ' //' '//'
  assert_success

  run libbash::utils::line_is_comment_or_blank '//  ' '//'
  assert_success

  run libbash::utils::line_is_comment_or_blank ' dnawdjka'
  assert_failure

  run libbash::utils::line_is_comment_or_blank 'dnawdjka'
  assert_failure

  run libbash::utils::line_is_comment_or_blank 'd#nawdjka'
  assert_failure

  run libbash::utils::line_is_comment_or_blank 'abc' '.'
  assert_failure

  run libbash::utils::line_is_comment_or_blank ' . abc' '.'
  assert_success
}

@test "'libbash::utils::escape' works correctly" {
  set -E
  shopt -s inherit_errexit

  run libbash::utils::escape 'abc.bca' '.'
  assert_output 'abc\.bca'

  run libbash::utils::escape 'abc.b.ca' '.'
  assert_output 'abc\.b\.ca'

  run libbash::utils::escape 'abcbca' '.'
  assert_output 'abcbca'

  run libbash::utils::escape 'uff' 'f'
  assert_success
  assert_output 'u\f\f'

  run libbash::utils::escape 'a*b*' '*'
  assert_output 'a\*b\*'

  run libbash::utils::escape 'a?b' '?'
  assert_output 'a\?b'

  run libbash::utils::escape 'a&b' '&'
  assert_output 'a\&b'

  # shellcheck disable=SC1003
  run libbash::utils::escape 'dka' '\\'
  assert_failure
  assert_output --partial 'Escape character is not allowed to be or contain a backslash'
  assert_output --partial "(use 'libbash::utils::escape_backslash')"

  run libbash::utils::escape
  assert_failure
  assert_output --partial 'A string to escape is required'

  run libbash::utils::escape 'dka'
  assert_failure
  assert_output --partial 'Escape character(s) required'
}

@test "'libbash::utils::escape_backslash' works correctly" {
  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash '\'
  # shellcheck disable=SC1003
  assert_output '\\'

  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash '\\'
  # shellcheck disable=SC1003
  assert_output '\\\\'

  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash '\ \\'
  # shellcheck disable=SC1003
  assert_output '\\ \\\\'

  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash '\'
  assert_success
  # shellcheck disable=SC1003
  assert_output '\\'

  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash '\\'
  assert_success
  # shellcheck disable=SC1003
  assert_output '\\\\'

  run libbash::utils::escape_backslash 'a'
  assert_success
  assert_output 'a'

  run libbash::utils::escape_backslash '\a'
  assert_success
  assert_output '\\a'

  # shellcheck disable=SC1003
  run libbash::utils::escape_backslash 'a\'
  assert_success
  # shellcheck disable=SC1003
  assert_output 'a\\'

  run libbash::utils::escape_backslash 'a\a'
  assert_success
  assert_output 'a\\a'

  run libbash::utils::escape_backslash 'a\\\aa'
  assert_success
  assert_output 'a\\\\\\aa'
}

@test "exit wrappers work correctly" {
  run libbash::utils::exit_success
  assert_success

  run libbash::utils::exit_failure 1
  assert_failure 1

  run libbash::utils::exit_failure 2
  assert_failure 2

  run libbash::utils::exit_failure 0
  assert_failure 1
  assert_output --partial "Called 'libbash::utils::exit_failure' with exit code 0 or >127"

  run libbash::utils::exit_failure a
  assert_failure 1
  assert_output --partial "Called 'libbash::utils::exit_failure' with non-number exit code"

  run libbash::utils::exit_failure 2 'oh my god!'
  assert_failure 2
  assert_output --partial 'oh my god!'

  function test_libbash::utils::exit_failure_show_callstack() {
    libbash::utils::exit_failure_show_callstack 4 'noooooo'
  }

  run test_libbash::utils::exit_failure_show_callstack
  assert_failure 4
  assert_output --partial 'call stack (most recent call first):'
  assert_output --partial 'libbash::utils::exit_failure_show_callstack'
  assert_output --partial 'noooooo'
  assert_equal "$(grep -c 'call stack' <<< "${output}")" 1
}

@test "return wrappers work correctly" {
  run libbash::utils::return_success
  assert_success

  run libbash::utils::return_failure 1
  assert_failure 1

  run libbash::utils::return_failure 2
  assert_failure 2

  run libbash::utils::return_failure 0
  assert_failure 1
  assert_output --partial "Called 'libbash::utils::return_failure' with exit code 0 or >127"

  run libbash::utils::return_failure a
  assert_failure 1
  assert_output --partial "Called 'libbash::utils::return_failure' with non-number exit code"

  run libbash::utils::return_failure 2 'Hey :D'
  assert_failure
  assert_output --partial ': Hey :D'

  run libbash::utils::return_failure 2
  assert_failure 2
  refute_output

  # an invalid code must not exit the caller
  run bash -c "source libbash 'utils' ; libbash::utils::return_failure 'message' ; echo \"returned \${?}\""
  assert_success
  assert_line 'returned 1'
}

@test "'libbash::utils::exit_checked' works correctly" {
  local code
  for code in 0 1 9 10 42 255; do
    run libbash::utils::exit_checked "${code}"
    assert_equal "${status}" "${code}"
    refute_output
  done

  for code in 256 1000 a -1 08; do
    run libbash::utils::exit_checked "${code}"
    assert_failure 1
    assert_output --partial "Supplied invalid exit code ('${code}')"
  done
}

@test "missing arguments are handled with 'set -u'" {
  local function_name
  for function_name in escape ask_question ask_yes_no_question is_in_path dir_is_empty \
    dir_is_not_empty var_is_set_and_not_empty value_is_true web::curl web::wget web::download; do
    run bash -c "set -u ; source libbash 'utils' ; libbash::utils::${function_name} ; echo \"returned \${?}\""
    assert_success
    assert_line 'returned 1'
  done
}

@test "'libbash::utils::var_is_set' works correctly" {
  run libbash::utils::var_is_set
  assert_failure

  unset __DEFINITELY_UNSET__
  run libbash::utils::var_is_set __DEFINITELY_UNSET__
  assert_failure

  export __DEFINITELY_SET__=
  run libbash::utils::var_is_set __DEFINITELY_SET__
  assert_success

  export __DEFINITELY_SET__='somevalue'
  run libbash::utils::var_is_set __DEFINITELY_SET__
  assert_success
}

@test "'libbash::utils::var_is_set_and_not_empty' works correctly" {
  run libbash::utils::var_is_set_and_not_empty
  assert_failure

  unset __DEFINITELY_UNSET__
  run libbash::utils::var_is_set_and_not_empty __DEFINITELY_UNSET__
  assert_failure

  export __DEFINITELY_SET__=
  run libbash::utils::var_is_set_and_not_empty __DEFINITELY_SET__
  assert_failure

  export __DEFINITELY_SET__='somevalue'
  run libbash::utils::var_is_set_and_not_empty __DEFINITELY_SET__
  assert_success
}

@test "'libbash::utils::parameter_is_not_empty' works correctly" {
  run libbash::utils::parameter_is_not_empty
  assert_failure

  run libbash::utils::parameter_is_not_empty ''
  assert_failure

  run libbash::utils::parameter_is_not_empty 'a'
  assert_success
}

@test "'libbash::utils::ask_question' works correctly" {
  local test_string='no one knows'

  run libbash::utils::ask_question
  assert_failure
  assert_output --partial 'Question required'

  run libbash::utils::ask_question 'Is P=NP?'
  assert_failure
  assert_output --partial 'Variable to store result in required'

  libbash::utils::ask_question 'Is P=NP' test_variable <<< "${test_string}"
  [[ ${test_variable} == "${test_string}" ]]

  libbash::utils::ask_question 'Is P=NP' test_variable <<< ""
  [[ -z ${test_variable} ]]

  local question
  libbash::utils::ask_question 'Is P=NP' question <<< "${test_string}"
  assert_equal "${question}" "${test_string}"
}

@test "'libbash::utils::ask_yes_no_question' works correctly" {
  run libbash::utils::ask_yes_no_question
  assert_failure
  assert_output --partial 'Question required'

  # default = no
  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' <<< ''"
  assert_failure

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< ''"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'y'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' n <<< 'y'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' n <<< 'yes'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'Yes'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'Y'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' n <<< 'Y'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'n'"
  assert_failure

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'N'"
  assert_failure

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'no'"
  assert_failure

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' y <<< 'No'"
  assert_failure

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' gibberish <<< 'y'"
  assert_success

  run bash -c "source libbash 'log' 'utils' ; libbash::utils::ask_yes_no_question 'Is P=NP' gibberish <<< 'n'"
  assert_failure
}

@test "executable in PATH checks work correctly" {
  run libbash::utils::is_in_path this-command-does-not-exist
  assert_failure

  run libbash::utils::is_in_path ls
  assert_success

  run libbash::utils::is_not_in_path this-command-does-not-exist
  assert_success

  run libbash::utils::is_not_in_path ls
  assert_failure
}

@test "dir is empty or not works correctly" {
  # shellcheck disable=SC2154 # set by BATS
  local test_dir="${BATS_TEST_TMPDIR}/test_dir"

  run libbash::utils::dir_is_not_empty "${test_dir}"
  assert_failure
  assert_output --partial 'does not exist'

  mkdir "${test_dir}"

  run libbash::utils::dir_is_empty "${test_dir}"
  assert_success

  run libbash::utils::dir_is_not_empty "${test_dir}"
  assert_failure

  touch "${test_dir}/test_file"

  run libbash::utils::dir_is_empty "${test_dir}"
  assert_failure

  run libbash::utils::dir_is_not_empty "${test_dir}"
  assert_success

  rm "${test_dir}/test_file"
  mkdir "${test_dir}/test_dir_2"

  run libbash::utils::dir_is_empty "${test_dir}"
  assert_failure

  run libbash::utils::dir_is_not_empty "${test_dir}"
  assert_success

  rmdir "${test_dir}/test_dir_2"
  touch "${test_dir}/.hidden_file"

  run libbash::utils::dir_is_empty "${test_dir}"
  assert_failure

  run libbash::utils::dir_is_not_empty "${test_dir}"
  assert_success
}

@test "libbash::utils::value_is_true should work" {
  # shellcheck disable=SC2034
  local                       \
    should_be_true_1='TRUE'   \
    should_be_true_2='true'   \
    should_be_true_3='True'   \
    should_be_true_4='TRue'   \
    should_be_true_5='TRUe'   \
    should_be_true_6='tRUE'   \
    should_be_true_7='trUE'   \
    should_be_true_8='truE'   \
    should_be_true_9='trUE'   \
    should_be_true_10='YES'   \
    should_be_true_11='yes'   \
    should_be_true_12='y'     \
    should_be_true_13='YeS'   \
                              \
    should_be_false_1='False' \
    should_be_false_2='false' \
    should_be_false_3='FALSE' \
    should_be_false_4='No'    \
    should_be_false_5='no'    \
    should_be_false_6='ye'

  run libbash::utils::value_is_true should_be_true_1
  assert_success

  run libbash::utils::value_is_true should_be_true_2
  assert_success

  run libbash::utils::value_is_true should_be_true_3
  assert_success

  run libbash::utils::value_is_true should_be_true_4
  assert_success

  run libbash::utils::value_is_true should_be_true_5
  assert_success

  run libbash::utils::value_is_true should_be_true_6
  assert_success

  run libbash::utils::value_is_true should_be_true_7
  assert_success

  run libbash::utils::value_is_true should_be_true_8
  assert_success

  run libbash::utils::value_is_true should_be_true_9
  assert_success

  run libbash::utils::value_is_true should_be_true_10
  assert_success

  run libbash::utils::value_is_true should_be_true_11
  assert_success

  run libbash::utils::value_is_true should_be_true_12
  assert_success

  run libbash::utils::value_is_true should_be_true_13
  assert_success

  run libbash::utils::value_is_true should_be_false_1
  assert_failure

  run libbash::utils::value_is_true should_be_false_2
  assert_failure

  run libbash::utils::value_is_true should_be_false_3
  assert_failure

  run libbash::utils::value_is_true should_be_false_4
  assert_failure

  run libbash::utils::value_is_true should_be_false_5
  assert_failure

  run libbash::utils::value_is_true should_be_false_6
  assert_failure
}

@test "'libbash::utils::web' functions work correctly" {
  # replace 'curl' and 'wget' to not require network access
  mkdir "${BATS_TEST_TMPDIR}/wget" "${BATS_TEST_TMPDIR}/curl"
  # shellcheck disable=SC2016
  printf '#! /bin/bash\necho "${0##*/} ${*}"\n' \
    | tee "${BATS_TEST_TMPDIR}/wget/wget" >"${BATS_TEST_TMPDIR}/curl/curl"
  chmod +x "${BATS_TEST_TMPDIR}/wget/wget" "${BATS_TEST_TMPDIR}/curl/curl"

  PATH="${BATS_TEST_TMPDIR}/wget:${PATH}" run libbash::utils::web::download out https://example.com --flag
  assert_success
  assert_output --regexp '^wget .*--flag --output-document=out https://example.com$'

  PATH="${BATS_TEST_TMPDIR}/wget:${PATH}" run libbash::utils::web::download out http://example.com
  assert_failure
  assert_output --partial "URI must start with 'https://'"

  PATH="${BATS_TEST_TMPDIR}/curl:${PATH}" run libbash::utils::web::curl https://example.com --flag
  assert_success
  assert_output --regexp "^curl --proto =https .*--flag https://example.com$"

  run libbash::utils::web::download out
  assert_failure
  assert_output --partial 'URI required'

  run bash -c 'libbash::utils::web::download'
  assert_failure
  assert_output --partial 'Download output required'
}
