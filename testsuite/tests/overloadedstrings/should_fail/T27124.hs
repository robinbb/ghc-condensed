{-# LANGUAGE OverloadedStrings #-}

module T27124 where

import Data.Eq ((==))
import Data.String (fromString)

import Data.Bool (Bool(False, True))
import Control.Applicative (Applicative(pure))
import Data.String (String)

foo :: [String] -> Bool
foo "HI" = True
foo _ = False

main = pure ()
