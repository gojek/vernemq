-module(vmq_events_sidecar_format).
-include("../include/vmq_events_sidecar.hrl").
-include_lib("vernemq_dev/include/vernemq_dev.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_register_failed_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_register_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_publish_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_subscribe_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_unsubscribe_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_deliver_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_delivery_complete_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_offline_message_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_client_offline_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_client_gone_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_client_wakeup_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_session_expired_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/on_message_drop_pb.hrl").
-include_lib("vmq_events_sidecar/priv/vmq_proto/include/any_pb.hrl").
-include_lib("vmq_commons/include/vmq_types.hrl").

%% API
-export([encode/1]).

-ifdef(TEST).
-export([map_registration_failure_reason/1]).
-endif.

-spec encode(event()) -> #'Any'{} | <<>>.
encode(
    {on_register, Timestamp, {MP, ClientId, PPeer, Port, UserName, Props, SessionId}}
) ->
    encode_envelope(
        "OnRegister",
        on_register_pb:encode_msg(#'eventssidecar.v1.OnRegister'{
            peer_addr = PPeer,
            peer_port = Port,
            username = UserName,
            mountpoint = MP,
            client_id = ClientId,
            timestamp = convert_timestamp(Timestamp),
            user_properties = user_properties(Props),
            session_id = SessionId
        })
    );
encode(
    {on_publish, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{
                name = Name, pattern = Pattern
            },
            SessionId}}
) ->
    encode_envelope(
        "OnPublish",
        on_publish_pb:encode_msg(#'eventssidecar.v1.OnPublish'{
            username = UserName,
            client_id = ClientId,
            mountpoint = MP,
            qos = QoS,
            topic = Topic,
            payload = Payload,
            retain = IsRetain,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{
                name = Name, pattern = Pattern
            },
            session_id = SessionId
        })
    );
encode(
    {on_subscribe, Timestamp, {MP, ClientId, UserName, Topics, SessionId}}
) ->
    encode_envelope(
        "OnSubscribe",
        on_subscribe_pb:encode_msg(#'eventssidecar.v1.OnSubscribe'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topics = [
                #'eventssidecar.v1.TopicInfo'{
                    topic = T,
                    qos = QoS,
                    matched_acl = #'eventssidecar.v1.MatchedACL'{name = Name, pattern = Pattern}
                }
             || [T, QoS, #matched_acl{name = Name, pattern = Pattern}] <- Topics
            ],
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId
        })
    );
encode({on_unsubscribe, Timestamp, {MP, ClientId, UserName, Topics, SessionId}}) ->
    encode_envelope(
        "OnUnsubscribe",
        on_unsubscribe_pb:encode_msg(#'eventssidecar.v1.OnUnsubscribe'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topics = Topics,
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId
        })
    );
encode(
    {on_deliver, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{name = Name, pattern = Pattern}, Persisted, SessionId}}
) ->
    encode_envelope(
        "OnDeliver",
        on_deliver_pb:encode_msg(#'eventssidecar.v1.OnDeliver'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topic = Topic,
            qos = QoS,
            is_retain = IsRetain,
            payload = Payload,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{
                name = Name, pattern = Pattern
            },
            persisted = Persisted,
            session_id = SessionId
        })
    );
encode(
    {on_delivery_complete, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{name = Name, pattern = Pattern}, Persisted, SessionId}}
) ->
    encode_envelope(
        "OnDeliveryComplete",
        on_delivery_complete_pb:encode_msg(#'eventssidecar.v1.OnDeliveryComplete'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topic = Topic,
            qos = QoS,
            is_retain = IsRetain,
            payload = Payload,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{
                name = Name, pattern = Pattern
            },
            persisted = Persisted,
            session_id = SessionId
        })
    );
encode({on_offline_message, Timestamp, {MP, ClientId, QoS, Topic, Payload, IsRetain, SessionId}}) ->
    encode_envelope(
        "OnOfflineMessage",
        on_offline_message_pb:encode_msg(#'eventssidecar.v1.OnOfflineMessage'{
            client_id = ClientId,
            mountpoint = MP,
            qos = QoS,
            topic = Topic,
            payload = Payload,
            retain = IsRetain,
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId
        })
    );
encode(
    {on_message_drop, Timestamp,
        {MP, ClientId, QoS, Topic, Payload, Reason,
            #matched_acl{
                name = Name, pattern = Pattern
            },
            SessionId}}
) ->
    encode_envelope(
        "OnMessageDrop",
        on_message_drop_pb:encode_msg(#'eventssidecar.v1.OnMessageDrop'{
            client_id = ClientId,
            mountpoint = MP,
            qos = QoS,
            topic = Topic,
            payload = Payload,
            timestamp = convert_timestamp(Timestamp),
            reason = atom_to_list(Reason),
            matched_acl = #'eventssidecar.v1.MatchedACL'{
                name = Name, pattern = Pattern
            },
            session_id = SessionId
        })
    );
