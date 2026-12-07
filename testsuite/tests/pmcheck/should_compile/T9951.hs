{-# LANGUAGE OverloadedLists #-}

module T9951 where

import GHC.IsList (fromListN, toList)

f :: [a] -> ()
f x = case x of
  [] -> ()
  (_:_) -> ()

