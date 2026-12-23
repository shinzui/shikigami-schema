-- Playbook bundles (EP-4 of MasterPlan 22). A bundle names its main playbook
-- and holds sibling playbooks; ForEach and RunPlaybook name a sibling. Text
-- fields are templates: {{run.NAME}} reads a top-level string of the run's
-- payload, {{NAME}} a variable bound by an enclosing ForEach. A workspace
-- (CodingAgent, Reflect, ToolIn, ProbeIn) names a repository, empty for the
-- run's own; ToolIn and ProbeIn are Tool and Probe run in that repository.
let Items =
      < Literal : List Text
      | FromPayload : Text
      | FromStep : { step : Text, at : Text, key : Text }
      >

-- What a Gate requires of one earlier step of the same playbook. ExitZero,
-- StdoutEmpty, OutputLacks and NoNewLines read a Tool, Probe, ToolIn or
-- ProbeIn step; ChangesWithin reads a CodingAgent step. Each passes only when
-- it is shown to hold: a missing result, an output cut at its limit (256 KiB a
-- stream) and an incomplete change list all fail it. Every text here is
-- literal, never a template or a pattern.
--
--   ExitZero       the step's command exited 0
--   StdoutEmpty    it exited 0 and its standard output is blank
--   OutputLacks    it exited 0 and neither stream holds any of these texts
--   NoNewLines     both probes exited 0, and every line of either stream that
--                  holds `marker` (every nonblank line when it is empty) is
--                  also a line of the earlier step `baseline`, compared
--                  without surrounding whitespace
--   ChangesWithin  every changed path is one of these files, or is below one
--                  of these directories, which end with "/"; nothing changed
--                  passes
let Expectation =
      < ExitZero
      | StdoutEmpty
      | OutputLacks : List Text
      | NoNewLines : { baseline : Text, marker : Text }
      | ChangesWithin : List Text
      >

let Check = { label : Text, step : Text, expect : Expectation }

-- When a Gate asks the operator: only when a check fails, or always.
let Ask = < OnFailure | Always >

let Step =
      < CodingAgent :
          { id : Text
          , prompt : Text
          , workspace : Text
          , deadlineMinutes : Natural
          , skills : List Text
          }
      | Tool :
          { id : Text, tool : Text, args : List Text, deadlineMinutes : Natural }
      | Probe :
          { id : Text, tool : Text, args : List Text, deadlineMinutes : Natural }
      | ToolIn :
          { id : Text
          , tool : Text
          , args : List Text
          , deadlineMinutes : Natural
          , workspace : Text
          }
      | ProbeIn :
          { id : Text
          , tool : Text
          , args : List Text
          , deadlineMinutes : Natural
          , workspace : Text
          }
      | Approval : { id : Text, prompt : Text }
      | Gate : { id : Text, prompt : Text, checks : List Check, ask : Ask }
      | ForEach : { id : Text, items : Items, item : Text, playbook : Text }
      | RunPlaybook : { id : Text, playbook : Text }
      | Reflect : { id : Text, prompt : Text, workspace : Text }
      >

let Playbook = { name : Text, steps : List Step }

let Bundle = { main : Text, playbooks : List Playbook }

let codingAgent =
      \(id : Text) ->
      \(prompt : Text) ->
        Step.CodingAgent
          { id, prompt, workspace = "", deadlineMinutes = 30, skills = [] : List Text }

let approval = \(id : Text) -> \(prompt : Text) -> Step.Approval { id, prompt }

let gate =
      \(id : Text) ->
      \(prompt : Text) ->
      \(checks : List Check) ->
        Step.Gate { id, prompt, checks, ask = Ask.OnFailure }

in  { Items
    , Expectation
    , Check
    , Ask
    , Step
    , Playbook
    , Bundle
    , codingAgent
    , approval
    , gate
    }
