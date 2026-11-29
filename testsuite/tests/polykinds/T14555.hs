{-# Language TypeOperators, GADTs #-}


module T14555 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind
import GHC.Types (TYPE, Type)

data Exp :: [TYPE rep] -> TYPE rep -> Type where
--data Exp (x :: [TYPE rep]) (y :: TYPE rep) where
--data Exp (x :: [TYPE rep]) y where
  Lam :: Exp (a:xs) b -> Exp xs (a -> b)
