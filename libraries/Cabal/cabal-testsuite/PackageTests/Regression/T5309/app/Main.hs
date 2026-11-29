{-# LANGUAGE TypeFamilies #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.TCM.Memoized


main :: IO ()
main = generateMemoizedTransitionCostMatrix 5 (const (const 1)) `seq` return ()
