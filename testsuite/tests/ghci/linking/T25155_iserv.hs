module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHCi.Server (defaultServer)

main :: IO ()
main = defaultServer
