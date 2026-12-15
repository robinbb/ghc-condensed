{-# LANGUAGE GADTs, TypeFamilies #-}

module T8044 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Bool (Bool)
import Data.Char (Char)
import Data.Int (Int)

data X a where
  XInt :: X Int
  XBool :: X Bool
  XChar :: X Char

type family Frob a where
  Frob Int = Int
  Frob _   = Char

frob :: X a -> X (Frob a)
frob XInt = XInt
frob _    = XChar
