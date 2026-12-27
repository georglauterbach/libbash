# shellcheck disable=SC2030,SC2031

# cSpell: ignore FJHAE

bats_require_minimum_version '1.10.0'

load 'bats_support/load'
load 'bats_assert/load'

# shellcheck disable=SC2034
BATS_TEST_NAME_PREFIX='20-log              :: '

function setup_file() {
  export LOG_LEVEL='trace'
  export TEST_STRING='jfk FJHAE aea728 djKJ  k/('
}

# shellcheck source=../libbash
function setup() { source libbash log ; }

@test "module is sourced and 'log' is a function" {
  run bash -c 'source libbash "log"'
  assert_success

  # shellcheck source=../libbash
  source libbash log
  [[ $(type -t libbash::log::log) == 'function' ]]
  assert_success
}

@test "module is correctly sourced with other modules" {
  run bash -c 'source libbash "log" "errors" "utils"'
  assert_success
}

@test "log messages from child shells have a timestamp" {
  run bash -c "libbash::log::log 'info' 'message'"
  assert_success
  assert_output --regexp '^[0-9]{4}-[0-9]{2}-[0-9]{2}T.*message$'
}

@test "checking log output for trace messages" {
  run libbash::log::log 'trace' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'TRACE.*'
}

@test "checking log output for debug messages" {
  run libbash::log::log 'debug' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'DEBUG.*'
}

@test "checking log output for info messages" {
  run libbash::log::log 'info' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'INFO.*'
}

@test "checking log output for warning messages" {
  run libbash::log::log 'warn' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'WARN.*'
}

@test "checking log output for error messages" {
  run libbash::log::log 'error' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'ERROR.*'
}

@test "checking trace messages on log level 'trace'" {
  export LOG_LEVEL='trace'
  run libbash::log::log 'trace' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'TRACE.*'
}

@test "checking debug messages on log level 'debug'" {
  export LOG_LEVEL='debug'
  run libbash::log::log 'debug' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'DEBUG.*'
}

@test "checking info messages on log level 'info'" {
  export LOG_LEVEL='info'
  run libbash::log::log 'info' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'INFO.*'
}

@test "checking warning messages on log level 'warn'" {
  export LOG_LEVEL='warn'
  run libbash::log::log 'warn' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'WARN.*'
}

@test "checking error messages on log level 'error'" {
  export LOG_LEVEL='error'
  run libbash::log::log 'error' "${TEST_STRING}"
  assert_success
  assert_line --partial "${TEST_STRING}"
  assert_line --regexp 'ERROR.*'
}

@test "checking trace messages on log level 'debug'" {
  export LOG_LEVEL='debug'
  run libbash::log::log 'trace' "${TEST_STRING}"
  assert_success
  refute_output --partial "${TEST_STRING}"
  refute_output --regexp 'TRACE.*'
}

@test "checking debug messages on log level 'info'" {
  export LOG_LEVEL='info'
  run libbash::log::log 'debug' "${TEST_STRING}"
  assert_success
  refute_output --partial "${TEST_STRING}"
  refute_output --regexp 'DEBUG.*'
}

@test "checking info messages on log level 'warn'" {
  export LOG_LEVEL='warn'
  run libbash::log::log 'info' "${TEST_STRING}"
  assert_success
  refute_output --partial "${TEST_STRING}"
  refute_output --regexp 'INFO.*'
}

@test "checking warning messages on log level 'error'" {
  export LOG_LEVEL='error'
  run libbash::log::log 'warn' "${TEST_STRING}"
  assert_success
  refute_output --partial "${TEST_STRING}"
  refute_output --regexp 'WARN.*'
}

@test "checking wrong 'LOG_LEVEL' prints a warning and resets the log level" {
  export LOG_LEVEL='invalid'
  run libbash::log::log 'warn' "${TEST_STRING}"
  assert_success
  assert_line --partial "Log level 'invalid' unknown - resetting to log level 'debug'"
}

@test "checking wrong supplied log level arguments prints a warning" {
  export LOG_LEVEL='warn'
  run libbash::log::log 'invalid' "${TEST_STRING}"
  assert_success
  assert_line --partial "'log' called with unknown log level (use 'error', 'warn', 'info', 'debug', or 'trace')"
}
