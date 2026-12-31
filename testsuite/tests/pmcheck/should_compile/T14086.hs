{-# language EmptyCase #-}
module T14086 where
import Prelude
import Data.Kind

f :: Type -> Int
f x = case x of
