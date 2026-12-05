{-# LANGUAGE PartialTypeSignatures #-}

module UnsatisfiableFail4 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.TypeError

data D = MkD

-- Check that we don't try to solve errors in kinds using Unsatisfiable.

instance Unsatisfiable (Text "msg") => Eq D where
  _ == _ = let _y :: Maybe Maybe
               _y = unsatisfiable
           in unsatisfiable

instance Unsatisfiable (Text "msg") => Ord D where
  compare _ _
    = let _y :: _ => Maybe Maybe
          _y = unsatisfiable
      in unsatisfiable
