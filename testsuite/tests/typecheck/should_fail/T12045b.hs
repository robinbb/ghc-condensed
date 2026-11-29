{-# LANGUAGE TypeApplications #-}

module T12045b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

x :: Int @Type
x = 5
