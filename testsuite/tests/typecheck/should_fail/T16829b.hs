{-# LANGUAGE GADTs #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TypeFamilies #-}
module T16829b where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Exts

data family T :: TYPE IntRep
newtype instance T :: TYPE IntRep where
  MkT :: Int# -> T
