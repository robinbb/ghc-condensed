

module Main
  ( main
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Web.Browser ( openBrowser )

main :: IO ()
main = openBrowser "https://haskell.org/" >>= \case
  True -> putStrLn "The operation succeeded!"
  False -> putStrLn "The operation failed!"
