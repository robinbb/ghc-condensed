{-# LANGUAGE Safe #-}
{-# OPTIONS_GHC -trust base -trust bytestring #-}
-- | Basic test to see if no safe infer flag compiles
-- This module would usually infer safely, so it shouldn't be safe now.
-- We don't actually check that here though, see test '' for that.
module SafeFlags29 where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: Int
f = 1

