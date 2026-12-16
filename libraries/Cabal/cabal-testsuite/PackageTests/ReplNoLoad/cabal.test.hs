import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = do
  cabalTest' "lib-normal" $ do
    void $ cabal' "clean" []
    res <- cabalWithStdin "repl" [] ":show modules"
    assertOutputContains "Ok, one module loaded." res
  cabalTest' "lib-no-load" $ do
    void $ cabal' "clean" []
    res <- cabalWithStdin "repl" ["--repl-no-load"] ":show modules"
    assertOutputDoesNotContain "Ok, one module loaded." res
  cabalTest' "exec-normal" $ do
    void $ cabal' "clean" []
    res <- cabalWithStdin "repl" ["exec"] ":show modules"
    assertOutputContains "Ok, two modules loaded." res
  cabalTest' "exec-no-load" $ do
    void $ cabal' "clean" []
    res <- cabalWithStdin "repl" ["--repl-no-load"] ":show modules"
    assertOutputDoesNotContain "Ok, two modules loaded." res
