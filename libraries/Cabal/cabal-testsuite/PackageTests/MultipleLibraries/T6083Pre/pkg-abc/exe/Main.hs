module Main (main) where
import Prelude  -- prelude-imports: no dump; list the names by hand
import PkgDef (defValue)

main :: IO ()
main = print defValue
