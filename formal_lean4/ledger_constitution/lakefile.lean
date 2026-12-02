import Lake
open Lake DSL

package «ledger_constitution» where
  version := v!"0.1.0"

@[default_target]
lean_lib «LedgerConstitution» where
  roots := #[`LedgerConstitution]
