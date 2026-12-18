import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest . recordMode RecordMarked $ do
  liftIO $ skipIfWindows "I'm seeing extra newlines in the output on Windows"
  let say = recordHeader . pure

  say "checking repl command with a 'cabal.project' and --ignore-project"
  ignored <- cabalWithStdin "repl" ["--ignore-project"] ""
  assertOutputContains "fake-package-0 (interactive) (lib) (first run)" ignored

  say "checking repl command with a 'cabal.project' and no project options"
  _defaultProject <- fails $ cabalWithStdin "repl" [] ""
--  assertOutputContains "the following will be built" defaultProject
--  assertOutputContains "pkg-one-0.1" defaultProject

  say "checking repl command with a single package in 'cabal.project'"
  _defaultProject <- fails $ cabalWithStdin "repl" [ "--project-file=cabal.project" ] ""
--  assertOutputContains "the following will be built" defaultProject
--  assertOutputContains "pkg-one-0.1" defaultProject

  say "checking repl command with the 'all' target"
  allTarget <- cabalWithStdin "repl" ["all"] ""
  assertOutputContains "the following will be built" allTarget
  assertOutputContains "pkg-one-0.1" allTarget

  return ()
