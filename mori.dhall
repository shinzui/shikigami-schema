let Schema =
      https://raw.githubusercontent.com/shinzui/mori-schema/b8e715402b0f2174763590946d4573d32d292ca0/package.dhall
        sha256:04ed841410adb9a6c574b903aa10633127b3f0ba4344a242f434f6482a5f6886

in  Schema.Project::{
    , project = Schema.ProjectIdentity::{
      , name = "shikigami-schema"
      , namespace = "shinzui"
      , type = Schema.PackageType.Library
      , language = Schema.Language.Dhall
      , lifecycle = Schema.Lifecycle.Active
      , description = Some
          "Dhall schema for Shikigami declarations (agents, playbooks, tools, local operator)"
      }
    , repos =
      [ Schema.Repo::{
        , name = "shikigami-schema"
        , github = Some "shinzui/shikigami-schema"
        }
      ]
    , packages =
      [ Schema.Package::{
        , name = "shikigami-schema"
        , type = Schema.PackageType.Library
        , language = Schema.Language.Dhall
        , path = Some "."
        , description = Some
            "Record types with defaults for Shikigami agent, playbook, tools and local-operator declarations"
        }
      ]
    }
