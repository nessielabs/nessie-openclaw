# Changelog

All notable changes to `@nessielabs/nessie-openclaw` are documented here. This
project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html); each
release is tagged `vX.Y.Z` on the commit that carries that version.

## 0.1.60 - 2026-12-25

- Native CLI: email setup now expects an eight-digit code. The ClawHub bundle continues to use browser sign-in.

## 0.1.59 - 2026-12-23

- Skill: when a nessie_grep hit on an AI message includes sessionId, use it with nessie_cat to read the surrounding conversation. The hit ID still identifies the matching message.

## 0.1.58 - 2026-12-21

- Skill: update with `openclaw plugins update nessie-openclaw`. The skill used to give the package name, which OpenClaw does not match for ClawHub installs. If OpenClaw asks for capability consent, the agent says what is new and asks before accepting.
- Skill: when Nessie tools are missing or sign-in fails, follow the bundled `nessie-setup` skill. The skill used to give `openclaw nessie init`, which is not in this release.
- Skill: when an account has no Nessie plan or trial, say so instead of asking the user to sign in again.
- Skill: document `nessie_wiki_history_delete`, which permanently erases one past value of a wiki Field. The agent erases only when asked, shows the exact entry first, and corrects a wrong value with `nessie_wiki_set` instead.

## 0.1.57 - 2026-12-21

- Packaging: publish as a skill and MCP bundle, because ClawHub no longer accepts plugin code in this package's listing. Saved Nessie connections are untouched and keep working after the update.
- Setup: connect with OpenClaw's own browser sign-in, `openclaw mcp add nessie` and `openclaw mcp login nessie`. The new `nessie-setup` skill walks through it. `openclaw nessie init` and `openclaw nessie status` are not in this release.
- Setup: require OpenClaw 2026.6.1 or later, the first release with that sign-in. Older hosts stay on the version they have.
- Setup: newer OpenClaw releases ask for a one-time approval when updating, because the setup skill and the hosted Nessie server are new. Run the update again with `--accept-capabilities` after reviewing them.
- Updates: use `openclaw plugins update nessie-openclaw`. The command given before used the package name, which OpenClaw does not match for ClawHub installs.

## 0.1.56 - 2026-12-21

- Packaging: add the bundle manifest that ClawHub now requires (`.codex-plugin/plugin.json`), so new versions can be published there again. OpenClaw still loads this as a native plugin, and the `openclaw nessie` commands and bundled skill are unchanged.

## 0.1.55 - 2026-12-21

- Skill: start questions about one person, company, or project from its wiki page when the user's account has a wiki, then follow the page's cited sources for exact or recent details.
- Skill: add a section on the wiki: find pages by Type or title with `nessie_ls`, read them with `nessie_cat`, and edit them like contexts, re-reading a page right before changing its body. Field values change only through `nessie_wiki_set`, with the source noted in `comment`.
- Skill: document `nessie_wiki_types`, `nessie_wiki_enums`, `nessie_wiki_history`, `nessie_wiki_results`, `nessie_wiki_backlinks`, and `nessie_wiki_rebuild`. The agent rebuilds a page only when asked, asks before deleting a page or changing its Type, and points to the Mac app or Mac CLI for setting up Types.

## 0.1.54 - 2026-12-20

- Skill: run a Nessie skill by name without installing it. The agent finds it with `nessie_skill_ls`, loads its validated files with `nessie_skill_installable`, and reports any tool the skill needs that is missing.
- Skill: install and refresh Nessie skills and bundles in the agent's workspace, or for every agent on the Gateway when asked. The agent previews changes with `nessie_skill_sync_plan` and flags local edits instead of overwriting them.
- Skill: check synced skills for updates every day by default and ask before applying them. Ask for a one-time install to skip it.
- Skill: review a skill's failures over a named period, or one failed use, and propose changes before editing.
- Skill: create a skill from a Nessie suggestion when asked, after checking that no existing skill already covers it.
- Skill: document Viewer sharing for individual provider folders, meetings, notes and files.

## 0.1.53 - 2026-12-03

