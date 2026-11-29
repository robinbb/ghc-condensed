
module Main
where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$([d| f = \(_ :: Either a b) -> $(sigE (varE 'undefined) (varT ''c)) |])

main :: IO ()
main = return ()
