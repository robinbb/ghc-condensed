{-# LANGUAGE UnliftedNewtypes, TypeFamilies, GADTs #-}

module T18357b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type family Star where Star = Type

newtype T :: Type where
  MkT :: Int -> (T :: Star)

-- The error message is pretty terrible
-- but it probably never happens in practice
