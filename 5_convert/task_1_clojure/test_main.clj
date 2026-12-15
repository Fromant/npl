(load-file "main.clj")
(assert (= ["id,name,x" "1,\"Анна, А.\"," ",\"a\"\"b\",true"]
           (convert ["{\"id\":1,\"name\":\"Анна, А.\"}"
                     "{\"x\":true,\"name\":\"a\\\"b\"}"])))
(assert (= [["a" "A\n"] ["b" "[null,{},-1.5e2]"]]
           (parse-line "{\"a\":\"\\u0041\\n\", \"b\":[null,{},-1.5e2]}")))
(doseq [s ["[]" "{\"x\":01}" "{\"x\":1,}" "{}x"]]
  (assert (try (parse-line s) false (catch clojure.lang.ExceptionInfo _ true))))
(println "OK")
