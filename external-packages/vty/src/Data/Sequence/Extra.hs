{-# OPTIONS_HADDOCK hide #-}
-- Copyright 2009 Corey O'Connor
module Data.Sequence.Extra where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Sequence

import Control.Parallel.Strategies

instance NFData a => NFData (Seq a) where
    rnf = rnf' . viewl
        where
            rnf' EmptyL = ()
            rnf' (a :< r) = rnf a >| rnf' (viewl r)