- Skill: add a "Creating Signals" section and document `nessie_signal_list`, `nessie_signal_preview`, `nessie_signal_create`, and `nessie_signal_retire`: reuse an existing signal when one fits, preview a definition on a few of the user's nodes, create it once the user agrees, and ask before overriding a built-in signal or retiring one.
- Skill: add iMessage and SMS to imported messaging, with the `text_message`, `text_conversation`, and `text_contact` kinds for `nessie_query`. `nessie_cat` shows each message's send time as `[sent] Sender: text`, and listing a chat or thread returns its messages newest first with an `offset` column to pass to `nessie_cat` for reading a long chat from that message.
- Skill: list Hermes profiles as shareable with `nessie_sharing_add`, with Viewer access and scope `all` only, like ChatGPT Projects.

## 0.1.52 - 2026-10-22

- Skill: document `startedFrom`, `startedSessions`, and `startedSessionCount` on a session's `nessie_stat`: when resuming or taking over a started session, read its `startedFrom` session for the original brief and decisions, and from a parent, follow `startedSessions` to the work it handed off, such as Claude Desktop side sessions and forks.
- Skill: describe Slack as a `messaging` source alongside Microsoft Teams, and add an "Imported messaging" section: a Slack channel or DM reads as its top-level messages and lists one `slack_thread` per message with replies, a thread reads its parent message and then the replies, and `nessie_stat` reports `threads` and `messages` counts.
- Skill: add a "Structured queries" section for `nessie_query` and `nessie_kind`: list email, meeting, AI session, and messaging nodes by fields, relations, and signals with a CEL `where` expression, plus `select`, `sort`, `owner`, and `limit`/`offset` paging.
- Skill: document the profile edit tools `nessie_edit_profile_field`, `nessie_edit_profile_text`, `nessie_add_profile_card`, and `nessie_remove_profile_card` alongside `nessie_update_profile_card`.
- Skill: explain `nessie_grep` result order: literal, email, header-filtered, and `since` searches return the newest matches first, other searches rank by relevance, and `sort` overrides either. A bounded newest-first search may omit older matches.
- Skill: show `from:`/`to:`/`cc:` lines and the provider's `providerMessageId` and `providerThreadId` on email hits. Read and search synced mail in Nessie, use a mail connector only to draft or send, and find the latest email from or to a person by listing the mailbox with `sender` or `recipient`.
- Skill: document the `platform`, `status`, and `teamId` filters on `nessie_integration_list`.
- Skill: add a "Product feedback" section for `nessie_feedback`, used only when the user asks to send feedback to the Nessie team.

## 0.1.51 - 2026-10-16

- Skill: add a "Skill suggestions" section for `nessie_skill_suggestion_ls`, `nessie_skill_suggestion_show`, and `nessie_skill_suggestion_apply`: list Nessie's proposed edits to skills the user owns (`update`) and proposed new skills (`create`), and read an edit's current and proposed `SKILL.md` or a new skill's proposed instructions.
- Skill: when the user asks what to improve in their skills, read the skill analytics tools for which skills fail and why and the suggestions for fixes Nessie already proposed. Review an edit with the user before `nessie_skill_suggestion_apply`, which refuses when the skill changed since the suggestion and can be undone from revision history; accept a new-skill suggestion with `nessie_skill_create`.
- Skill: when an existing skill's files under `~/.claude/skills` or `~/.codex/skills` are readable, import it with `nessie_skill_import` (`agent`, the directory `name`, and every text file unchanged) instead of recreating it with `nessie_skill_create`, so the Nessie app links that directory as the installed copy. Plugin skills and whole folders still import from the Nessie app.
- Skill: list `nessie_skill_import` and `nessie_skill_suggestion_apply` among the skills platform writes that require a preview and the user's explicit confirmation under the OpenClaw write policy.

## 0.1.50 - 2026-10-09

- Runtime: update the MCP SDK and its proxy dependency to fix published security advisories.

## 0.1.49 - 2026-10-08

