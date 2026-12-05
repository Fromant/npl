-module(main).
-export([main/1, request/2]).
-include_lib("kernel/include/file.hrl").

-define(LIMIT, 64 * 1024 * 1024).

main(Args) ->
    try run(Args)
    catch
        error:Reason ->
            io:format(standard_error, "Error: ~p~n", [Reason]),
            halt(1)
    end.

run(["server", Port, Dir]) ->
    ok = filelib:ensure_dir(filename:join(Dir, "placeholder")),
    {ok, Listener} = gen_tcp:listen(port(Port), options() ++ [{reuseaddr, true}]),
    io:format("Listening on port ~s~n", [Port]),
    accept(Listener, Dir);
run(["client", Host, Port, "upload", Source]) ->
    {ok, Data} = file:read_file(Source),
    Name = unicode:characters_to_binary(filename:basename(Source)),
    Size = exchange(Host, Port, <<1, Name/binary, 0, Data/binary>>),
    io:format("Uploaded ~s bytes~n", [Size]);
run(["client", Host, Port, "list"]) ->
    case exchange(Host, Port, <<2>>) of
        <<>> -> io:format("No files~n");
        Names -> io:format("~ts~n", [Names])
    end;
run(["client", Host, Port, "download", Name, Destination]) ->
    Encoded = unicode:characters_to_binary(Name),
    Data = exchange(Host, Port, <<3, Encoded/binary>>),
    ok = file:write_file(Destination, Data),
    io:format("Downloaded ~B bytes~n", [byte_size(Data)]);
run(_) ->
    error("Usage: server PORT DIRECTORY | client HOST PORT upload SOURCE | client HOST PORT list | client HOST PORT download NAME DESTINATION").

port(Text) ->
    Port = list_to_integer(Text),
    true = Port >= 1 andalso Port =< 65535,
    Port.

options() ->
    [binary, {active, false}, {packet, 4}, {packet_size, ?LIMIT},
     {send_timeout, 10000}].

accept(Listener, Dir) ->
    {ok, Socket} = gen_tcp:accept(Listener),
    Worker = spawn(fun() -> receive ready -> serve(Socket, Dir) end end),
    ok = gen_tcp:controlling_process(Socket, Worker),
    Worker ! ready,
    accept(Listener, Dir).

serve(Socket, Dir) ->
    try
        case gen_tcp:recv(Socket, 0, 10000) of
            {ok, Packet} -> gen_tcp:send(Socket, request(Packet, Dir));
            {error, _} -> ok
        end
    after
        gen_tcp:close(Socket)
    end.

exchange(Host, Port, Packet) when byte_size(Packet) =< ?LIMIT ->
    {ok, Socket} = gen_tcp:connect(Host, port(Port), options(), 10000),
    try
        ok = gen_tcp:send(Socket, Packet),
        case gen_tcp:recv(Socket, 0, 10000) of
            {ok, <<0, Data/binary>>} -> Data;
            {ok, <<1, Message/binary>>} -> error(binary_to_list(Message));
            Other -> error(Other)
        end
    after
        gen_tcp:close(Socket)
    end;
exchange(_, _, _) -> error(file_too_large).

request(<<1, Payload/binary>>, Dir) ->
    case binary:split(Payload, <<0>>) of
        [Name, Data] -> with_name(Name, Dir, fun(Path) -> save(Path, Dir, Data) end);
        _ -> failure(bad_request)
    end;
request(<<2>>, Dir) ->
    case file:list_dir(Dir) of
        {ok, Names} ->
            Files = [Encoded || Name <- lists:sort(Names),
                Encoded <- [unicode:characters_to_binary(Name)],
                valid_name(Encoded), regular(filename:join(Dir, Name))],
            success(lists:join(<<"\n">>, Files));
        {error, Reason} -> failure(Reason)
    end;
request(<<3, Name/binary>>, Dir) ->
    with_name(Name, Dir, fun(Path) ->
        case file:read_link_info(Path) of
            {ok, #file_info{size = Size, type = regular}} when Size < ?LIMIT ->
                case file:read_file(Path) of
                    {ok, Data} -> success(Data);
                    {error, Reason} -> failure(Reason)
                end;
            _ -> failure(unavailable_file)
        end
    end);
request(_, _) -> failure(bad_request).

with_name(Name, Dir, Action) ->
    case valid_name(Name) of
        true -> Action(filename:join(Dir, unicode:characters_to_list(Name)));
        false -> failure(invalid_name)
    end.

valid_name(Name) when is_binary(Name), byte_size(Name) =< 255 ->
    case unicode:characters_to_list(Name) of
        Chars when is_list(Chars), Chars =/= [] ->
            lists:last(Chars) =/= $. andalso lists:last(Chars) =/= $\s andalso
            hd(Chars) =/= $. andalso
            lists:all(fun(C) -> C >= 32 andalso not lists:member(C, "/\\:<>|\"?*") end, Chars)
            andalso re:run(Name, <<"^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])([ .]|$)">>,
                           [caseless, {capture, none}]) =:= nomatch;
        _ -> false
    end;
valid_name(_) -> false.

regular(Path) ->
    case file:read_link_info(Path) of
        {ok, #file_info{type = regular}} -> true;
        _ -> false
    end.

save(Path, Dir, Data) ->
    Temp = filename:join(Dir, ".upload-" ++ binary_to_list(binary:encode_hex(crypto:strong_rand_bytes(16)))),
    try
        case file:write_file(Temp, Data, [exclusive]) of
            ok ->
                case file:rename(Temp, Path) of
                    ok -> success(integer_to_binary(byte_size(Data)));
                    {error, Reason} -> failure(Reason)
                end;
            {error, Reason} -> failure(Reason)
        end
    after
        file:delete(Temp)
    end.

success(Data) ->
    case iolist_size(Data) < ?LIMIT of
        true -> [0, Data];
        false -> failure(response_too_large)
    end.

failure(Reason) -> [1, atom_to_binary(Reason)].