encode({on_client_wakeup, Timestamp, {MP, ClientId, SessionId}}) ->
    encode_envelope(
        "OnClientWakeUp",
        on_client_wakeup_pb:encode_msg(#'eventssidecar.v1.OnClientWakeUp'{
            client_id = ClientId,
            mountpoint = MP,
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId
        })
    );
encode({on_client_offline, Timestamp, {MP, ClientId, Reason, UserName, SessionId}}) ->
    encode_envelope(
        "OnClientOffline",
        on_client_offline_pb:encode_msg(#'eventssidecar.v1.OnClientOffline'{
            client_id = ClientId,
            mountpoint = MP,
            timestamp = convert_timestamp(Timestamp),
            reason = Reason,
            username = UserName,
            session_id = SessionId
        })
    );
encode({on_client_gone, Timestamp, {MP, ClientId, Reason, UserName, SessionId}}) ->
    encode_envelope(
        "OnClientGone",
        on_client_gone_pb:encode_msg(#'eventssidecar.v1.OnClientGone'{
            client_id = ClientId,
            mountpoint = MP,
            timestamp = convert_timestamp(Timestamp),
            reason = Reason,
            username = UserName,
            session_id = SessionId
        })
    );
encode({on_session_expired, Timestamp, {MP, ClientId, SessionId}}) ->
    encode_envelope(
        "OnSessionExpired",
        on_session_expired_pb:encode_msg(#'eventssidecar.v1.OnSessionExpired'{
            client_id = ClientId,
            mountpoint = MP,
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId
        })
    );
encode(
    {on_register_failed, Timestamp, {MP, ClientId, PPeer, Port, UserName, CleanSession, Reason}}
) ->
    encode_envelope(
        "OnRegisterFailed",
        on_register_failed_pb:encode_msg(#'eventssidecar.v1.OnRegisterFailed'{
            peer_addr = PPeer,
            peer_port = Port,
            username = UserName,
            mountpoint = MP,
            client_id = ClientId,
            timestamp = convert_timestamp(Timestamp),
            clean_session = CleanSession,
            reason = map_registration_failure_reason(Reason)
        })
    );
encode({on_register_m5, Timestamp, Event}) ->
    encode({on_register, Timestamp, Event});
encode(
    {on_publish_m5, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{name = Name, pattern = Pattern}, SessionId, Props}}
) ->
    encode_envelope(
        "OnPublish",
        on_publish_pb:encode_msg(#'eventssidecar.v1.OnPublish'{
            username = UserName,
            client_id = ClientId,
            mountpoint = MP,
            qos = QoS,
            topic = Topic,
            payload = Payload,
            retain = IsRetain,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{name = Name, pattern = Pattern},
            session_id = SessionId,
            user_properties = user_properties(Props)
        })
    );
encode(
    {on_subscribe_m5, Timestamp, {MP, ClientId, UserName, Topics, SessionId, Props}}
) ->
    encode_envelope(
        "OnSubscribe",
        on_subscribe_pb:encode_msg(#'eventssidecar.v1.OnSubscribe'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topics = [
                #'eventssidecar.v1.TopicInfo'{
                    topic = T,
                    qos = QoS,
                    matched_acl = #'eventssidecar.v1.MatchedACL'{name = Name, pattern = Pattern}
                }
             || [T, QoS, #matched_acl{name = Name, pattern = Pattern}] <- Topics
            ],
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId,
            user_properties = user_properties(Props)
        })
    );
encode({on_unsubscribe_m5, Timestamp, {MP, ClientId, UserName, Topics, SessionId, Props}}) ->
    encode_envelope(
        "OnUnsubscribe",
        on_unsubscribe_pb:encode_msg(#'eventssidecar.v1.OnUnsubscribe'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topics = Topics,
            timestamp = convert_timestamp(Timestamp),
            session_id = SessionId,
            user_properties = user_properties(Props)
        })
    );
encode(
    {on_deliver_m5, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{name = Name, pattern = Pattern}, Persisted, SessionId, Props}}
) ->
    encode_envelope(
        "OnDeliver",
        on_deliver_pb:encode_msg(#'eventssidecar.v1.OnDeliver'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topic = Topic,
            qos = QoS,
            is_retain = IsRetain,
            payload = Payload,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{name = Name, pattern = Pattern},
            persisted = Persisted,
            session_id = SessionId,
            user_properties = user_properties(Props)
        })
    );
