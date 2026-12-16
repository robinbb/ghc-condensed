import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ recordMode DoNotRecord $ do
  skipUnlessAnyCabalVersion "< 3.13"
  void $ cabalWithStdin "v2-build" [] ""
  return ()
