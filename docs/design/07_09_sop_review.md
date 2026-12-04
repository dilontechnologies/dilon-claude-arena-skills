### SOP Review {#sec:sop-review}

Triggered when validation finds a newer effective SOP revision. Runs on the
user's laptop; its result affects only that user's working version.

#. Fetch both revisions' text (`get_item_revisions` -> revision GUID ->
   `get_item_files` -> `get_file_content`). Diff the **docx** (keeps
   headings and clause numbers); fall back to the pdf when there's no docx.
   *(Pending [Spike 2].)*
#. Map clauses between revisions by **number and heading text**, so a
   renumbered clause (e.g. 5.3 becoming 5.4) is recognised and the workflow's
   `sop_refs` are updated rather than silently pointing at a different
   clause. *(Pending [Spike 2].)*
#. Diff the **whole** SOP, not only referenced clauses; flag new or changed
   clauses that are neither covered by a step nor marked out of scope.
#. No impact -> store the review (step 6) and continue the run. The
   workflow file is **not** changed, so a shipped workflow stays shipped and
   no gates reset. The run shows "SOP-00004 Rev 27: AI review found no
   impact (unreviewed)."
#. Impact -> propose step changes; on the user's yes, save the result as
   the user's local version (`origin: sop-review`, labeled unreviewed),
   require its dry run, then run it.
#. Store every review, impact or not, in `sop-reviews\`, keyed by (workflow
   ID, SOP number, from_rev, to_rev), so it isn't redone. A recorded
   no-impact review counts as meeting SOP currency ([](#sec:validate-workflow)) for that SOP
   revision; the pin in the workflow file stays as it was.
#. **Offer a submission immediately**, flagged `sop-review`: this is an AI
   compliance judgment on a regulated procedure, so the developer should see
   it no matter how many runs it has. No gate applies.

Each user who hits the new SOP revision gets their own independent AI
review. Divergent interpretations are expected until the developer releases
one reconciled version; [](#sec:risks) records this.
