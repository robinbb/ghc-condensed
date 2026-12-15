
{-# OPTIONS_HUGS --some-hugs-flag #-}

-- GHC ignored the above pragma as hugs-specific. The hugs-era set
-- (OPTIONS_HUGS, OPTIONS_NHC98, CFILES, DERIVE and the like) is gone, so it
-- is an unrecognised pragma like any other, an error in this compiler.

module Test where

