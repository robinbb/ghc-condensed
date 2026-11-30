{-# LANGUAGE GADTs #-}
{-# LANGUAGE TemplateHaskell #-}

module TH_PromotedTuple where

import Control.Monad ((>>), (>>=))

import Data.Bool (Bool(False))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Text.Show (Show(show))

import Language.Haskell.TH

data Equal a b where
  Refl :: Equal a a

equal :: Equal '(Int, False) $(do ty <- [t| '(Int, False) |]
                                  reportWarning (show ty)
                                  return ty)

equal = Refl
