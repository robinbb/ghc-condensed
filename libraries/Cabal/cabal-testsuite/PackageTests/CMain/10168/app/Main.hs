module Main ( main ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Lib ( myMax )

main :: IO ()
main = print $ myMax 10 100
