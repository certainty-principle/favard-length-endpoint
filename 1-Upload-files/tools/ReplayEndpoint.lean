import Lean.CoreM
import Lean.Replay
open Lean

def reportStep (msg : String) : IO Unit := do
  IO.println msg
  (← IO.getStdout).flush

structure Plan where
  seen : NameSet := {}
  deps : Array Import := #[]
  mods : Array (Name × Std.HashMap Name ConstantInfo) := #[]

partial def collect (m : Name) (plan : Plan) : IO Plan := do
  if plan.seen.contains m then return plan
  let mut plan := {plan with seen := plan.seen.insert m}
  let file ← findOLean m
  let mut filenames := #[file]
  let sf := OLeanLevel.server.adjustFileName file
  if (← sf.pathExists) then
    filenames := filenames.push sf
    let pf := OLeanLevel.private.adjustFileName file
    if (← pf.pathExists) then filenames := filenames.push pf
  let parts ← readModuleDataParts filenames
  if h : parts.size = 0 then throw <| IO.userError s!"empty module: {m}" else
  let (data, _) := parts[0]
  for i in data.imports do
    if (`Endpoint).isPrefixOf i.module then
      plan ← collect i.module plan
    else if !(plan.deps.any (fun j => j.module == i.module)) then
      plan := {plan with deps := plan.deps.push i}
  let mut constants := {}
  for name in parts[parts.size-1].1.constNames, ci in parts[parts.size-1].1.constants do
    constants := constants.insert name ci
  return {plan with mods := plan.mods.push (m,constants)}

unsafe def main : IO Unit := do
  initSearchPath (← findSysroot)
  let p ← collect `Endpoint {}
  reportStep s!"{p.mods.size} project modules; loading {p.deps.size} direct external imports"
  let (_, s) ← importModulesCore p.deps |>.run
  let env ← finalizeImport s p.deps {} 0 false false (isModule := true)
  let mut k := env.toKernelEnv
  for (name, consts) in p.mods do
    reportStep s!"replaying {name}"
    k ← k.replay consts
  reportStep "All project modules replayed successfully."
