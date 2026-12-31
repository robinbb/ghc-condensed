{-# LANGUAGE OverloadedLists #-}

module T25257 where

import GHC.IsList (fromListN, toList)

import Prelude

null :: [a] -> Bool
null [] = True
null (_:_) = False
