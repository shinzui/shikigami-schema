# shikigami-schema

The Dhall schema for [Shikigami](https://github.com/shinzui/shikigami) declarations:
agents, playbook bundles, the tools ceiling and the local operator's approvals file.

| File                  | What it declares                                                                 |
| --------------------- | -------------------------------------------------------------------------------- |
| `Agent.dhall`         | The agent declaration: `Agent`, `Behavior`, `Trigger`, `Tool`, `Output`, and more |
| `Routine.dhall`       | Short forms for routine agents: `skill`, `coder`, `every`, `reads`, `edits`       |
| `Playbook.dhall`      | Playbook bundles                                                                 |
| `Tools.dhall`         | The tools ceiling file                                                           |
| `LocalOperator.dhall` | The local operator's approvals file                                              |
| `outputs/Local.dhall` | The `local.report` output helper                                                 |

## Usage

Import the one file a declaration needs, at a fixed commit, with its integrity hash:

```dhall
let A =
      https://raw.githubusercontent.com/shinzui/shikigami-schema/<commit>/Agent.dhall
        sha256:<hash>

in  A.Agent::{
    , name = "hello"
    , behavior = A.Behavior.Skill { path = "skills/hello" }
    }
```

Each file is a record of types and of schemas: records `{ Type, default }` used with
Dhall's record-completion operator `::`, so `A.Agent::{ … }` fills every field you do not
set from `A.Agent.default`.

Do not write the commit and hash by hand. A Shikigami binary prints the ones it embeds,
ready to paste:

```bash
shikigami-local schema pin          # import lines for every file
shikigami-local schema pin --json   # {"commit": …, "files": [{"path", "url", "hash"}, …]}
```

and rewrites a declaration's schema imports to that commit, reporting whether the
declaration's value changed:

```bash
shikigami-local schema upgrade my-agent.dhall           # dry run
shikigami-local schema upgrade my-agent.dhall --apply
```

## How Shikigami reads these imports

Every Shikigami binary embeds the schema it was built with. It answers an import of this
repository from its own copy, offline, whatever commit the URL names, and ignores the
import's `sha256`. When the commit is not its own it still loads the declaration and prints
a notice naming both commits. A declaration written for a newer schema than the binary's
may not load: upgrade Shikigami. Tools outside Shikigami (`dhall`, an editor's language
server) fetch the named commit and check the hash as usual.

Do not import a local fragment with its own hash (`./tools.dhall sha256:…`): that hash
freezes the schema the fragment was written against.

## Compatibility

The agent declaration, the playbook bundle, the local-operator file and the `local.report`
helper are stable surfaces of Shikigami's v1 API baseline; the tools ceiling is
provisional. A change to a stable file is additive with a Dhall default, so a declaration
written against an older commit keeps loading against a newer one. A breaking change needs
a recorded decision and a compatibility path in Shikigami.

## History

`main` is append-only. A pinned commit must stay fetchable, so this history is never
rewritten. It starts with the history of `schema/` in the Shikigami repository, where these
files lived until they were published here; commit messages before this file was added
refer to paths in that repository. Shikigami keeps this repository as a Git submodule at
`schema/`.
