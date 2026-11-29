{-# LANGUAGE DefaultSignatures, DeriveGeneric #-}

module T7437 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

class GPut f where
    gput :: f a -> [()]

class Put a where
    put :: a -> [()]

    default put :: (Generic t, GPut (Rep t)) => t -> [()]
    put = gput . from
