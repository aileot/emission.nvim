(import-macros {: before-each : describe* : it*} :test.helper.busted-macros)

(local ephemeral_diff (require :ephemeral-diff))
(local ephemeral-diff-config (require :ephemeral-diff.config))

(fn every-keys [tbl]
  (let [keys (icollect [k v (pairs tbl)]
               (values k v))]
    (var i 0)
    (fn []
      (set i (+ i 1))
      (let [key (. keys i)]
        (values key (. tbl key))))))

(it* "setup without any args does not cause error"
  (assert.has_no_error #(ephemeral_diff.setup)))

(describe* "option must be named in snake_case"
  (λ assert/keys-are-in-snake_case [opts]
    (assert (= :table (type opts)) (.. "expected table, got " (type opts)))
    (each [key val (every-keys opts)]
      (assert.is_truthy (key:find "^[_a-z]+$"))
      (when (and (= :table (type val)) ;
                 (not (vim.islist val)))
        (assert/keys-are-in-snake_case val))))
  (assert.has_error #(assert/keys-are-in-snake_case {:FooBar :baz}))
  (assert.has_error #(assert/keys-are-in-snake_case {:foo-bar :baz}))
  (assert.has_error #(assert/keys-are-in-snake_case {:foo {:bar-baz :qux}}))
  (ephemeral_diff.setup)
  (let [config ephemeral-diff-config._config]
    (assert/keys-are-in-snake_case config)))

(describe* "option {added,removed}.hl_map"
  (it* "overrides hl-EphemeralDiff{Added,Removed}"
    (ephemeral_diff.setup {:added {:hl_map {}}})
    (assert.is_same {} (vim.api.nvim_get_hl 0 {:name :EphemeralDiffAdded}))
    (ephemeral_diff.setup {:added {:hl_map {:reverse true}}})
    (assert.is_same {:reverse true :cterm {:reverse true}}
                    (vim.api.nvim_get_hl 0 {:name :EphemeralDiffAdded}))
    (ephemeral_diff.setup {:removed {:hl_map {}}})
    (assert.is_same {} (vim.api.nvim_get_hl 0 {:name :EphemeralDiffRemoved}))
    (ephemeral_diff.setup {:removed {:hl_map {:reverse true}}})
    (assert.is_same {:reverse true :cterm {:reverse true}}
                    (vim.api.nvim_get_hl 0 {:name :EphemeralDiffRemoved}))))

(describe* "option on_events"
  (it* "throws error if option format is wrong"
    (assert.has_error #(ephemeral_diff.setup {:on_events {:ModeChanged {:callback #:foo}}})))
  (it* "adds autocmds in augroup \"EphemeralDiff\""
    (ephemeral_diff.setup)
    (let [default-autocmds (vim.api.nvim_get_autocmds {:group :EphemeralDiff})]
      (ephemeral_diff.setup {:on_events {:ModeChanged [{:callback #:foo}
                                                 {:callback #:bar}]
                                   :CmdlineEnter [{:command :baz}]}})
      (let [new-autocmds (vim.api.nvim_get_autocmds {:group :EphemeralDiff})]
        (assert.equals (+ 3 (length default-autocmds)) (length new-autocmds))))))
