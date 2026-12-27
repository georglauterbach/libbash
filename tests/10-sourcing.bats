# shellcheck disable=SC2030,SC2031

bats_require_minimum_version '1.10.0'

load 'bats_support/load'
load 'bats_assert/load'

# shellcheck disable=SC2034
BATS_TEST_NAME_PREFIX='10-sourcing         :: '

function setup_file() {
  export LOG_LEVEL='info'
}

@test "sourcing succeeds from repository root" {
  run bash -c 'source libbash'
  assert_success
}

@test "sourcing succeeds from 'tests/' directory" {
  (
    cd "tests/"
    run bash -c 'source ../libbash'
    assert_success
  )
}

@test "sourcing succeeds from '.github/' directory" {
  (
    cd ".github/" || exit 1
    run bash -c ' source ../libbash'
    assert_success
  )
}

@test "sourcing without parameters works" {
  # shellcheck source=../libbash
  source libbash
  run test -v LIBBASH__IS_LOADED
  assert_success
  run bash -c '[[ ${LIBBASH__IS_LOADED} == "true" ]]'
  assert_success
  run bash -c '[[ ${LIBBASH__EXIT_IN_INTERACTIVE_MODE} == "false" ]]'
  assert_success
  assert_equal "${#LIBBASH__LOADED_MODULES[@]}" 0
}

@test "sourcing a module more than once results in an error" {
  run source libbash 'log' 'log'
  assert_failure 2
}

@test "sourcing an unknown module results in an error" {
  run source libbash 'somethingOdd'
  assert_failure 3
}

@test "sourcing a module twice results in an error" {
  run source libbash 'log' 'log'
  assert_failure
}

@test "a failed load does not leave the 'ERR' trap behind" {
  run bash -c "source libbash 'errors' 'somethingOdd' ; trap -p ERR"
  assert_success
  refute_output --partial 'trap --'
}

@test "internal helper functions work correctly" {
  # shellcheck source=../libbash
  source libbash

  run libbash::debug::show_call_stack
  assert_success

  function test_show_call_stack_1 {
    libbash::debug::show_call_stack
  }

  function test_show_call_stack_2 {
    test_show_call_stack_1
  }

  run test_show_call_stack_2
  assert_success
  assert_output --partial 'call stack (most recent call first):'
  assert_output --partial 'test_show_call_stack'

  function_name='untouched'
  libbash::debug::show_call_stack 2>/dev/null
  assert_equal "${function_name}" 'untouched'

  run libbash::debug::show_error 'message'
  assert_success
  assert_line --regexp 'ERROR.*message'

  run -127 libbash::__main__
  assert_failure

  run -127 libbash::__finish_loading__
  assert_failure

  # shellcheck source=../libbash
  source libbash 'log' 'utils'
  LOG_LEVEL='trace'
  run libbash::debug::print_libbash_debug_information
  assert_success
  assert_output --partial 'loaded modules: log utils'
  assert_output --partial 'exit in interactive mode: false'
}
