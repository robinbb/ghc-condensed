{-# OPTIONS_GHC -O2 #-}

-- #1988: this one killed GHC 6.8.2
--              at least with -O2

module ShouldCompile where

import Data.List (concatMap)
import Data.String (String)
import Prelude (error)

newtype CFTree = CFTree (String, [CFTree])

prCFTree :: CFTree -> String
prCFTree (CFTree (_,trees)) = concatMap ps trees
    where ps t@(CFTree (_,[])) = prCFTree t
          ps _ = error "ps: unexpected argument"
