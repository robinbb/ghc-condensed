{-# LANGUAGE TypeFamilies #-}
module T8978 where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Int (Int)

import Data.Kind (Type)

type Syn a = Associated a

class Eq (Associated a) => Foo a where
    type Associated a :: Type
    foo :: a -> Syn a -> Bool

instance Foo () where
    type Associated () = Int
    foo _ x = x == x
