{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DerivingStrategies #-}
{-# LANGUAGE Safe #-}
module T10598_fail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.Generics

data T = MkT Int deriving anyclass Generic
