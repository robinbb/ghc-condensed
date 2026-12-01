{-# LANGUAGE OverloadedLists #-}
{-# OPTIONS -Wincomplete-patterns #-}

module T25257 where

import GHC.IsList (fromListN, toList)

import Prelude (Bool(..))

null :: [a] -> Bool
null [] = True
null (_:_) = False
