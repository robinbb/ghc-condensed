import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import Data.List (isInfixOf)

main = cabalTest . recordMode RecordMarked $ do
  liftIO $ skipIfWindows "I'm seeing extra newlines in the output on Windows"
  let say = recordHeader . pure

  say "checking repl command with a 'cabal.project' and --ignore-project"
  ignored <- cabalWithStdin "repl" ["--ignore-project"] ""
  assertOutputContains "fake-package-0 (interactive) (lib) (first run)" ignored

  say "checking repl command with a 'cabal.project' and no project options"
  defaultProject <- fails $ cabalWithStdin "repl" [] ""

  readFileVerbatim "default-repl.txt"
    >>= flip (assertOn isInfixOf multilineNeedleHaystack) defaultProject . normalizePathSeparators

  say "checking repl command using an explicit 'some.project'"
  someProject <- fails $ cabalWithStdin "repl" [ "--project-file=some.project" ] ""

  readFileVerbatim "some-repl.txt"
    >>= flip (assertOn isInfixOf multilineNeedleHaystack) someProject . normalizePathSeparators

  say "checking repl command using an explicit 'reverse.project', listing packages in reverse order"
  reverseProject <- fails $ cabalWithStdin "repl" [ "--project-file=reverse.project" ] ""

  readFileVerbatim "reverse-repl.txt"
    >>= flip (assertOn isInfixOf multilineNeedleHaystack) reverseProject . normalizePathSeparators

  say "checking repl command with an 'empty.project' with no packages"
  _emptyProject <- fails $ cabalWithStdin "repl" [ "--project-file=empty.project" ] ""

  say "checking repl command with a missing 'missing.project'"
  missing <- fails $ cabalWithStdin "repl" [ "--project-file=missing.project" ] ""
  assertOutputContains "The given project file 'missing.project' does not exist." missing

  say "checking repl command with a missing 'missing.project'"
  dotMissing <- fails $ cabalWithStdin "repl" [ "--project-dir=.", "--project-file=missing.project" ] ""
  assertOutputContains "The given project directory/file combination './missing.project' does not exist." dotMissing

  -- "all" target only works if tested GHC is >= 9.4.1
  -- If we skip here, at least we will get a failure from the other parts of the test
  -- before we reach the skip.
  skipUnlessGhcVersion ">= 9.4.1"

  say "checking multi-repl command with the 'all' target"
  allTargetExplicit <- cabalWithStdin "repl" ["all", "--enable-multi-repl"] ""

  readFileVerbatim "all-repl.txt"
    >>= flip (assertOn isInfixOf multilineNeedleHaystack) allTargetExplicit . normalizePathSeparators

  say "checking multi-repl command with no target, should default to the 'all' target"
  cabal "clean" []
  allTargetImplicit <- cabalWithStdin "repl" ["--enable-multi-repl"] ""

  readFileVerbatim "all-repl.txt"
    >>= flip (assertOn isInfixOf multilineNeedleHaystack) allTargetImplicit . normalizePathSeparators

  return ()
