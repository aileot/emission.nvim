(import-macros {: describe* : it*} :test.helper.busted-macros)

(describe* "deprecated `emission` alias"
  (it* "notifies once and forwards to the canonical module"
    (let [notifications []
          original vim.notify_once]
      (set vim.notify_once #(table.insert notifications $1))
      (tset package.loaded :emission nil)
      (let [alias (require :emission)]
        (require :emission)
        (assert.are.same 1 (length notifications))
        (assert.is_true (rawequal alias (require :ephemeral-diff)))
        (assert.is_true (= :function (type alias.setup)))
        (assert.is_truthy (string.match (. notifications 1) "2%.0%.0"))
        (assert.is_truthy (string.match (. notifications 1) "ephemeral%-diff")))
      (set vim.notify_once original)))

  (it* "links the pre-rename highlight groups to the canonical ones"
    (let [ephemeral-diff (require :ephemeral-diff)]
      (ephemeral-diff.setup)
      (assert.is_same {:link :EphemeralDiffAdded}
                      (vim.api.nvim_get_hl 0 {:name :EmissionAdded}))
      (assert.is_same {:link :EphemeralDiffRemoved}
                      (vim.api.nvim_get_hl 0 {:name :EmissionRemoved})))))
