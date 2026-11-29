module Main (main) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Mixin (defValue)

main :: IO ()
main = print defValue
