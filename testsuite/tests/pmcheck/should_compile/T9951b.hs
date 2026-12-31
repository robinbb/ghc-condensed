{-# LANGUAGE OverloadedStrings #-}

module T9951b where

import Prelude
import Data.String (fromString)

f :: String -> Bool
f "ab" = True
