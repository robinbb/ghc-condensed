{-# LANGUAGE MagicHash, UnboxedSums #-}
{-# LANGUAGE TypeFamilies #-}
-- 
{-# LANGUAGE FunctionalDependencies #-}
{-# LANGUAGE GADTs#-}
{-# LANGUAGE UnboxedTuples #-}

module T14111 where

import GHC.Exts
import GHC.Types

data family Maybe(x :: TYPE (r :: RuntimeRep))

data instance Maybe (a :: Type ) where
  MaybeSum :: (# a  | (# #) #) -> Maybe a

data instance Maybe (x :: TYPE ('BoxedRep 'Unlifted)) where
  MaybeSumU :: (# x | (# #) #) -> Maybe x
