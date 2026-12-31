{-# OPTIONS_GHC -Wsafe #-}
-- | Basic test to see if Safe warning flags compile
-- Warn if module is inferred safe
-- In this test the warning _shouldn't_ fire
module SafeFlags23 where

import Prelude

import System.IO.Unsafe ()
f :: Int
f = 1

