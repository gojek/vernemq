-module(vmq_enhanced_auth_SUITE).

-define(SESSION_ID, <<"test-session-id">>).

-include_lib("vmq_enhanced_auth/src/vmq_enhanced_auth.hrl").

%% API
-export([
  init_per_suite/1,
  end_per_suite/1,
  init_per_testcase/2,
  end_per_testcase/2,
  all/0
]).

-export([
  auth_on_register_test/1,
  auth_on_register_rid_absent_test/1,
  auth_on_register_rid_different_test/1,
  auth_on_register_unparsable_token_test/1,
  auth_on_register_disabled_test/1,
  auth_on_register_m5_test/1,
  auth_on_register_m5_auth_data_ignored_test/1,
  auth_on_register_m5_rid_absent_test/1,
  auth_on_register_m5_rid_different_test/1,
  auth_on_register_m5_unparsable_token_test/1,
  auth_on_register_m5_disabled_test/1,
  client_id_valid_4_parts_test/1,
  client_id_valid_3_parts_test/1,
  client_id_username_mismatch_test/1,
  client_id_backend_user_read_acl_test/1,
  client_id_backend_user_write_acl_test/1,
  client_id_non_backend_invalid_format_test/1,
  client_id_validation_disabled_test/1,
  client_id_non_binary_client_id_test/1,
  client_id_list_username_mobile_match_test/1,
  client_id_list_username_backend_acl_test/1
]).

all() ->
  [
    auth_on_register_test,
    auth_on_register_rid_absent_test,
    auth_on_register_rid_different_test,
    auth_on_register_unparsable_token_test,
    auth_on_register_disabled_test,
    auth_on_register_m5_test,
    auth_on_register_m5_auth_data_ignored_test,
    auth_on_register_m5_rid_absent_test,
    auth_on_register_m5_rid_different_test,
    auth_on_register_m5_unparsable_token_test,
    auth_on_register_m5_disabled_test,
    client_id_valid_4_parts_test,
    client_id_valid_3_parts_test,
    client_id_username_mismatch_test,
    client_id_backend_user_read_acl_test,
    client_id_backend_user_write_acl_test,
    client_id_non_backend_invalid_format_test,
    client_id_validation_disabled_test,
    client_id_non_binary_client_id_test,
    client_id_list_username_mobile_match_test,
    client_id_list_username_backend_acl_test
  ].

init_per_suite(_Config) ->
  cover:start(),
  vmq_enhanced_auth_metrics:start_link(),
  _Config.

end_per_suite(_Config) ->
  _Config.

init_per_testcase(_Case, Config) ->
  Config.

end_per_testcase(_, Config) ->
  Config.

auth_on_register_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),

  %When username contains no colons
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  ok = vmq_enhanced_auth:auth_on_register({"",""}, {"",""}, <<"username">>, Password, false, <<"f8d91687-6438-425c-8abd-217d4aabcf8a">>),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_rid_absent_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),

  %When rid is not present in claims
  Password = jwerl:sign([{norid, <<"username">>}], hs256, <<"test-key">>),
  {error, ?MISSING_RID} = vmq_enhanced_auth:auth_on_register({"",""}, {"",""}, "username", Password, false, <<"f8d91687-6438-425c-8abd-217d4aabcf8a">>),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_rid_different_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),

  %When rid in claims is different from username
  Password = jwerl:sign([{rid, <<"different_username">>}], hs256, <<"test-key">>),
  {error, ?USERNAME_RID_MISMATCH} = vmq_enhanced_auth:auth_on_register({"",""}, {"",""}, <<"username">>, Password, false, <<"f8d91687-6438-425c-8abd-217d4aabcf8a">>),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_unparsable_token_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),

  %When password is not jwt from username
  {error, ?INVALID_SIGNATURE} = vmq_enhanced_auth:auth_on_register({"",""}, {"",""}, <<"username">>, <<"Password">>, false, <<"f8d91687-6438-425c-8abd-217d4aabcf8a">>),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_disabled_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, false),

  %When username contains no colons
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  next = vmq_enhanced_auth:auth_on_register({"",""}, {"",""}, <<"username">>, Password, false, <<"f8d91687-6438-425c-8abd-217d4aabcf8a">>),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_m5_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

