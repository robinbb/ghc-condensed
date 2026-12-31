{-# LANGUAGE EmptyDataDecls #-}

-- #3572

module Main where

import Prelude

import Language.Haskell.TH

main = putStrLn . pprint =<< runQ [d| data Void |]
