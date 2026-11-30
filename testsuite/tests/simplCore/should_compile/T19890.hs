module T19890 where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Prelude (Num((+)))

newtype Wombat a = Wombat (a->a)

foo :: Num a => Bool -> Wombat a
{-# INLINEABLE foo #-}
foo True  = foo False
foo False = Wombat (\x -> x+1)
