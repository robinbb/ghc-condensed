{-# LANGUAGE UnliftedNewtypes, NoFieldSelectors #-}

module T20113 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

newtype Y (a :: TYPE rep) = MkY { y_fld :: a }