%% p_authentication_data is not a credential channel: the JWT has to be
%% in the CONNECT password, same as on the MQTT 3 path.
auth_on_register_m5_auth_data_ignored_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  Token = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  {error, #{reason_code := bad_username_or_password}} = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, <<>>, true,
    #{p_authentication_data => Token}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_m5_rid_absent_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  Password = jwerl:sign([{norid, <<"username">>}], hs256, <<"test-key">>),
  {error, #{reason_code := not_authorized}} = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_m5_rid_different_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  Password = jwerl:sign([{rid, <<"different_username">>}], hs256, <<"test-key">>),
  {error, #{reason_code := not_authorized}} = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_m5_unparsable_token_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  {error, #{reason_code := bad_username_or_password}} = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, <<"Password">>, true, #{}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

auth_on_register_m5_disabled_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, false),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  next = vmq_enhanced_auth:auth_on_register_m5(
    {"",""}, {"",""}, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_valid_4_parts_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"device-1:mobile:username:app-1">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_valid_3_parts_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"device-1:mobile:username">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_username_mismatch_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"device-1:mobile:other_user:app-1">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  AfterInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  AfterMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  true = (AfterInvalid =:= BeforeInvalid),
  true = (AfterMismatch =:= BeforeMismatch + 2),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_backend_user_read_acl_test(_) ->
  vmq_enhanced_auth:init(),
  vmq_enhanced_auth:load_from_list([
    <<"user backend_reader\n">>,
    <<"topic read a/b/c\n">>
  ]),
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"backend_reader">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"backend-client-1">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"backend_reader">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"backend_reader">>, Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_backend_user_write_acl_test(_) ->
  vmq_enhanced_auth:init(),
  vmq_enhanced_auth:load_from_list([
    <<"user backend_writer\n">>,
    <<"topic write a/b/c\n">>
  ]),
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"backend_writer">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"backend-client-2">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"backend_writer">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"backend_writer">>, Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_non_backend_invalid_format_test(_) ->
  vmq_enhanced_auth:init(),
  vmq_enhanced_auth:load_from_list([
    <<"user other_backend\n">>,
    <<"topic read a/b/c\n">>
  ]),
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"unknown_user">>}], hs256, <<"test-key">>),
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, {"", <<"plain-client-id">>}, <<"unknown_user">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, {"", <<"two:parts">>}, <<"unknown_user">>, Password, true, #{}, ?SESSION_ID
  ),
  AfterInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  AfterMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  true = (AfterInvalid =:= BeforeInvalid + 2),
  true = (AfterMismatch =:= BeforeMismatch),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_validation_disabled_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  ok = application:set_env(vmq_enhanced_auth, enable_client_id_validation, false),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"username">>}], hs256, <<"test-key">>),
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, {"", <<"device-1:mobile:other:app">>}, <<"username">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, {"", <<"plain-client-id">>}, <<"username">>, Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, enable_client_id_validation),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_non_binary_client_id_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"unknown_user">>}], hs256, <<"test-key">>),
  SubscriberId = {"", "plain-backend-client"},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, <<"unknown_user">>, Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, <<"unknown_user">>, Password, true, #{}, ?SESSION_ID
  ),
  AfterInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  AfterMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  true = (AfterInvalid =:= BeforeInvalid + 2),
  true = (AfterMismatch =:= BeforeMismatch),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_list_username_mobile_match_test(_) ->
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"user">>}], hs256, <<"test-key">>),
  SubscriberId = {"", <<"d:o:user:app">>},
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, SubscriberId, "user", Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, SubscriberId, "user", Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

client_id_list_username_backend_acl_test(_) ->
  vmq_enhanced_auth:init(),
  vmq_enhanced_auth:load_from_list([
    <<"user backend_reader\n">>,
    <<"topic read a/b/c\n">>
  ]),
  ok = application:set_env(vmq_enhanced_auth, secret_key, "test-key"),
  ok = application:set_env(vmq_enhanced_auth, enable_jwt_auth, true),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  Password = jwerl:sign([{rid, <<"backend_reader">>}], hs256, <<"test-key">>),
  ok = vmq_enhanced_auth:auth_on_register(
    {"127.0.0.1", 12345}, {"", <<"plain-client-id">>}, "backend_reader", Password, false, ?SESSION_ID
  ),
  ok = vmq_enhanced_auth:auth_on_register_m5(
    {"127.0.0.1", 12345}, {"", <<"plain-client-id">>}, "backend_reader", Password, true, #{}, ?SESSION_ID
  ),
  BeforeInvalid = register_auth_error_metric_value(?INVALID_CLIENT_ID_FORMAT),
  BeforeMismatch = register_auth_error_metric_value(?CLIENT_ID_USERNAME_MISMATCH),
  application:unset_env(vmq_enhanced_auth, secret_key),
  application:unset_env(vmq_enhanced_auth, enable_jwt_auth).

register_auth_error_metric_value(Reason) ->
  Id = {?REGISTER_AUTH_ERROR, Reason},
  case lists:keyfind(Id, 3, vmq_enhanced_auth_metrics:metrics()) of
    {counter, _, Id, ?REGISTER_AUTH_ERROR, _, Val} -> Val
  end.
