# shellcheck disable=SC2030,SC2031

bats_require_minimum_version '1.10.0'

load 'bats_support/load'
load 'bats_assert/load'

# shellcheck disable=SC2034
BATS_TEST_NAME_PREFIX='30-errors           :: '

function setup_file() {
  export LOG_LEVEL='trace'
}

@test "module is correctly sourced" {
  run bash -c 'source libbash "errors"'
  assert_success

  run bash -c 'source libbash "errors" ; trap ;'
  assert_success
  assert_output --regexp 'libbash::errors::__log_unexpected_error__.*ERR'
}

@test "module is correctly sourced with other modules" {
  run bash -c 'source libbash "errors" "log" "utils"'
  assert_success
}

@test "'libbash::utils::escape_newlines' works" {
  export LOG_LEVEL='error'
  # shellcheck source=../libbash
  source libbash 'errors'
  trap - ERR

  run libbash::errors::__remove_newlines__
  assert_success
  assert_output 'unknown'

  run libbash::errors::__remove_newlines__ $'a\nb\nc'
  assert_success
  assert_output 'a b c'

  run libbash::errors::__remove_newlines__ $'These\nare\nlines'
  assert_success
  assert_output 'These are lines'

  # shellcheck disable=SC2016
  run libbash::errors::__remove_newlines__ $'These\nare\nlines $(and a command)'
  assert_success
  # shellcheck disable=SC2016
  assert_output 'These are lines $(and a command)'
}

@test "'libbash::errors::__apply_shell_expansion__' works" {
  export LOG_LEVEL='error'
  # shellcheck source=../libbash
  source libbash 'errors'
  trap - ERR

  run libbash::errors::__apply_shell_expansion__
  assert_success
  assert_output 'unknown'

  run libbash::errors::__apply_shell_expansion__ 'some String'
  assert_success
  assert_output 'some String'

  # shellcheck disable=SC2016
  run libbash::errors::__apply_shell_expansion__ '$(eval date)'
  assert_success
  # shellcheck disable=SC2016
  assert_output '$(eval date)'

  export __SOME_VAR='This is a message'
  # shellcheck disable=SC2016
  run libbash::errors::__apply_shell_expansion__ 'Message: ${__SOME_VAR}'
  assert_success
  assert_output 'Message: This is a message'

  # shellcheck disable=SC2016
  run libbash::errors::__apply_shell_expansion__ '$(${__SOME_VAR})'
  assert_success
  # shellcheck disable=SC2016
  assert_output '$(This is a message)'

  # shellcheck disable=SC2016
  run libbash::errors::__apply_shell_expansion__ '${__SOME_VAR}; $(eval date)'
  assert_success
  # shellcheck disable=SC2016
  assert_output 'This is a message; $(eval date)'

  # shellcheck disable=SC2034
  local delimiter='a' string='b' message='c'
  # shellcheck disable=SC2016
  run libbash::errors::__apply_shell_expansion__ '${delimiter} ${string} ${message}'
  assert_success
  assert_output 'a b c'

  # commands must not be executed again, parameters must not be expanded
  # shellcheck disable=SC2016
  for string in '`echo x`' '\`echo x\`' '\$(echo x)' '${ echo x;}' '${|echo x;}' \
    '"$1" "${1}" "${2:-}" "$@" "${*}" "$#" "$?" "${!1}"'; do
    run libbash::errors::__apply_shell_expansion__ "${string}"
    assert_success
    assert_output "${string}"
  done
}

@test "provoking a fault triggers an error" {
  run bash -c "( LOG_LEVEL=error ; source libbash 'errors' ; false ; )"
  assert_failure
  assert_line '    script:     prompt or outside of function'
  assert_line '      plain:    false'
  assert_line '    exit code:  1'
}

@test "log output on error is correct" {
  run bash -c '( LOG_LEVEL=error ; source libbash "errors" "log" "utils" ; false ; )'
  assert_failure
  assert_output --partial 'unexpected error occurred:'
  assert_line '    script:     prompt or outside of function'
  assert_line '    function:   prompt or outside of function'
  assert_line '    command:'
  assert_line '      plain:    false'
  assert_line '      expanded: false'
  assert_line '    line:       1'
  assert_line '    exit code:  1'

  run -127 bash -c '( LOG_LEVEL=error ; source libbash "errors" "log" "utils" ; function __x() { __noTAcommand ; } ; __x ; )'
  assert_failure
  assert_output --partial 'unexpected error occurred:'
  assert_line '    script:     prompt or outside of function'
  assert_line '    function:   __x'
  assert_line '    command:'
  assert_line '      plain:    __noTAcommand'
  assert_line '      expanded: __noTAcommand'
  assert_line '    line:       1'
  assert_line '    exit code:  127'

  run bash -c 'source libbash "errors" ; function __x() { false ; return 0 ; } ; __x'
  assert_success
  assert_equal "$(grep -c 'call stack' <<< "${output}")" 1
}
