{-# language EmptyCase #-}
module T14086 where
import Data.Int (Int)
import Data.Kind

f :: Type -> Int
f x = case x of
