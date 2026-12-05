-module(test_main).
-include_lib("eunit/include/eunit.hrl").

file_requests_test() ->
    Temp = case os:getenv("TEMP") of false -> "/tmp"; Value -> Value end,
    Dir = filename:join(Temp, "npl-erlang-" ++ binary_to_list(binary:encode_hex(crypto:strong_rand_bytes(16)))),
    ok = file:make_dir(Dir),
    Request = fun(Packet) -> iolist_to_binary(main:request(Packet, Dir)) end,
    try
        ?assertEqual(<<0>>, Request(<<2>>)),
        ?assertMatch(<<1, _/binary>>, Request(<<3, "missing.txt">>)),
        ?assertMatch(<<1, _/binary>>, Request(<<1, "../escape.txt", 0, "bad">>)),
        ?assertMatch(<<1, _/binary>>, Request(<<1, "CON.txt", 0>>)),
        ?assertEqual(<<0, "3">>, Request(<<1, "data.bin", 0, 0, 10, 255>>)),
        ?assertEqual(<<0, "0">>, Request(<<1, "empty.txt", 0>>)),
        ?assertEqual(<<0, "data.bin\nempty.txt">>, Request(<<2>>)),
        ?assertEqual(<<0, 0, 10, 255>>, Request(<<3, "data.bin">>)),
        ?assertEqual(<<0>>, Request(<<3, "empty.txt">>)),
        ?assertEqual(<<0, "1">>, Request(<<1, "data.bin", 0, 42>>)),
        ?assertEqual(<<0, 42>>, Request(<<3, "data.bin">>))
    after
        file:del_dir_r(Dir)
    end.
