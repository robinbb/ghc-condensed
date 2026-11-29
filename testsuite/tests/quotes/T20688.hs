{-# LANGUAGE DeriveLift #-}
module T20688 where

import Data.Bool (Bool)
import Data.Int (Int)
import Text.Show (Show)

import Language.Haskell.TH.Syntax

data Foo = Foo Int Bool
  deriving (Lift, Show)