- Skill: list skills and skill bundles among the nodes `nessie_sharing_add` can share, passing the UUID from `nessie_skill_ls`. Skill sharing is no longer described as managed only in the Nessie app; only the owner can manage a skill's or bundle's grants.
- Skill: state that skills and bundles accept `viewer` or `editor` with scope `all`, that a bundle grant covers every skill in the bundle, and that `nessie_sharing_get` on a skill inside a shared bundle lists only that skill's own direct grants.

## 0.1.48 - 2026-10-07

- Skill: list Apple Notes and Granola folders and notes among the nodes `nessie_sharing_add` can share, alongside integration accounts, imported provider-chat sessions, ChatGPT Projects, and Nessie contexts and folders.
- Skill: state that these grants are Viewer-only with scope `all`, like ChatGPT Projects: a grant covers the shared folder or note and its live contents, never the rest of the integration, and a shared Granola note includes its transcript.

## 0.1.47 - 2026-10-05

- Skill: document email header filters on `nessie_ls`: pass `sender`, `recipient`, `to`, `cc`, `bcc`, or `subject` with a mailbox root or an email thread as `parentId` to list mail without a search query, for example every thread the user wrote in.
- Skill: explain what each listing returns: a mailbox lists the threads holding a matching message, a thread lists its matching messages, and `recursive: true` lists the matching messages themselves with a `thread` column.
- Skill: state that the filtered listing is complete and newest first with an exact total, is paged with `offset`, and cannot be combined with `name` or `initiated`.

## 0.1.46 - 2026-10-05

- Skill: add a "Skills platform" section for Nessie's managed skill library on hosted MCP: browse with `nessie_skill_ls` and `nessie_skill_stat`, create skills and bundles with `nessie_skill_create` and `nessie_skill_bundle_create`, edit package files with the `nessie_skill_file_*` tools, and check `nessie_skill_validate` after editing.
- Skill: route requests to create a skill to the Nessie skill platform unless the user names another destination, and document rename, move, feedback, and the two-step `nessie_skill_remove` preview that passes the preview's `revision` as `ifRevision`.
- Skill: explain how to install or update a managed skill in an agent that has no Nessie installer, using `nessie_skill_installable` and `packageHash`, after confirming with the user.
- Skill: extend the OpenClaw Write Policy to every Nessie tool that changes stored data or who can read it, naming the skill platform and sharing write tools, and state that a tool's own `confirm` parameter is passed only after the user approves the preview.

## 0.1.45 - 2026-09-29

- Skill: document the provider-neutral `document` group: files from a selected local folder and from a connected SharePoint document library share one shape (folders of extracted-text files), browsed with `nessie_ls` `sourceType: "document"` and searched with `nessie_grep` `type: "document"`.
- Skill: add the provider-neutral `notes` group covering every note-taking app (Obsidian, Apple Notes), and route note, vault, and memo requests to `notes` instead of `obsidian`.
- Skill: replace the "no per-provider values" statement with the narrowing rule: `obsidian` narrows `notes`, and `local_folder` and `sharepoint` narrow `document`, to be used only when the user names that provider.

## 0.1.44 - 2026-09-22

- Skill: document Microsoft Teams as a `messaging` source: teams, channels, threads, and direct or group chats, browsed as a hierarchy with `nessie_ls` and read with `nessie_cat` as sender-attributed messages.
- Skill: add `messaging` to the `nessie_ls` `sourceType` and `nessie_grep` `type` groups, and state that groups are provider-neutral (`meeting` covers every meeting recorder, `messaging` every messaging platform) with no per-provider values.
- Skill: list `local_folder`, `email`, and `messaging` in the source-type guidance that previously omitted them.

## 0.1.43 - 2026-09-18

- Skill: clarify that new direct sharing grants are limited to owned integration accounts, imported provider-chat sessions, ChatGPT Projects, Nessie contexts, and folders; Outlook threads and Nessie-native chats cannot receive new grants.
- Skill: use `nessie_sharing_get` and `nessie_sharing_remove` to inspect and clean up direct grants on any owned node, including legacy or no-longer-shareable kinds.

