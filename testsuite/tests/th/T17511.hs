{-# LANGUAGE MonoLocalBinds #-}
{-# LANGUAGE TemplateHaskell #-}
module T17511 where

import Prelude (fromInteger)

import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)

import Language.Haskell.TH

f :: $(pure (ForallT [] [TupleT 1 `AppT` (ConT ''Show `AppT` ConT ''Int)] (ConT ''String)))
f = "abc"
