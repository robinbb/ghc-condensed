{-# LANGUAGE OverloadedStrings #-}
{-# OPTIONS_GHC -fwarn-incomplete-patterns -fwarn-overlapping-patterns #-}

module T9951b where

import Data.Eq ((==))
import Data.String (fromString)

import Data.Bool (Bool(True))
import Data.String (String)

f :: String -> Bool
f "ab" = True
