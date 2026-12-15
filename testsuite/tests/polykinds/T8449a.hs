{-# LANGUAGE GADTs, TypeFamilies #-}

module T8449a where

data Lst a = Nil | Cons a (Lst a)

data family SList (a :: k)
data instance SList (_ :: Lst _) where
   SNil :: SList 'Nil
