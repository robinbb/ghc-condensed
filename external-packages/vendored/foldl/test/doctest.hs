import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.DocTest

main :: IO ()
main = doctest ["-isrc", "src/Control/Foldl/NonEmpty.hs", "src/Control/Foldl.hs", "src/Control/Scanl.hs"]
