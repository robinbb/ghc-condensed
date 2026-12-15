module T10524 where

import Data.Data

newtype WrappedFunctor f a = WrapFunctor (f a) deriving (Data)

-- WrappedFunctor :: forall k. (k -> *) -> k -> *
