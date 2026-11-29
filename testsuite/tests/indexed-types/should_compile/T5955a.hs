{-# LANGUAGE TypeFamilies #-}

module T5955a where


import Data.Eq (Eq)
import Data.Int (Int)

class (Eq (Multi a)) => MultiPrim a where
    data Multi a

instance MultiPrim Int where
    newtype Multi Int = MultiInt Int deriving (Eq)


