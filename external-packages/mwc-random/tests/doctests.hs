import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.DocTest (doctest)

main :: IO ()
main = doctest ["-fobject-code", "System/Random/MWC.hs"]
