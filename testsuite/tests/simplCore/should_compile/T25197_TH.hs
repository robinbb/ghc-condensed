{-# LANGUAGE TemplateHaskell #-}

module T25197_TH where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.Int (Int)
import Text.Show (Show(show))
import Prelude (Num((-)))

import Language.Haskell.TH.Syntax

gen :: Int -> Q Exp
gen 0 = [| [] |]
gen n = [| $(lift (show n)) : $(gen (n-1)) |]
