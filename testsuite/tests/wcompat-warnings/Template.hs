-- The following program should trigger all warnings in the -Wcompat
-- warning group.

{-# LANGUAGE PatternSynonyms #-}

module WCompatWarningsOnOff
  ( pattern Just, pattern Left, pattern (:|)    -- triggers -Wpattern-namespace-specifier
  ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.List.NonEmpty (pattern (:|))        -- triggers -Wpattern-namespace-specifier

