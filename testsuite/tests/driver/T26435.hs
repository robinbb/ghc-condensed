module Main where
import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.InfoProv

main :: IO ()
main = print =<< whereFrom main