encode(
    {on_delivery_complete_m5, Timestamp,
        {MP, ClientId, UserName, QoS, Topic, Payload, IsRetain,
            #matched_acl{name = Name, pattern = Pattern}, Persisted, SessionId, Props}}
) ->
    encode_envelope(
        "OnDeliveryComplete",
        on_delivery_complete_pb:encode_msg(#'eventssidecar.v1.OnDeliveryComplete'{
            client_id = ClientId,
            mountpoint = MP,
            username = UserName,
            topic = Topic,
            qos = QoS,
            is_retain = IsRetain,
            payload = Payload,
            timestamp = convert_timestamp(Timestamp),
            matched_acl = #'eventssidecar.v1.MatchedACL'{name = Name, pattern = Pattern},
            persisted = Persisted,
            session_id = SessionId,
            user_properties = user_properties(Props)
        })
    );
encode(_) ->
    <<>>.

-spec encode_envelope(string(), iodata()) -> #'Any'{}.
encode_envelope(Name, Value) ->
    #'Any'{
        type_url = list_to_binary("type.googleapis.com/eventssidecar.v1." ++ Name),
        value = iolist_to_binary(Value)
    }.

convert_timestamp(Now) ->
    #'google.protobuf.Timestamp'{seconds = Now div 1000000000, nanos = Now rem 1000000000}.

%% @doc Map internal registration failure reasons to protobuf enum values.
%%
%% The reasons reaching the on_register_failed hook come from three
%% places: the authentication hooks, the last will authorization and
%% the subscriber registration itself. MQTT 3.1.1 sessions report the
%% internal reason an auth hook returned (e.g. invalid_signature),
%% while MQTT 5 sessions report the MQTT 5 reason code name that hook
%% mapped the reason to (e.g. bad_username_or_password), so both
%% flavours are mapped here. Anything not listed stays unspecified.
-spec map_registration_failure_reason(any()) -> atom().
%% authentication
map_registration_failure_reason(no_matching_hook_found) ->
    'REASON_NO_MATCHING_HOOK_FOUND';
%% vmq_diversity has no callback registered for the hook
map_registration_failure_reason(no_matching_callback_found) ->
    'REASON_NO_MATCHING_HOOK_FOUND';
map_registration_failure_reason(invalid_credentials) ->
    'REASON_INVALID_CREDENTIALS';
%% MQTT 5 reason code name for invalid credentials
map_registration_failure_reason(bad_username_or_password) ->
    'REASON_INVALID_CREDENTIALS';
map_registration_failure_reason(not_authorized) ->
    'REASON_NOT_AUTHORIZED';
map_registration_failure_reason(invalid_signature) ->
    'REASON_INVALID_SIGNATURE';
map_registration_failure_reason(username_rid_mismatch) ->
    'REASON_USERNAME_RID_MISMATCH';
map_registration_failure_reason(missing_rid) ->
    'REASON_MISSING_RID';
map_registration_failure_reason(invalid_client_id_format) ->
    'REASON_INVALID_CLIENT_ID_FORMAT';
map_registration_failure_reason(client_id_username_mismatch) ->
    'REASON_CLIENT_ID_USERNAME_MISMATCH';
%% last will authorization
map_registration_failure_reason(not_allowed) ->
    'REASON_WILL_NOT_AUTHORIZED';
map_registration_failure_reason(rate_limit_exceeded) ->
    'REASON_RATE_LIMIT_EXCEEDED';
%% MQTT 5 reason code name for a rate limited last will
map_registration_failure_reason(quota_exceeded) ->
    'REASON_RATE_LIMIT_EXCEEDED';
%% subscriber registration
map_registration_failure_reason(<<"ERR stale_request">>) ->
    'REASON_STALE_REQUEST';
map_registration_failure_reason(register_subscriber_retry_exhausted) ->
    'REASON_REGISTRATION_RETRY_EXHAUSTED';
%% retries exhausted while the previous queue was still draining
map_registration_failure_reason({register_subscriber_retry_exhausted, _}) ->
    'REASON_REGISTRATION_RETRY_EXHAUSTED';
map_registration_failure_reason(not_ready) ->
    'REASON_REGISTRATION_SYNC_FAILED';
map_registration_failure_reason(action_timeout) ->
    'REASON_REGISTRATION_SYNC_FAILED';
map_registration_failure_reason(action_shutdown) ->
    'REASON_REGISTRATION_SYNC_FAILED';
map_registration_failure_reason(action_not_alive) ->
    'REASON_REGISTRATION_SYNC_FAILED';
map_registration_failure_reason(no_connection) ->
    'REASON_STATE_STORE_ERROR';
map_registration_failure_reason(unwanted_redis_response) ->
    'REASON_STATE_STORE_ERROR';
map_registration_failure_reason(_) ->
    'REASON_UNSPECIFIED'.

user_properties(#{?P_USER_PROPERTY := Properties}) -> Properties;
user_properties(_) -> [].