## 0.1.42 - 2026-09-18

- Skill: require an IANA `timezone` for skill analytics and use the caller's local 30-day window; document independent user-feedback pagination with `feedbackLimit` and `feedbackCursor`.
- Skill: document `nessie_sharing_get`, `nessie_sharing_add`, and `nessie_sharing_remove` for inspecting and managing direct grants on owned integrations, sessions, ChatGPT Projects, contexts, and folders, including scope and role restrictions.

## 0.1.41 - 2026-09-18

- Skill: update the bundled Nessie guidance.

## 0.1.40 - 2026-09-15

- Skill: `nessie_ls` gains `recursive: true`, the CLI's `find`: every descendant of a parent at any depth, newest first, and the reliable answer to "what is my most recent context".
- Skill: the Contexts root lists folders first by name like Unix `ls`; pass `sort: "updated"` for newest first. `since` / `until` bound the listed rows' own updated times.
- Skill: ChatGPT Projects (`chatgpt_project`) are surfaced as read-only directories of chats with Viewer-only grants.
- Skill: conversation delete previews the title and message count before confirming.

## 0.1.39 - 2026-09-08

- Skill: browse and search synced local files, read their extracted text, and preserve file references in generated contexts; explain when Cloud Sync is required.

## 0.1.38 - 2026-09-03

- Skill: regenerate from nessie-codebase's canonical instructions (usage and skill analytics, initiation filters, teammate resolver workflow) while keeping the OTP auth recovery and write-confirmation policy.

## 0.1.37 - 2026-09-03

- Skill: document `nessie_analytics` (with `hour` granularity) and the new `nessie_skill_analytics_overview` and `nessie_skill_analytics` tools.

## 0.1.36 - 2026-09-01

- Skill: add read-only native coding-agent memory discovery, verification
  guidance, and a fallback for older MCP hosts.

## 0.1.34 - 2026-08-30

- Skill: make session initiation filters discoverable in the list and search
  reference guidance.

## 0.1.33 - 2026-08-29

- Skill: filter session discovery and resume workflows by human, agent, or
  automation initiation while preserving raw execution metadata.

## 0.1.32 - 2026-08-27

- Runtime: label hosted MCP requests as OpenClaw while retaining the shared
  Nessie endpoint.

## 0.1.31 - 2026-08-25

- Skill: describe meeting reports and transcripts with provider-neutral
  meeting-source language.

## 0.1.30 - 2026-08-25

- Skill: search meeting integrations through the provider-neutral `meeting` category instead of defaulting to Granola.

## 0.1.29 - 2026-08-22

- Skill: detect published skill updates at first Nessie use and ask OpenClaw to run `openclaw plugins update @nessielabs/nessie-openclaw`; add the `skill-version.json` pointer installed copies poll.

## 0.1.28 - 2026-08-20

- Skill: find named folders and contexts before pagination, and follow
  `nessie_ls` continuation offsets until discovery is complete.

## 0.1.27 - 2026-08-06

- Skill: batch multiple inline edits to one context in a single ordered,
  all-or-nothing `nessie_sed` call.

## 0.1.26 - 2026-08-01

- Skill: distinguish incoming direct and team shares, teach the canonical owner
  scopes and collaborative permissions, and require explicit trace access.

## 0.1.25 - 2026-07-31

- Skill: prefer structured complete-line context edits for Markdown rows and
  require a canonical readback after every edit.

## 0.1.24 - 2026-07-29

- Release: republish the latest security fixes after the 0.1.23 ClawHub
  submission did not become public.

## 0.1.23 - 2026-07-29

- Security: remove manual API-key and environment-variable authentication from
  OpenClaw setup while preserving the email OTP flow.

## 0.1.22 - 2026-07-29

- Security: make Nessie read-only by default and require an exact preview plus
  explicit user confirmation before every persistent write.

## 0.1.21 - 2026-07-29

