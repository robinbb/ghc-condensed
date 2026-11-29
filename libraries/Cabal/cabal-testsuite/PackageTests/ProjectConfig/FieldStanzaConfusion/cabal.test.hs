import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ do
  result <- fails $ cabal' "build" []
  assertOutputContains "Error parsing project file" result
  assertOutputContains "'source-repository-package' is a stanza, not a field." result
