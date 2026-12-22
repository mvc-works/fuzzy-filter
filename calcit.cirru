
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |fuzzy-filter
  :entries $ {} $ :default
    {} (:init-fn 'fuzzy-filter.main/main!) (:mode :js) (:reload-fn 'fuzzy-filter.main/reload!) (:target :browser)
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'fuzzy-filter.schema/Op
  :files $ {}
    'fuzzy-filter.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ :states store
                content $ :content store
                query $ :query store
              div
                {} $ :style $ .merge ui/global ui/column
                  {} $ :padding |16
                div ({})
                  div ({})
                    input $ {} (:style ui/input) (:value content) (:placeholder |text)
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn fuzzy-filter.schema/Op $ -> Unit
                          -> Unit
                        d! $ fuzzy-filter.schema/Op :content $ decode-map-as (:value e) 'String
                        , &unit
                  space-y 8
                  div ({})
                    input $ {} (:style ui/input) (:value query) (:placeholder |query)
                      :on-input $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn fuzzy-filter.schema/Op $ -> Unit
                          -> Unit
                        d! $ fuzzy-filter.schema/Op :query $ decode-map-as (:value e) 'String
                        , &unit
                let
                    result $ parse-by-letter content query
                    word-result $ parse-by-word content query
                  div ({})
                    pre
                      {} $ :style $ {} (:font-family ui/font-code)
                      code ({})
                        <> $ trim $ format-cirru-edn result
                    pre
                      {} $ :style $ {} (:font-family ui/font-code)
                      code ({})
                        <> $ trim $ format-cirru-edn word-result
                    if
                      decode-map-as
                        .unwrap $ get result :matches?
                        , 'Bool
                      Some $ div ({})
                        comp-visual
                          decode-map-as
                            .unwrap $ get result :chunks
                            List $ Tuple Tag String
                          {} $ :color $ hsl 0 0 70
                      , None
                    if
                      decode-map-as
                        .unwrap $ get word-result :matches?
                        , 'Bool
                      Some $ div ({})
                        comp-visual
                          decode-map-as
                            .unwrap $ get word-result :chunks
                            List $ Tuple Tag String
                          {} $ :color $ hsl 0 0 70
                      , None
                if dev?
                  Some $ comp-typed-reel (>> states :reel) reel ({}) on-control!
                  , None
          :schema $ quote $ Fn (reel.typed/State fuzzy-filter.schema/Op fuzzy-filter.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :state
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.comp.container $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp >> <> div button textarea span input pre code
          respo.comp.space :refer $ space-y
          reel.comp.reel :refer $ comp-typed-reel
          fuzzy-filter.config :refer $ dev?
          fuzzy-filter.core :refer $ parse-by-letter parse-by-word
          fuzzy-filter.comp.visual :refer $ comp-visual
    'fuzzy-filter.comp.visual $ %{} 'FileEntry
      :defs $ {} $ 'comp-visual
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-visual (pieces style-rest)
            keyed->
              {} $ :style $ {} (:display :inline-block)
              -> pieces $ map-indexed $ fn (idx chunk)
                fn-type $ Fn Number (Tuple Tag String) (-> respo.schema/ChildPair)
                let[] (kind text) chunk $ keyed-element idx $ span
                  {} (:inner-text text)
                    :style $ if (= :hit kind)
                      {} $ :font-weight :bold
                      , style-rest
          :schema $ quote $ Fn
            List $ Tuple Tag String
            Map Tag respo.schema/CssValue
            -> respo.schema/Component
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.comp.visual $ :require
          respo.core :refer $ defcomp keyed-> keyed-element span
    'fuzzy-filter.config $ %{} 'FileEntry
      :defs $ {}
        'bundle-builds $ %{} 'CodeEntry
          :code $ quote $ def bundle-builds (#{} |release |local-bundle)
          :schema $ quote $ Set String
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:storage |fuzzy-filter) (:dev-ui |http://localhost:8100/main.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main.css) (:cdn-url |http://cdn.tiye.me/fuzzy-filter/) (:cdn-folder |tiye.me:cdn/fuzzy-filter) (:title "|Fuzzy Filter") (:icon |http://cdn.tiye.me/logo/mvc-works.png) (:upload-folder |tiye.me:repo/mvc-works/fuzzy-filter/)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.config
    'fuzzy-filter.core $ %{} 'FileEntry
      :defs $ {}
        'chunk $ %{} 'CodeEntry
          :code $ quote $ defn chunk (kind text)
            decode-map-as ([] kind text) (Tuple Tag String)
          :schema $ quote $ Fn Tag String
            -> $ Tuple Tag String
        'conflate-chunks $ %{} 'CodeEntry
          :code $ quote $ defn conflate-chunks (xs)
            conflate-chunks-iter ([]) None xs
          :schema $ quote $ Fn
            List $ Tuple Tag String
            -> $ List $ Tuple Tag String
        'conflate-chunks-iter $ %{} 'CodeEntry
          :code $ quote $ defn conflate-chunks-iter (acc buffer xs)
            match (first xs)
              (:none)
                match buffer
                  (:none) acc
                  (:some previous) (conj acc previous)
              (:some current)
                match buffer
                  (:none)
                    recur acc (Some current) (rest xs)
                  (:some previous)
                    let[] (kind text) current $ let[] (prior-kind prior-text) previous $ if (= kind prior-kind)
                      recur acc
                        Some $ chunk kind $ str prior-text text
                        rest xs
                      recur (conj acc previous) (Some current) (rest xs)
          :schema $ quote $ Fn
            List $ Tuple Tag String
            Option $ Tuple Tag String
            List $ Tuple Tag String
            -> $ List $ Tuple Tag String
        'match-result $ %{} 'CodeEntry
          :code $ quote $ defn match-result (text pieces)
            decode-map-as
              {}
                :matches? $ not $ any? pieces
                  fn (piece)
                    fn-type $ Fn (Tuple Tag String) (-> Bool)
                    let[] (kind _) piece $ = kind :missed
                :chunks pieces
                :text text
              Map Tag fuzzy-filter.schema/MatchValue
          :schema $ quote $ Fn String
            List $ Tuple Tag String
            -> $ Map Tag fuzzy-filter.schema/MatchValue
        'parse-by-letter $ %{} 'CodeEntry
          :code $ quote $ defn parse-by-letter (text query)
            let
                results $ conflate-chunks $ parse-by-letter-iter ([])
                  split (assert-type text String) |
                  split (assert-type query String) |
              match-result text results
          :schema $ quote $ Fn String String
            -> $ Map Tag fuzzy-filter.schema/MatchValue
          :tests $ []
            %{} 'TestEntry (:name |matched-subsequence)
              :code $ quote $ assert= true
                match
                  calcit.core/get (parse-by-letter |abc |ac) :matches?
                  (:some value) value
                  (:none) false
              :tags $ #{} :unit
            %{} 'TestEntry (:name |unmatched-query-suffix)
              :code $ quote $ assert= false
                match
                  calcit.core/get (parse-by-letter |abc |abcd) :matches?
                  (:some value) value
                  (:none) true
              :tags $ #{} :unit
        'parse-by-letter-iter $ %{} 'CodeEntry
          :code $ quote $ defn parse-by-letter-iter (acc xs ys)
            if (empty? xs)
              if (empty? ys) acc $ conj acc $ chunk :missed (join-string ys |)
              if (empty? ys)
                conj acc $ chunk :rest $ join-string xs |
                if
                  =
                    .unwrap $ first xs
                    .unwrap $ first ys
                  recur
                    conj acc $ chunk :hit $ .unwrap-or (first xs) |
                    rest xs
                    rest ys
                  if
                    = "| " $ .unwrap-or (first ys) |
                    recur
                      conj acc $ chunk :space $ .unwrap-or (first xs) |
                      rest xs
                      rest ys
                    recur
                      conj acc $ chunk :rest $ .unwrap-or (first xs) |
                      rest xs
                      , ys
          :schema $ quote $ Fn
            List $ Tuple Tag String
            List String
            List String
            -> $ List $ Tuple Tag String
        'parse-by-word $ %{} 'CodeEntry
          :code $ quote $ defn parse-by-word (text query)
            let
                result $ parse-by-word-iter ([]) text $ filter (split query "| ")
                  fn (x)
                    fn-type $ Fn String $ -> Bool
                    not $ blank? x
              match-result text result
          :schema $ quote $ Fn String String
            -> $ Map Tag fuzzy-filter.schema/MatchValue
          :tests $ [] $ %{} 'TestEntry (:name |emoji-before-word)
            :code $ quote $ assert=
              {} (:matches? true) (:text "|😀ab😀")
                :chunks $ [] ([] :rest "|😀a") ([] :hit |b) ([] :rest "|😀")
              parse-by-word "|😀ab😀" |b
            :tags $ #{} :unit
        'parse-by-word-iter $ %{} 'CodeEntry
          :code $ quote $ defn parse-by-word-iter (acc text ys)
            if (empty? ys)
              if (blank? text) acc $ conj acc $ chunk :rest text
              let
                  y0 $ .unwrap-or (first ys) |
                  p $ .unwrap-or (str-find-index text y0) -1
                cond
                    > p 0
                    recur
                      conj acc
                        chunk :rest $ slice text 0 $ Some p
                        chunk :hit y0
                      slice text
                        + p $ .len y0
                        , None
                      rest ys
                  (= p 0)
                    recur
                      conj acc $ chunk :hit y0
                      slice text (.len y0) None
                      rest ys
                  true $ conj acc $ chunk :missed y0
          :schema $ quote $ Fn
            List $ Tuple Tag String
            , String (List String)
              -> $ List $ Tuple Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.core $ :require (clojure.string :as string)
    'fuzzy-filter.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (schema/new-reel schema/store)
          :schema $ quote $ Ref (typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ typed/record-op updater @*reel op (generate-id!) (unix-time-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            listen-devtools! |a on-control!
            match
              js-ffi.browser/storage-get $ .unwrap $ calcit.core/get config/site :storage
              (:none) &unit
              (:some raw)
                match (try-parse-cirru-edn-as raw schema/PersistedStore)
                  (:ok hydrated)
                    dispatch! $ schema/Op :hydrate-storage $ schema/Store :states ({}) :content (:content hydrated) :query (:query hydrated)
                  (:err _msg) &unit
            js-ffi.browser/add-event-listener! |beforeunload $ fn (event) (persist-storage!)
            js-ffi.browser/set-interval! persist-storage! $ * 1000 60
            println "|App started."
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            match (js-ffi.browser/query-selector |.app)
              (:none) (raise "|Missing .app mount target")
              (:some host) (respo.ffi.browser/narrow-element host)
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            render-app!
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            js-ffi.browser/storage-set!
              .unwrap $ calcit.core/get config/site :storage
              let
                  store $ :store @*reel
                format-cirru-edn $ schema/PersistedStore :states ({}) :content (:content store) :query $ :query store
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                reset! *reel $ typed/refresh updater @*reel schema/store
                render-app!
                (js-cast hud! (Fn String String (-> Unit)))
                  , |ok~ |Ok
              (js-cast hud! (Fn String JsObject (-> Unit)))
                , |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.main $ :require
          respo.core :refer $ render-with! clear-cache! realize-ssr!
          fuzzy-filter.comp.container :refer $ comp-container
          fuzzy-filter.updater :refer $ updater
          fuzzy-filter.schema :as schema
          reel.util :refer $ listen-devtools!
          fuzzy-filter.config :as config
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          reel.typed :as typed
    'fuzzy-filter.schema $ %{} 'FileEntry
      :defs $ {}
        'MatchValue $ %{} 'CodeEntry
          :code $ quote $ defunion MatchValue Bool String
            List $ Tuple Tag String
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:content String) (:query String) (:hydrate-storage fuzzy-filter.schema/Store)
          :schema $ quote EnumDef
        'PersistedStore $ %{} 'CodeEntry
          :code $ quote $ defstruct PersistedStore
            :states $ Map respo.schema/CoordKey EdnValue
            :content String
            :query String
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:states respo.schema/States) (:content String) (:query String)
          :schema $ quote StructDef
        'empty-records $ %{} 'CodeEntry
          :code $ quote $ def empty-records ([])
          :schema $ quote $ List (typed/Record Op)
        'new-reel $ %{} 'CodeEntry
          :code $ quote $ defn new-reel (base)
            typed/State :base base :store base :records empty-records :pointer None :stopped? false :display? false :merged? false
          :schema $ quote $ Fn Store
            -> $ typed/State Op Store
        'normalize-store $ %{} 'CodeEntry
          :code $ quote $ defn normalize-store (raw)
            let
                fields $ match (try-struct->map raw)
                  (:some m) m
                  (:none)
                    decode-map-as raw $ Map Tag Dynamic
              Store :states
                match (get fields :states)
                  (:some raw-states)
                    filter-map-kv
                      decode-map-as raw-states $ Map Dynamic Dynamic
                      fn (k v)
                        fn-type $ Fn Dynamic Dynamic
                          -> $ MapEntryDecision respo.schema/StateValue respo.schema/StateValue
                          :features :erased-cache :js-ffi
                          :open :decode
                        MapEntryDecision :keep (respo.schema/state-value k) (respo.schema/state-value v)
                  (:none) ({})
                , :content
                  decode-map-as
                    .unwrap-or (get fields :content) |
                    quote String
                  , :query $ decode-map-as
                    .unwrap-or (get fields :query) |
                    quote String
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:features :erased-cache :js-ffi) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states ({}) :content "|this and that to search" :query "|that search"
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.schema $ :require (reel.typed :as typed) (respo.schema :as respo.schema)
    'fuzzy-filter.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:content value) (assoc store :content value)
              (:query value) (assoc store :query value)
              (:hydrate-storage data) data
          :schema $ quote $ Fn schema/Store schema/Op String Number (-> schema/Store)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns fuzzy-filter.updater $ :require (fuzzy-filter.schema :as schema)
