{-# LANGUAGE Haskell2010 #-}
module T10997_1 where

import Data.Maybe (Maybe)

import T10997_1a
import Prelude (error)

{- With ghc-7.10.2:

    The interface for ‘T10997a’
    Declaration for Just'
    Pattern synonym Just':
    Iface type variable out of scope:  k
    Cannot continue after interface file error
-}

bar :: (Showable a) => Maybe a -> Maybe a
bar (Just' a) = Just' a
bar _ = error "bar: unexpected argument"
