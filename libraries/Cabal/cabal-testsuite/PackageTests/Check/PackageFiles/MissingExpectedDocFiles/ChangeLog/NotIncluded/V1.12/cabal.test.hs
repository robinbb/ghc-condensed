import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Omitting ChangeLog.md but not README in extra-doc-files
main = cabalTest $ do
  cabal "check" []
