{-# LANGUAGE OverloadedStrings #-}

module T27124 where

import Prelude
import Data.String (fromString)

foo :: [String] -> Bool
foo "HI" = True
foo _ = False

main = pure ()