- Skill: recency-first teammate search (enumerate root children, not roots), no prior-seeded topic terms, and per-surface search operator semantics - from the first Hermes field test.
- Skill: example-driven search patterns, the quoted-operand boolean dialect, and listings documented as newest-first now that the MCP ordering fix landed.

## 0.1.20 - 2026-07-29

- Security: hard-code the production setup and MCP endpoints, remove endpoint
  overrides, and limit runtime environment access to the declared
  `NESSIE_API_KEY`.

## 0.1.19 - 2026-07-17

- Skill: explain how to inspect images referenced by Nessie contexts through the hosted MCP asset tool.

## 0.1.18 - 2026-07-17

- Skill: explain how to inspect images referenced by Nessie contexts through the hosted MCP asset tool.

## 0.1.17 - 2026-07-12

- Skill: surface the team use case in the what-can-Nessie-do answer. The mental-model lead-in and Default UX examples were first-person only, so asking the skill what it can do never mentioned teams; add a team clause to the lead-in and team-oriented example questions (querying a team's shared sources, reading a teammate's sessions) with no hardcoded names. Mirrors the upstream `nessie-core` change.

## 0.1.16 - 2026-07-08

- Skill: check-in should pass `timezone` to `nessie_check_in` / `nessie_who_am_i` so recent-activity and profile display timestamps render in the user's local time instead of UTC, and should read the tail of recent conversations with `nessie_tail` before summarizing current work, since names/labels describe where a thread began and go stale for long-running chats (NESSIE-1274).

## 0.1.15 - 2026-07-05

- Skill: document opaque `grp_…` device-group ids from the local Nessie CLI/app - this connector keys combined device-group entries on a representative UUID root and cannot resolve pasted `grp_…` ids yet; agents are told to rerun `nessie_ls` and use the combined entry's UUID (NESSIE-1216/NESSIE-1242).

## 0.1.14 - 2026-07-02

- Skill: document the `nessie_move_folder` tool (move a folder into another folder, or to the top level; rejects moving a folder into itself or one of its own subfolders).

## 0.1.13 - 2026-06-29

- Skill: document the `nessie_ls` shared column and folder share inheritance.
- Skill: mirror upstream "bounded headline" wording for the shared column.

## 0.1.12 - 2026-06-28

- Skill: document `nessie_delete_conversation` in the bundled guidance.

## 0.1.11 - 2026-06-26

- Skill: surface the Chats root and name its kind (`nessie_folder`).

## 0.1.10 - 2026-06-23

- Skill: guide literal search for name and identifier lookups.
- Skill: narrow `all_readable` for first-person questions and add a cloud-sync example.

## 0.1.9 - 2026-06-23

- Skill: align guidance with the CLI coreutil MCP surface (pagination, owner/team resolution, Granola, takeover Ns).

## 0.1.8 - 2026-06-21

- Skill: weight the user's own words over the agent's proposals when scoping a request.

## 0.1.7 - 2026-06-21

- Skill: refresh the Nessie framing and add read-to-conclusion guidance.
- Sync the version across `package.json`, `openclaw.plugin.json`, `index.js`, and the bundled skill.

## 0.1.6 - 2026-06-10

- Skill: align Nessie timezone listing guidance.

## 0.1.5 - 2026-06-06

- Skill: add Nessie team resolution and source selection guidance.

## 0.1.4 - 2026-06-03

- Skill: clarify timezone and date-filter guidance (`since`/`until`, week windows, MCP date fields).

## 0.1.3 - 2026-06-03

- Skill: clarify personal source scope for OpenClaw.
- Keep the `index.js` runtime version in sync with the package.

## 0.1.2 - 2026-06-03

- Point setup at the deployed Go setup API.
- Keep the README user-facing.

## 0.1.1 - 2026-06-02

- Point OTP setup at the Go API.
- Centralize the plugin version across the package files.

## 0.1.0 - 2026-06-02

- Initial release: native OpenClaw plugin bundling the Nessie setup CLI
  (`openclaw nessie init` / `openclaw nessie status`) with API-key and OTP auth,
  hosted-MCP config merge into `mcp.servers.nessie`, and the bundled Nessie skill.
