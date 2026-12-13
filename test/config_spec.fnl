(import-macros {: before-each : describe* : it*} :test.helper.busted-macros)

(local ephemeral_diff (require :ephemeral-diff))

(describe* "ephemeral_diff.override()"
  (it* "overrides only given key values."
    (let [base-opts {:attach {:excluded_filetypes [:foobar]}
                     :added {:hl_map {:reverse true}}}
          overriding-opts {:attach {:excluded_filetypes [:foo]}}]
      (ephemeral_diff.setup base-opts)
      (let [new-config (ephemeral_diff.override overriding-opts)]
        (assert.is_same new-config.attach.excluded_filetypes
                        overriding-opts.attach.excluded_filetypes)
        (assert.is_not_same new-config.attach.excluded_filetypes
                            base-opts.attach.excluded_filetypes)
        (assert.is_same new-config.added.hl_map base-opts.added.hl_map)))))

(describe* "ephemeral_diff.reset()"
  (it* "resets config to the last config determined by ephemeral_diff.setup()"
    ;; NOTE: What value .setup() should return is undetermined yet.
    (ephemeral_diff.setup {:attach {:excluded_filetypes [:foo]}})
    (let [another-config (ephemeral_diff.override {:attach {:excluded_filetypes [:bar]}})
          new-config (ephemeral_diff.reset)]
      (assert.is_not_same another-config new-config)
      (assert.is_same [:foo] new-config.attach.excluded_filetypes))))
