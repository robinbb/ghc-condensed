 {-# LANGUAGE DeriveFunctor #-}
 {-# LANGUAGE GADTs #-}

module T12163 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a b where
     Mk :: Int -> b -> T Int b
     deriving (Functor)
