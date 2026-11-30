{-# LANGUAGE OverloadedStrings #-}
module T12921 (stat) where

import Data.String (fromString)

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN module "HLint: ignore Reduce duplication" #-}

stat :: Int -> Int
stat = choice []

-- 'choice' is deliberately out of scope in this test
