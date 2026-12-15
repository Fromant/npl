(require '[clojure.string :as str])

(defn unescape-json [s]
  (str/replace (subs s 1 (dec (count s))) #"\\(u[0-9a-fA-F]{4}|.)"
    (fn [[_ code]]
      (if (= \u (first code))
        (str (char (Integer/parseInt (subs code 1) 16)))
        (get {"n" "\n" "t" "\t" "r" "\r" "b" "\b" "f" "\f"} code code)))))

(defn parse-line [line]
  (let [pos (atom 0)]
    (letfn [(fail [] (throw (ex-info "Некорректный JSON" {:position @pos})))
            (take-token [pattern]
              (let [m (re-matcher pattern line)]
                (.region m @pos (count line))
                (when (.lookingAt m)
                  (reset! pos (.end m))
                  (.group m))))
            (space [] (take-token #"[ \t\r\n]*"))
            (string-token []
              (take-token #"\"(?:[^\"\\\x00-\x1f]|\\(?:[\"\\/bfnrt]|u[0-9a-fA-F]{4}))*\""))
            (items [end-token read-item]
              (space)
              (if (take-token end-token) []
                (loop [result []]
                  (space)
                  (let [next-result (conj result (read-item))]
                    (space)
                    (cond (take-token end-token) next-result
                          (take-token #",") (recur next-result)
                          :else (fail))))))
            (pair []
              (let [key (unescape-json (or (string-token) (fail)))]
                (space)
                (or (take-token #":") (fail))
                (space)
                [key (value)]))
            (value []
              (let [start @pos]
                (if-let [s (string-token)]
                  (unescape-json s)
                  (do
                    (cond (take-token #"\{") (items #"\}" pair)
                          (take-token #"\[") (items #"\]" value)
                          :else (or (take-token #"true|false|null|-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?")
                                    (fail)))
                    (subs line start @pos)))))]
      (space)
      (or (take-token #"\{") (fail))
      (let [pairs (items #"\}" pair)]
        (space)
        (when (< @pos (count line)) (fail))
        pairs))))

(defn csv-row [fields]
  (str/join "," (map #(if (re-find #"[,\"\r\n]" %)
                        (str "\"" (str/replace % "\"" "\"\"") "\"") %) fields)))

(defn convert [lines]
  (let [rows (mapv parse-line lines)
        fields (distinct (map first (apply concat rows)))]
    (when (seq rows)
      (cons (csv-row fields)
            (for [row rows :let [data (into {} row)]]
              (csv-row (map #(get data % "") fields)))))))

(when (= 2 (count *command-line-args*))
  (let [[input output] *command-line-args*
        lines (str/split-lines (slurp input :encoding "UTF-8"))]
    (spit output (str/join "\r\n" (convert (remove str/blank? lines))) :encoding "UTF-8")))
